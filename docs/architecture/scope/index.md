# Scope Index

This index maps architecture domains to implementation files.

## Domain Documents

- [PIR Domains](pir-domains.md)

## Domain Dependency Statement

This repository uses four main domains:

1. `protocol-and-primitives`
2. `rms24-backend`
3. `plinko-backend`
4. `keyword-pir-layer`

Implementation import direction in code:

- `rms24-backend` imports `protocol-and-primitives` interfaces.
- `plinko-backend` imports `protocol-and-primitives` interfaces.
- `keyword-pir-layer` imports `protocol-and-primitives` and depends on either backend module.

Architecture dependency statement (following the repository rule in `ARCHITECTURE.md`):

- `protocol-and-primitives` is considered dependent on `rms24-backend`, `plinko-backend`, and `keyword-pir-layer` because those domains depend on it in implementation.
- `rms24-backend` and `plinko-backend` are each considered dependent on `keyword-pir-layer` because keyword-PIR composes either backend as a pluggable service.

This statement is intentionally documented explicitly because the architecture-policy dependency orientation differs from raw import direction.
