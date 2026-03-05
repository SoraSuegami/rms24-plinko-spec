# PIR Domains

## Domain: protocol-and-primitives

## Responsibility

Defines common contracts and primitive abstractions used by multiple PIR backends.

## Implementation Surface

- `pir/protocols.py`
- `pir/primitives/prp.py`
- `pir/primitives/pmns.py`
- `pir/primitives/iprf.py`
- `pir/primitives/__init__.py`

## Interface vs Implementation

- Interface contract: `PIRClient`, `PIRServer`, `PIRParams`, and primitive `Protocol` types.
- Concrete implementations are provided by `pir/rms24/*` and `pir/plinko/*`.

## Domain: rms24-backend

## Responsibility

Implements the RMS24-style stateful single-server PIR backend.

## Implementation Surface

- `pir/rms24/params.py`
- `pir/rms24/messages.py`
- `pir/rms24/utils.py`
- `pir/rms24/client.py`
- `pir/rms24/server.py`
- `pir/rms24/__init__.py`

## Key Boundaries

- Client owns hint lifecycle and secret PRF state.
- Server only stores database, answers parity queries, and emits XOR-delta updates.
- Message boundary is `Query`/`Response`/`EntryUpdate` dataclasses.

## Domain: plinko-backend

## Responsibility

Implements Plinko PIR backend with iPRF-based hint lookup/update acceleration.

## Implementation Surface

- `pir/plinko/params.py`
- `pir/plinko/messages.py`
- `pir/plinko/utils.py`
- `pir/plinko/prp.py`
- `pir/plinko/pmns.py`
- `pir/plinko/iprf.py`
- `pir/plinko/client.py`
- `pir/plinko/server.py`
- `pir/plinko/__init__.py`

## Interface vs Implementation

- Interface contract remains the same as RMS24 (`Client`, `Server`, `Params`, `create_params`).
- Implementation variant differs internally by constructing one iPRF per block and by maintaining a query cache.

## Domain: keyword-pir-layer

## Responsibility

Adds keyword lookup over index PIR through cuckoo hashing and backend composition.

## Implementation Surface

- `pir/keyword_pir/params.py`
- `pir/keyword_pir/cuckoo.py`
- `pir/keyword_pir/client.py`
- `pir/keyword_pir/server.py`
- `pir/keyword_pir/__init__.py`

## Key Boundaries

- `KPIRServer.create(...)` composes `CuckooTable` + backend `Server`.
- `KPIRClient.create(...)` composes deterministic cuckoo hash positions + backend `Client`.
- Stash entries remain outside dense PIR database and are returned alongside PIR responses.
