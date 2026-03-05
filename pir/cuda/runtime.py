"""ctypes wrappers around the CUDA shared library."""

from __future__ import annotations

import ctypes
import os
import subprocess
from functools import lru_cache
from pathlib import Path


_REPO_ROOT = Path(__file__).resolve().parents[2]
_LIB_PATH = _REPO_ROOT / "cuda" / "build" / "libpir_cuda.so"
_BUILD_SCRIPT = _REPO_ROOT / "cuda" / "build_cuda.sh"


class CUDALibraryError(RuntimeError):
    """Raised when CUDA shared-library loading or execution fails."""



def _maybe_build_library() -> None:
    if _LIB_PATH.exists():
        return

    if os.environ.get("PIR_CUDA_AUTO_BUILD", "1") == "0":
        raise CUDALibraryError(
            f"CUDA library not found at {_LIB_PATH}. Build it with {_BUILD_SCRIPT}."
        )

    if not _BUILD_SCRIPT.exists():
        raise CUDALibraryError(
            f"Build script not found at {_BUILD_SCRIPT}; cannot auto-build CUDA library"
        )

    try:
        subprocess.run([str(_BUILD_SCRIPT)], cwd=_REPO_ROOT, check=True)
    except subprocess.CalledProcessError as exc:
        raise CUDALibraryError("Failed to build CUDA shared library") from exc


@lru_cache(maxsize=1)
def _load_library() -> ctypes.CDLL:
    _maybe_build_library()

    lib = ctypes.CDLL(str(_LIB_PATH))

    lib.pir_cuda_xor_bytes.argtypes = [
        ctypes.POINTER(ctypes.c_uint8),
        ctypes.POINTER(ctypes.c_uint8),
        ctypes.POINTER(ctypes.c_uint8),
        ctypes.c_size_t,
    ]
    lib.pir_cuda_xor_bytes.restype = ctypes.c_int

    lib.pir_cuda_answer_query.argtypes = [
        ctypes.POINTER(ctypes.c_uint8),
        ctypes.c_size_t,
        ctypes.c_uint32,
        ctypes.c_uint32,
        ctypes.c_uint32,
        ctypes.POINTER(ctypes.c_uint8),
        ctypes.c_size_t,
        ctypes.POINTER(ctypes.c_uint32),
        ctypes.c_size_t,
        ctypes.POINTER(ctypes.c_uint8),
        ctypes.POINTER(ctypes.c_uint8),
    ]
    lib.pir_cuda_answer_query.restype = ctypes.c_int

    return lib


def xor_bytes_cuda(a: bytes, b: bytes) -> bytes:
    """XOR two byte strings using the CUDA shared library."""
    if len(a) != len(b):
        raise ValueError(f"Length mismatch: {len(a)} vs {len(b)}")

    def _cpu_xor() -> bytes:
        return bytes(x ^ y for x, y in zip(a, b))

    strict = os.environ.get("PIR_CUDA_STRICT", "0") == "1"

    try:
        lib = _load_library()
    except CUDALibraryError:
        if strict:
            raise
        return _cpu_xor()
    n = len(a)

    a_arr = (ctypes.c_uint8 * n).from_buffer_copy(a)
    b_arr = (ctypes.c_uint8 * n).from_buffer_copy(b)
    out_arr = (ctypes.c_uint8 * n)()

    rc = lib.pir_cuda_xor_bytes(a_arr, b_arr, out_arr, n)
    if rc != 0:
        if strict:
            raise CUDALibraryError(f"pir_cuda_xor_bytes failed with code {rc}")
        return _cpu_xor()

    return bytes(out_arr)


def answer_query_cuda(
    database: list[bytes],
    entry_size: int,
    block_size: int,
    num_blocks: int,
    mask: bytes,
    offsets: list[int],
) -> tuple[bytes, bytes]:
    """Compute PIR response parities for one query using CUDA host code."""
    if entry_size <= 0:
        raise ValueError("entry_size must be positive")
    if block_size <= 0:
        raise ValueError("block_size must be positive")
    if num_blocks <= 0:
        raise ValueError("num_blocks must be positive")

    expected_entries = num_blocks * block_size
    if len(database) != expected_entries:
        raise ValueError(
            f"Expected {expected_entries} padded entries, got {len(database)}"
        )

    for i, entry in enumerate(database):
        if len(entry) != entry_size:
            raise ValueError(
                f"Database entry size mismatch at index {i}: {len(entry)} != {entry_size}"
            )

    def _cpu_answer() -> tuple[bytes, bytes]:
        mask_int = int.from_bytes(mask, "little")
        parity_0 = bytes(entry_size)
        parity_1 = bytes(entry_size)
        idx_0 = idx_1 = 0

        for block in range(num_blocks):
            if mask_int & 1:
                db_idx = block * block_size + offsets[idx_0]
                parity_0 = bytes(x ^ y for x, y in zip(parity_0, database[db_idx]))
                idx_0 += 1
            else:
                db_idx = block * block_size + offsets[idx_1]
                parity_1 = bytes(x ^ y for x, y in zip(parity_1, database[db_idx]))
                idx_1 += 1
            mask_int >>= 1

        return parity_0, parity_1

    strict = os.environ.get("PIR_CUDA_STRICT", "0") == "1"

    try:
        lib = _load_library()
    except CUDALibraryError:
        if strict:
            raise
        return _cpu_answer()

    db_flat = b"".join(database)

    db_arr = (ctypes.c_uint8 * len(db_flat)).from_buffer_copy(db_flat)
    mask_arr = (ctypes.c_uint8 * len(mask)).from_buffer_copy(mask)
    offsets_arr = (ctypes.c_uint32 * len(offsets))(*offsets)

    parity_0_arr = (ctypes.c_uint8 * entry_size)()
    parity_1_arr = (ctypes.c_uint8 * entry_size)()

    rc = lib.pir_cuda_answer_query(
        db_arr,
        len(db_flat),
        entry_size,
        block_size,
        num_blocks,
        mask_arr,
        len(mask),
        offsets_arr,
        len(offsets),
        parity_0_arr,
        parity_1_arr,
    )

    if rc != 0:
        if strict:
            raise CUDALibraryError(f"pir_cuda_answer_query failed with code {rc}")
        return _cpu_answer()

    return bytes(parity_0_arr), bytes(parity_1_arr)


def cuda_library_path() -> Path:
    """Return the expected shared-library path."""
    return _LIB_PATH
