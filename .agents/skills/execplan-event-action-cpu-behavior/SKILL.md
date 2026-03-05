---
name: execplan-event-action-cpu-behavior
description: Event skill for action.cpu_behavior verification. Use for CPU/library behavior changes.
---

# Event Skill: action.cpu_behavior

Runs Python CPU-behavior verification with dynamic scope handling:

- derive impacted test targets from changed `pir/` paths when possible,
- run targeted `pytest` for scoped changes,
- run full `pytest tests -q` when scope is unclear or foundational files change,
- allow environment overrides for explicit target/filter control.

Dynamic controls:

- `EXECPLAN_TEST_TARGETS=<space-or-comma-separated pytest paths>`
- `EXECPLAN_TEST_FILTER=<pytest -k expression>`
- `EXECPLAN_RUN_FULL_TESTS=0|1|auto`
- `EXECPLAN_SCOPE_COMPLETE=0|1`
- `EXECPLAN_FOUNDATIONAL_CHANGE=0|1`

## Script

- `scripts/run_event.sh --plan <plan_md>`
