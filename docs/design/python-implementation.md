# Python PIR Design Baseline

## Purpose

This document defines what the current Python implementation is intended to provide and preserve. It is based on the protocol goals in `docs/references/2023 1072.pdf` (RMS24) and `docs/references/2024 318.pdf` (Plinko), and on this repository's role as a readability-first runnable specification.

## Intended User Outcomes

After using this repository, a reader should be able to:

1. Run an end-to-end stateful single-server PIR flow (offline hint generation, online query, hint replenishment, and updates).
2. Compare two concrete constructions with a shared API surface:
   - RMS24-style client-dependent preprocessing.
   - Plinko-style preprocessing with invertible PRFs for fast hint lookup/update.
3. Run keyword-PIR over either index-PIR backend by adding the cuckoo-hashing layer.
4. Validate behavior through executable tests and demo code instead of reading only pseudocode.

## Non-Goals

The current implementation intentionally does not optimize for production deployment:

- No constant-time or hardened cryptographic implementation guarantees.
- No throughput-focused SIMD/GPU/vectorized optimization in baseline Python paths.
- No network protocol/service integration; protocol roles are in-process objects.
- No persistent storage format or compatibility contract for long-term state snapshots.

## Design Principles

### 1. Readability over performance

The code should stay close to the protocol narrative. Data structures and function boundaries are chosen for explainability, even when asymptotically or concretely slower than production alternatives.

### 2. Shared protocol lifecycle

All PIR backends follow the same conceptual lifecycle:

1. `generate_hints` (offline, client preprocessing).
2. `query` + server `answer` + client `extract` (online retrieval).
3. `replenish_hints` (consume backup hints).
4. `update_entries`/`update_hints` (database mutation support).

This lifecycle is treated as a stable design contract.

### 3. Modular backend interchangeability

A PIR backend module should expose `Params`, `Client`, `Server`, and `create_params` so higher layers (notably keyword-PIR) can swap RMS24/Plinko with minimal coupling.

### 4. Executable correctness claims

Security or correctness claims in docs should be reflected by runnable tests whenever practical (for example inverse correctness for PRP/PMNS/iPRF, update correctness, and batch query behavior).

## Core Design Invariants

### Parameter invariants

- `block_size` is a power of two.
- `num_blocks` is forced even.
- `num_reg_hints = security_param * block_size`.
- Backup hints determine the number of online queries before another offline phase is required.

### Query-shape invariants

- A query consists of two equal-size block subsets encoded by a bitmask plus shared offsets.
- Server computes two subset parities without learning the requested index.

### Hint-consumption invariants

- Regular hints are marked consumed when used.
- `replenish_hints` must run after `extract` to restore query capacity.
- Exhausted backup hints require re-running offline preprocessing.

### Update invariants

- Server updates are represented as XOR deltas (`old XOR new`).
- Client hint updates apply deltas only where an updated entry is covered by the hint.

## Backend-Specific Design Intent

## RMS24 path

- Keep the hint model close to the dummy-subset construction in RMS24.
- Allow linear scans across hints for clarity.
- Preserve explicit regular/backup hint split and promotion behavior.

## Plinko path

- Represent the iPRF as `PRP -> PMNS` composition with efficient inverse lookup.
- Preserve query/update acceleration behavior through iPRF inverse queries.
- Preserve the query cache semantics required for repeated-query privacy and update-by-extra handling.

## Keyword-PIR design intent

- Treat keyword retrieval as a conversion layer from key queries to index queries.
- Keep cuckoo hashing deterministic per setup seed so client/server agree on bucket positions.
- Keep stash behavior explicit and always returned by server responses.

## Security Model Assumptions (Implementation-Level)

This repository mirrors high-level protocol assumptions from the referenced papers but does not claim deployment-hard cryptographic security. In particular:

- PRF/PRP/PMNS/iPRF constructions are implemented for conceptual fidelity.
- Randomness is drawn from Python `secrets` for convenience, not audited entropy pipelines.
- Side-channel resistance, memory zeroization, and protocol hardening are out of scope.

## Known Limits and Trade-offs

- Python implementation is computationally expensive for large parameters.
- Plinko's iPRF path is asymptotically attractive but has high concrete overhead in pure Python.
- Tests use reduced parameters (`security_param` around 40) to keep runtime practical while preserving semantic checks.
- Keyword-PIR stash handling favors correctness clarity over compactness or bandwidth minimization.

## Paper Alignment Notes

- RMS24 (`docs/references/2023 1072.pdf`): offline preprocessing + amortized sublinear online query model, dummy-subset style query shaping, and update-aware parity maintenance.
- Plinko (`docs/references/2024 318.pdf`): iPRF-driven hint indexing, improved query/update hint management, and storage-time trade-off framing.

This document is the baseline design target. Architecture documents explain how these goals are concretely realized in repository structure and module interfaces.
