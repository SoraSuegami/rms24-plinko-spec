"""CUDA utilities mirror RMS24 utilities and expose CUDA XOR wrapper."""

from pir.rms24.utils import PRF, find_cutoff, zero_entry, entries_to_blocks

from ..runtime import xor_bytes_cuda


def xor_bytes(a: bytes, b: bytes) -> bytes:
    return xor_bytes_cuda(a, b)


__all__ = [
    "PRF",
    "find_cutoff",
    "zero_entry",
    "entries_to_blocks",
    "xor_bytes",
]
