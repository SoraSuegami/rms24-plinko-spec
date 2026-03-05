"""CUDA-backed Plinko module with API parity to pir.plinko."""

from .params import Params
from .client import Client
from .server import Server
from .messages import Query, Response, EntryUpdate


def create_params(num_entries: int, entry_size: int, **kwargs) -> Params:
    return Params(num_entries=num_entries, entry_size=entry_size, **kwargs)


__all__ = [
    "Params",
    "Client",
    "Server",
    "Query",
    "Response",
    "EntryUpdate",
    "create_params",
]
