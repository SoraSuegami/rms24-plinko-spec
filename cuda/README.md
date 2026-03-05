# CUDA Backend Layout

This directory contains CUDA host code and build scripts for the Python PIR CUDA backend.

## Files

- `pir_cuda.cu`: CUDA host functions and kernels.
- `build_cuda.sh`: Builds shared library `cuda/build/libpir_cuda.so`.

## Host Function Contract

The shared library exposes C ABI functions:

- `pir_cuda_xor_bytes`: XOR two byte arrays on GPU.
- `pir_cuda_answer_query`: Compute PIR subset parities for one query.

Python wrappers are defined in `pir/cuda/runtime.py`.
