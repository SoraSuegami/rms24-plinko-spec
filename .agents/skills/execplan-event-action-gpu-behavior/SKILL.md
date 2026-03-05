---
name: execplan-event-action-gpu-behavior
description: Event skill for action.gpu_behavior verification. Use for CUDA/GPU-featured behavior changes.
---

# Event Skill: action.gpu_behavior

Runs GPU/CUDA behavior verification with dynamic conditions:

- build CUDA shared library from `cuda/pir_cuda.cu`,
- run CUDA-facing Python tests (`tests/test_cuda_*.py`),
- allow optional target/filter overrides for scoped verification.

Dynamic controls:

- `EXECPLAN_GPU_TEST_TARGETS=<space-or-comma-separated pytest paths>`
- `EXECPLAN_GPU_TEST_FILTER=<pytest -k expression>`

## Script

- `scripts/run_event.sh --plan <plan_md>`
