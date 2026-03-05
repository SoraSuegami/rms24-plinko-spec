#include <cuda_runtime.h>

#include <cstdint>
#include <vector>

namespace {

__global__ void xor_kernel(const uint8_t* a, const uint8_t* b, uint8_t* out, size_t n) {
  size_t idx = blockIdx.x * blockDim.x + threadIdx.x;
  if (idx < n) {
    out[idx] = a[idx] ^ b[idx];
  }
}

__global__ void parity_from_indices_kernel(
    const uint8_t* database,
    const uint32_t* indices,
    uint32_t count,
    uint32_t entry_size,
    uint8_t* out) {
  uint32_t byte_idx = blockIdx.x * blockDim.x + threadIdx.x;
  if (byte_idx >= entry_size) {
    return;
  }

  uint8_t acc = 0;
  for (uint32_t i = 0; i < count; ++i) {
    size_t db_offset = static_cast<size_t>(indices[i]) * entry_size + byte_idx;
    acc ^= database[db_offset];
  }
  out[byte_idx] = acc;
}

inline bool cuda_ok(cudaError_t err) {
  return err == cudaSuccess;
}

int build_subset_indices(
    uint32_t block_size,
    uint32_t num_blocks,
    const uint8_t* mask,
    size_t mask_len,
    const uint32_t* offsets,
    size_t offsets_len,
    std::vector<uint32_t>& subset0,
    std::vector<uint32_t>& subset1) {
  if (num_blocks == 0 || (num_blocks % 2) != 0) {
    return 1;
  }

  const uint32_t half = num_blocks / 2;
  if (offsets_len != half) {
    return 1;
  }
  if (mask_len * 8 < num_blocks) {
    return 1;
  }

  subset0.clear();
  subset1.clear();
  subset0.reserve(half);
  subset1.reserve(half);

  size_t idx0 = 0;
  size_t idx1 = 0;

  for (uint32_t block = 0; block < num_blocks; ++block) {
    const uint8_t byte = mask[block / 8];
    const bool in_subset0 = ((byte >> (block % 8)) & 1u) != 0;

    if (in_subset0) {
      if (idx0 >= offsets_len) {
        return 1;
      }
      const uint32_t offset = offsets[idx0++];
      if (offset >= block_size) {
        return 1;
      }
      subset0.push_back(block * block_size + offset);
    } else {
      if (idx1 >= offsets_len) {
        return 1;
      }
      const uint32_t offset = offsets[idx1++];
      if (offset >= block_size) {
        return 1;
      }
      subset1.push_back(block * block_size + offset);
    }
  }

  if (subset0.size() != half || subset1.size() != half) {
    return 1;
  }

  return 0;
}

}  // namespace

extern "C" int pir_cuda_xor_bytes(
    const uint8_t* a,
    const uint8_t* b,
    uint8_t* out,
    size_t n) {
  constexpr int kThreads = 256;
  if (a == nullptr || b == nullptr || out == nullptr) {
    return 1;
  }
  if (n == 0) {
    return 0;
  }

  uint8_t* d_a = nullptr;
  uint8_t* d_b = nullptr;
  uint8_t* d_out = nullptr;
  int rc = 0;
  int blocks = 0;

  if (!cuda_ok(cudaMalloc(&d_a, n)) || !cuda_ok(cudaMalloc(&d_b, n)) ||
      !cuda_ok(cudaMalloc(&d_out, n))) {
    rc = 2;
    goto cleanup;
  }

  if (!cuda_ok(cudaMemcpy(d_a, a, n, cudaMemcpyHostToDevice)) ||
      !cuda_ok(cudaMemcpy(d_b, b, n, cudaMemcpyHostToDevice))) {
    rc = 3;
    goto cleanup;
  }

  blocks = static_cast<int>((n + kThreads - 1) / kThreads);
  xor_kernel<<<blocks, kThreads>>>(d_a, d_b, d_out, n);
  if (!cuda_ok(cudaGetLastError()) || !cuda_ok(cudaDeviceSynchronize())) {
    rc = 4;
    goto cleanup;
  }

  if (!cuda_ok(cudaMemcpy(out, d_out, n, cudaMemcpyDeviceToHost))) {
    rc = 5;
    goto cleanup;
  }

cleanup:
  if (d_a != nullptr) {
    cudaFree(d_a);
  }
  if (d_b != nullptr) {
    cudaFree(d_b);
  }
  if (d_out != nullptr) {
    cudaFree(d_out);
  }

  return rc;
}

extern "C" int pir_cuda_answer_query(
    const uint8_t* database,
    size_t database_len,
    uint32_t entry_size,
    uint32_t block_size,
    uint32_t num_blocks,
    const uint8_t* mask,
    size_t mask_len,
    const uint32_t* offsets,
    size_t offsets_len,
    uint8_t* parity_0,
    uint8_t* parity_1) {
  constexpr int kThreads = 256;
  if (database == nullptr || mask == nullptr || offsets == nullptr || parity_0 == nullptr ||
      parity_1 == nullptr) {
    return 1;
  }
  if (entry_size == 0 || block_size == 0 || num_blocks == 0 || (num_blocks % 2) != 0) {
    return 1;
  }

  const size_t required_database_len =
      static_cast<size_t>(entry_size) * static_cast<size_t>(block_size) * static_cast<size_t>(num_blocks);
  if (database_len != required_database_len) {
    return 2;
  }

  std::vector<uint32_t> subset0;
  std::vector<uint32_t> subset1;
  if (build_subset_indices(
          block_size, num_blocks, mask, mask_len, offsets, offsets_len, subset0, subset1) != 0) {
    return 3;
  }

  uint8_t* d_database = nullptr;
  uint32_t* d_subset0 = nullptr;
  uint32_t* d_subset1 = nullptr;
  uint8_t* d_parity0 = nullptr;
  uint8_t* d_parity1 = nullptr;
  int rc = 0;
  int blocks = 0;

  if (!cuda_ok(cudaMalloc(&d_database, database_len)) ||
      !cuda_ok(cudaMalloc(&d_subset0, subset0.size() * sizeof(uint32_t))) ||
      !cuda_ok(cudaMalloc(&d_subset1, subset1.size() * sizeof(uint32_t))) ||
      !cuda_ok(cudaMalloc(&d_parity0, entry_size)) ||
      !cuda_ok(cudaMalloc(&d_parity1, entry_size))) {
    rc = 4;
    goto cleanup;
  }

  if (!cuda_ok(cudaMemcpy(d_database, database, database_len, cudaMemcpyHostToDevice)) ||
      !cuda_ok(cudaMemcpy(
          d_subset0, subset0.data(), subset0.size() * sizeof(uint32_t), cudaMemcpyHostToDevice)) ||
      !cuda_ok(cudaMemcpy(
          d_subset1, subset1.data(), subset1.size() * sizeof(uint32_t), cudaMemcpyHostToDevice))) {
    rc = 5;
    goto cleanup;
  }

  blocks = static_cast<int>((entry_size + kThreads - 1) / kThreads);

  parity_from_indices_kernel<<<blocks, kThreads>>>(
      d_database,
      d_subset0,
      static_cast<uint32_t>(subset0.size()),
      entry_size,
      d_parity0);
  if (!cuda_ok(cudaGetLastError())) {
    rc = 6;
    goto cleanup;
  }

  parity_from_indices_kernel<<<blocks, kThreads>>>(
      d_database,
      d_subset1,
      static_cast<uint32_t>(subset1.size()),
      entry_size,
      d_parity1);
  if (!cuda_ok(cudaGetLastError()) || !cuda_ok(cudaDeviceSynchronize())) {
    rc = 7;
    goto cleanup;
  }

  if (!cuda_ok(cudaMemcpy(parity_0, d_parity0, entry_size, cudaMemcpyDeviceToHost)) ||
      !cuda_ok(cudaMemcpy(parity_1, d_parity1, entry_size, cudaMemcpyDeviceToHost))) {
    rc = 8;
    goto cleanup;
  }

cleanup:
  if (d_database != nullptr) {
    cudaFree(d_database);
  }
  if (d_subset0 != nullptr) {
    cudaFree(d_subset0);
  }
  if (d_subset1 != nullptr) {
    cudaFree(d_subset1);
  }
  if (d_parity0 != nullptr) {
    cudaFree(d_parity0);
  }
  if (d_parity1 != nullptr) {
    cudaFree(d_parity1);
  }

  return rc;
}
