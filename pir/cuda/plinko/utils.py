"""CUDA utilities mirror Plinko utilities and expose CUDA XOR wrapper."""

from pir.plinko.utils import PRF, PRG, derive_seed, find_cutoff, zero_entry

from ..runtime import xor_bytes_cuda


def xor_bytes(a: bytes, b: bytes) -> bytes:
    return xor_bytes_cuda(a, b)


__all__ = [
    "PRF",
    "PRG",
    "derive_seed",
    "find_cutoff",
    "xor_bytes",
    "zero_entry",
]
