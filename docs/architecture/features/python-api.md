# Python API Surface

## Backend module contract

Each index-PIR backend module (`pir.rms24`, `pir.plinko`) exports the same top-level symbols:

- `Params`
- `Client`
- `Server`
- `Query`, `Response`, `EntryUpdate`
- `create_params(num_entries: int, entry_size: int, **kwargs)`

This allows callers to swap backends while keeping call structure stable.

## Client lifecycle API

Both backends expose:

1. `generate_hints(db_stream: Iterator[bytes]) -> None`
2. `query(indices: list[int]) -> list[Query]`
3. `extract(responses: list[Response]) -> list[bytes]`
4. `replenish_hints() -> None`
5. `update_hints(updates: list[EntryUpdate]) -> None`
6. `remaining_queries() -> int`

The expected sequencing is:

- `generate_hints` before any query.
- `query -> extract -> replenish_hints` for each batch.
- `update_hints` after server updates.

## Server lifecycle API

Both backends expose:

1. `stream_database() -> Iterator[bytes]`
2. `answer(queries: list[Query]) -> list[Response]`
3. `update_entries(updates: dict[int, bytes]) -> list[EntryUpdate]`

## Keyword-PIR API

Keyword-PIR wraps any backend module implementing the contract above.

- `KPIRServer.create(kv_pairs, params, pir_module, **pir_kwargs)`
- `KPIRClient.create(params, pir_module, **pir_kwargs)`
- Query flow:
  1. client `query(keywords)`
  2. server `answer(queries)` returns `(responses, stash)`
  3. client `extract(responses, stash)`
  4. client `replenish_hints()`

## Behavioral characteristics

- Query and update operations are batch-oriented (`list[...]`) in both backend and keyword layers.
- Data entries are fixed-size `bytes` values; parameter objects define size and derived block geometry.
- Exceptions are used for invalid call order (for example query before hint generation).
