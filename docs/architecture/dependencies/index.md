# Dependency Index

## Runtime language and stdlib

- Python 3.12+
- Standard library modules used heavily in core code:
  - `dataclasses`
  - `collections.abc`
  - `hashlib`
  - `secrets`
  - `struct`
  - `math`
  - `types`

No third-party runtime dependency is required by the core `pir/` package.

## Test dependencies

- `pytest` (declared in `requirements.txt`)

## Cryptographic/reference dependencies

- Conceptual protocol alignment references:
  - `docs/references/2023 1072.pdf` (RMS24)
  - `docs/references/2024 318.pdf` (Plinko)

## Build and verification dependencies

- Shell-based verification scripts under `.agents/skills/execplan-event-*/scripts/`
- Git CLI used by gate scripts for lifecycle and snapshot checks
