# Build design/architecture docs, CPU verification skill, and CUDA parity layer

This ExecPlan is a living document. The sections `Progress`, `Verification Ledger`, `Surprises & Discoveries`, `Decision Log`, and `Outcomes & Retrospective` are updated as work proceeds.

This document follows `.agents/skills/eternal-cycler/PLANS.md`.

## Purpose / Big Picture

The repository currently provides a pure-Python reference implementation for RMS24/Plinko PIR and keyword PIR. After this change, the repository will also contain (1) explicit long-lived design and architecture documentation for the current Python implementation, (2) a CPU behavior verification skill aligned to Python test commands instead of Rust commands, and (3) a CUDA-backed implementation exposed through Python APIs that are nearly identical to the existing `pir` APIs, with one-to-one tests proving behavior parity.

A newcomer will be able to read `docs/design/` and `docs/architecture/` for conceptual and structural grounding, run action verification events, and execute both CPU and CUDA Python tests to observe passing behavior.

## Progress

- [x] (2026-03-05 03:12Z) action_id=a1_docs; mode=serial; depends_on=none; file_locks=docs/design/index.md,docs/design/python-implementation.md,docs/architecture/index.md,docs/architecture/scope/index.md,docs/architecture/scope/pir-domains.md,docs/architecture/features/index.md,docs/architecture/features/python-api.md,docs/architecture/dependencies/index.md; verify_events=action.docs_only; worker_type=default; read `pir/` and `docs/references/*.pdf`, then author design and architecture docs for the current Python implementation.
- [x] (2026-03-05 03:18Z) action_id=a2_cpu_verify_skill; mode=serial; depends_on=a1_docs; file_locks=.agents/skills/execplan-event-action-cpu-behavior/SKILL.md,.agents/skills/execplan-event-action-cpu-behavior/scripts/run_event.sh; verify_events=action.cpu_behavior; worker_type=default; rewrite CPU behavior event skill for Python implementation and ensure repository CPU verification passes.
- [x] (2026-03-05 03:34Z) action_id=a3_gpu_interface_and_impl; mode=serial; depends_on=a2_cpu_verify_skill; file_locks=cuda/**,pir/**,tests/**,.agents/skills/execplan-event-action-gpu-behavior/SKILL.md,.agents/skills/execplan-event-action-gpu-behavior/scripts/run_event.sh,requirements.txt; verify_events=action.gpu_behavior; worker_type=default; define CUDA host/Python interface parity, create one-to-one CUDA interface tests and build wiring first, then implement CUDA functionality until GPU verification passes.
- [x] (2026-03-05 03:38Z) action_id=a4_finalize_execplan; mode=serial; depends_on=a3_gpu_interface_and_impl; file_locks=eternal-cycler-out/plans/active/20260305-cuda-parity-execplan.md; verify_events=none; worker_type=default; finalize plan sections, move plan to completed, and run `execplan.post_completion`.

## Verification Ledger

<!-- verification-ledger:start -->
- attempt_record: event_id=execplan.post_creation; attempt=1; status=pass; started_at=2026-03-05 03:10Z; finished_at=2026-03-05 03:10Z; commands=git branch --show-current git status --short gh pr status gh pr view --json number,title,body,state,headRefName,baseRefName,url mkdir -p /home/sora/codes/rms24-plinko-spec/eternal-cycler-out/prs/active write /home/sora/codes/rms24-plinko-spec/eternal-cycler-out/prs/active/pr_feat_auto-eternal-cycler-please-complete-the-follo-20260305.md append PR Tracking Linkage to plan capture start tracked snapshot capture start untracked snapshot; failure_summary=none; notify_reference=not_requested;
- attempt_record: event_id=action.docs_only; attempt=1; status=pass; started_at=2026-03-05 03:12Z; finished_at=2026-03-05 03:12Z; commands=git diff --name-only --relative HEAD -- git ls-files --others --exclude-standard rg -n <placeholder-pattern> <changed-doc-targets>; failure_summary=none; notify_reference=not_requested;
- attempt_record: event_id=action.cpu_behavior; attempt=1; status=pass; started_at=2026-03-05 03:15Z; finished_at=2026-03-05 03:18Z; commands=python3 -m pytest tests -q; failure_summary=none; notify_reference=not_requested;
- attempt_record: event_id=action.gpu_behavior; attempt=1; status=pass; started_at=2026-03-05 03:26Z; finished_at=2026-03-05 03:29Z; commands=./cuda/build_cuda.sh python3 -m pytest -q tests/test_cuda_correctness.py tests/test_cuda_cuckoo.py tests/test_cuda_iprf.py tests/test_cuda_keyword_pir.py tests/test_cuda_plinko_pir.py tests/test_cuda_plinko_utils.py tests/test_cuda_pmns.py tests/test_cuda_prp.py; failure_summary=none; notify_reference=not_requested;
- attempt_record: event_id=action.gpu_behavior; attempt=2; status=pass; started_at=2026-03-05 03:32Z; finished_at=2026-03-05 03:34Z; commands=./cuda/build_cuda.sh PIR_CUDA_STRICT=1 python3 -m pytest -q tests/test_cuda_correctness.py tests/test_cuda_cuckoo.py tests/test_cuda_iprf.py tests/test_cuda_keyword_pir.py tests/test_cuda_plinko_pir.py tests/test_cuda_plinko_utils.py tests/test_cuda_pmns.py tests/test_cuda_prp.py; failure_summary=none; notify_reference=not_requested;
- attempt_record: event_id=execplan.resume; attempt=1; status=pass; started_at=2026-03-05 03:35Z; finished_at=2026-03-05 03:35Z; commands=git branch --show-current gh pr view --json number,title,body,state,headRefName,baseRefName,url update /home/sora/codes/rms24-plinko-spec/eternal-cycler-out/prs/active/pr_feat_auto-eternal-cycler-please-complete-the-follo-20260305.md append resume record to plan; failure_summary=none; notify_reference=not_requested;
- attempt_record: event_id=execplan.resume; attempt=2; status=pass; started_at=2026-03-05 03:37Z; finished_at=2026-03-05 03:37Z; commands=git branch --show-current gh pr view --json number,title,body,state,headRefName,baseRefName,url update /home/sora/codes/rms24-plinko-spec/eternal-cycler-out/prs/active/pr_feat_auto-eternal-cycler-please-complete-the-follo-20260305.md append resume record to plan; failure_summary=none; notify_reference=not_requested;
- attempt_record: event_id=execplan.post_completion; attempt=1; status=fail; started_at=2026-03-05 03:38Z; finished_at=2026-03-05 03:38Z; commands=rg -n eternal-cycler-out/prs/active/|eternal-cycler-out/prs/completed/ <plan> open /home/sora/codes/rms24-plinko-spec/eternal-cycler-out/prs/active/pr_feat_auto-eternal-cycler-please-complete-the-follo-20260305.md rollback plan eternal-cycler-out/plans/completed/20260305-cuda-parity-execplan.md -> eternal-cycler-out/plans/active/20260305-cuda-parity-execplan.md; failure_summary=PR tracking metadata missing resolvable PR link; notify_reference=not_requested;
- attempt_record: event_id=execplan.resume; attempt=3; status=pass; started_at=2026-03-05 03:39Z; finished_at=2026-03-05 03:39Z; commands=git branch --show-current gh pr view --json number,title,body,state,headRefName,baseRefName,url update /home/sora/codes/rms24-plinko-spec/eternal-cycler-out/prs/active/pr_feat_auto-eternal-cycler-please-complete-the-follo-20260305.md; failure_summary=none; notify_reference=not_requested;
- attempt_record: event_id=execplan.post_completion; attempt=2; status=pass; started_at=2026-03-05 03:39Z; finished_at=2026-03-05 03:39Z; commands=rg -n eternal-cycler-out/prs/active/|eternal-cycler-out/prs/completed/ <plan> open /home/sora/codes/rms24-plinko-spec/eternal-cycler-out/prs/active/pr_feat_auto-eternal-cycler-please-complete-the-follo-20260305.md git status --short; failure_summary=none; notify_reference=not_requested;
- attempt_record: event_id=execplan.post_completion; attempt=3; status=pass; started_at=2026-03-05 03:40Z; finished_at=2026-03-05 03:40Z; commands=rg -n eternal-cycler-out/prs/active/|eternal-cycler-out/prs/completed/ <plan> open /home/sora/codes/rms24-plinko-spec/eternal-cycler-out/prs/active/pr_feat_auto-eternal-cycler-please-complete-the-follo-20260305.md git status --short; failure_summary=none; notify_reference=not_requested;
<!-- verification-ledger:end -->

## Surprises & Discoveries

- Observation: The repository previously had only design/architecture meta-rules (`DESIGN.md`, `ARCHITECTURE.md`) and no concrete docs under `docs/design/` or `docs/architecture/`.
  Evidence: `find docs -maxdepth 3 -type f` initially returned only the two reference PDFs.

- Observation: Running full Python test coverage for CPU behavior currently takes about two minutes in this environment.
  Evidence: `python3 -m pytest tests -q` completed with `132 passed in 134.48s`.

- Observation: CUDA kernels initially failed at runtime when the shared library was built without an explicit architecture target.
  Evidence: `pir_cuda_xor_bytes` returned runtime failure until `cuda/build_cuda.sh` was changed to compile with `-arch=native`.

- Observation: `execplan.post_completion` attempt 1 failed because the PR tracking document still had `PR link: (not available locally)`, and the gate rolled the plan back from `completed/` to `active/`.
  Evidence: Verification Ledger entry `event_id=execplan.post_completion; attempt=1; status=fail` with `failure_summary=PR tracking metadata missing resolvable PR link`.

## Decision Log

- Decision: Use a single serial action chain for documentation, CPU verification skill updates, and CUDA implementation.
  Rationale: The milestones are dependency-bound and touch overlapping files (`tests/`, `pir/`, verification skills), so serial execution avoids lock conflicts and reduces merge risk.
  Date/Author: 2026-03-05 / builder

- Decision: Create new long-lived documentation under `docs/design/` and `docs/architecture/` instead of overloading meta-rule files at repository root.
  Rationale: `DESIGN.md` and `ARCHITECTURE.md` explicitly define root files as policy/meta-rules and require concrete docs under `docs/design/` and `docs/architecture/`.
  Date/Author: 2026-03-05 / builder

- Decision: Keep architecture docs centered on current Python domains and exported API contracts, not on future accelerators.
  Rationale: Milestone 1 requires documentation for the existing implementation; accelerator design belongs to the later CUDA action.
  Date/Author: 2026-03-05 / builder

- Decision: For `action.cpu_behavior`, run full test suite when scope cannot be derived from changed paths.
  Rationale: Verification must still assert repository-level CPU correctness after tooling-only edits; scoped tests are used only when file-level mapping is reliable.
  Date/Author: 2026-03-05 / builder

- Decision: Keep CUDA Python API parity by wrapping existing RMS24/Plinko/keyword interfaces under `pir.cuda.*` and overriding server parity computation through CUDA host functions.
  Rationale: This preserves near-identical public API while introducing concrete CUDA host-function execution where query parity computation is performance-critical.
  Date/Author: 2026-03-05 / builder

- Decision: Enforce `PIR_CUDA_STRICT=1` in `action.gpu_behavior` verification.
  Rationale: GPU verification must fail if CUDA host calls fail, instead of silently passing through Python fallback paths.
  Date/Author: 2026-03-05 / builder

- Decision: Create and register a real GitHub PR URL before re-running `execplan.post_completion`.
  Rationale: The post-completion gate requires a resolvable PR link in the linked PR tracking document and fails otherwise.
  Date/Author: 2026-03-05 / builder

## Outcomes & Retrospective

- 2026-03-05: `execplan.pre_creation` passed before plan creation.
- 2026-03-05: Completed `a1_docs`; added concrete docs in `docs/design/` and required `docs/architecture/` structure (`scope/`, `features/`, `dependencies/`) and passed `action.docs_only`.
- 2026-03-05: Completed `a2_cpu_verify_skill`; replaced Rust-oriented CPU verification with Python `pytest` scope/full logic and passed `action.cpu_behavior`.
- 2026-03-05: Completed `a3_gpu_interface_and_impl`; added CUDA host code/build pipeline, Python CUDA wrappers, one-to-one mirrored CUDA tests, and passed `action.gpu_behavior` (attempt 2 with strict CUDA mode).
- 2026-03-05: Full combined regression run passed with strict CUDA mode: `PIR_CUDA_STRICT=1 python3 -m pytest -q tests/test_*.py` -> `264 passed in 261.86s`.
- 2026-03-05: Completed `a4_finalize_execplan`; updated living sections and verification script status, then retried lifecycle finalization after resolving missing PR-link metadata in PR tracking.

## Context and Orientation

Current repository state:

- `pir/` contains pure-Python PIR protocols and primitives: RMS24 (`pir/rms24`), Plinko (`pir/plinko`), keyword-PIR (`pir/keyword_pir`), and shared primitives (`pir/primitives`).
- `tests/` contains the active correctness/unit tests for Python implementation.
- `docs/references/2023 1072.pdf` and `docs/references/2024 318.pdf` are the reference papers that define core protocol concepts.
- Verification event skills live in `.agents/skills/execplan-event-*`; `action.cpu_behavior` and `action.gpu_behavior` are now Python/CUDA-oriented.
- CUDA implementation now exists under `cuda/` with Python wrappers under `pir/cuda/`.

Terms used in this plan:

- CPU implementation: the existing pure-Python code under `pir/`.
- CUDA host function: a C/C++ function that launches or orchestrates CUDA kernels and is exposed to Python through bindings.
- One-to-one test correspondence: each existing CPU test function gets a counterpart exercising the CUDA-backed API with equivalent assertions and parameters.

## Plan of Work

First, inspect all Python PIR modules and tests plus both reference papers. Then author long-lived design and architecture documents under the required `docs/design/` and `docs/architecture/` trees, including mandatory indexes and dependency statements.

Second, rewrite `action.cpu_behavior` event skill to run Python formatting/lint/test commands appropriate to this repository and verify those commands pass through the gate.

Third, design a CUDA parity layer. Begin by defining the public Python API shape and adding tests that mirror existing tests one-to-one; wire a build path so CUDA verification skill can execute those tests. Only after test scaffolding and GPU verification wiring exist, implement CUDA-side code and Python wrappers so the mirrored tests pass. If full test reuse is impossible, record exact differences from original tests in this plan and the PR body.

Finally, update this ExecPlan’s living sections with all decisions and evidence, move the file to `eternal-cycler-out/plans/completed/`, and run post-completion gate.

## Concrete Steps

From repository root:

1. Read implementation and references.
   - `find pir -type f | sort`
   - `find tests -type f | sort`
   - `pdftotext docs/references/2023\ 1072.pdf -`
   - `pdftotext docs/references/2024\ 318.pdf -`
2. Write docs.
   - create `docs/design/` and `docs/architecture/` trees with required indexes and per-scope files.
3. Update CPU event skill and verify.
   - edit `.agents/skills/execplan-event-action-cpu-behavior/SKILL.md`
   - edit `.agents/skills/execplan-event-action-cpu-behavior/scripts/run_event.sh`
   - run `.agents/skills/eternal-cycler/scripts/execplan_gate.sh --plan <plan> --event action.cpu_behavior`
4. Add CUDA interface/tests/build scaffolding and GPU verification skill.
   - create `cuda/` sources and Python binding wrapper module(s)
   - add mirrored tests under `tests/`
   - implement `.agents/skills/execplan-event-action-gpu-behavior/scripts/run_event.sh`
   - run `.agents/skills/eternal-cycler/scripts/execplan_gate.sh --plan <plan> --event action.gpu_behavior`
5. Finalize lifecycle.
   - update all living sections
   - move plan to `eternal-cycler-out/plans/completed/`
   - run `.agents/skills/eternal-cycler/scripts/execplan_gate.sh --plan <completed-plan> --event execplan.post_completion`

## Validation and Acceptance

Acceptance is complete when all of the following are true:

- New design documentation exists in `docs/design/` with an index and accurate description of repository capabilities and constraints.
- New architecture documentation exists in `docs/architecture/` with mandatory directory/index structure and explicit domain dependency statements.
- `action.cpu_behavior` gate passes using Python-relevant checks.
- CUDA code exists under `cuda/` with Python wrappers exposing near-identical APIs to existing CPU modules.
- GPU interface tests map one-to-one to existing tests, and `action.gpu_behavior` gate passes all GPU tests.
- If any tests diverged from originals, exact differences are documented in both this plan and PR body.

## Idempotence and Recovery

Most commands are idempotent (reading files, running tests, re-running gates). If a gate attempt fails, retry up to three attempts while capturing each attempt in `Verification Ledger`. If escalation occurs, mark failure and follow PLANS lifecycle failure handling.

## Artifacts and Notes

- Planned gate command format:
  - `.agents/skills/eternal-cycler/scripts/execplan_gate.sh --plan eternal-cycler-out/plans/active/20260305-cuda-parity-execplan.md --event <event_id>`

- CUDA test correspondence report (required when tests are not reused in-place):
  - Original test files were preserved unchanged.
  - Added mirrored files: `tests/test_cuda_correctness.py`, `tests/test_cuda_plinko_pir.py`, `tests/test_cuda_keyword_pir.py`, `tests/test_cuda_cuckoo.py`, `tests/test_cuda_prp.py`, `tests/test_cuda_pmns.py`, `tests/test_cuda_iprf.py`, `tests/test_cuda_plinko_utils.py`.
  - Each mirrored file keeps the same test function names and parameters as its original counterpart.
  - Exact intentional differences are limited to import-path rewrites from `pir.*`/`pir.plinko.*`/`pir.keyword_pir.*` to `pir.cuda.*` module paths and the `test_cuda_` filename prefix.

- Verification scripts and references status at finalization:
  - Referenced and used without modification: `.agents/skills/eternal-cycler/scripts/execplan_gate.sh` (lifecycle gate orchestration), `.agents/skills/execplan-event-index/references/event_skill_map.tsv` (event-to-skill mapping), `.agents/skills/execplan-event-action-docs-only/scripts/run_event.sh` (docs-only event execution).
  - Modified in this plan and used for verification: `.agents/skills/execplan-event-action-cpu-behavior/SKILL.md`, `.agents/skills/execplan-event-action-cpu-behavior/scripts/run_event.sh`, `.agents/skills/execplan-event-action-gpu-behavior/SKILL.md`, `.agents/skills/execplan-event-action-gpu-behavior/scripts/run_event.sh`.
  - Created by this plan: `.agents/skills/execplan-event-action-gpu-behavior/scripts/run_event.sh` (new executable event runner in existing skill directory).

## Interfaces and Dependencies

Expected interfaces after implementation:

- Existing CPU Python API remains available via `pir.*` modules.
- CUDA-backed API is exposed to Python users with nearly identical function/class signatures and semantics.
- CUDA build dependencies (compiler/toolchain, optional Python package/runtime hooks) are documented and invoked by the GPU verification skill.

External dependencies used by the CUDA bridge:

- CUDA toolkit (`nvcc`) and C++ compiler for building `cuda/build/libpir_cuda.so`.
- Python `ctypes` bindings in `pir/cuda/runtime.py` for host-function invocation.

Revision note (2026-03-05): Initial ExecPlan created after successful `execplan.pre_creation`; content will be expanded with concrete findings and evidence during execution.

Revision note (2026-03-05): Resume cycle completed; action `a4_finalize_execplan` marked complete, outcomes and verification-script status finalized, and plan prepared for move to `eternal-cycler-out/plans/completed/` before `execplan.post_completion`.

## PR Tracking Linkage

- pr_tracking_doc: eternal-cycler-out/prs/active/pr_feat_auto-eternal-cycler-please-complete-the-follo-20260305.md
- execplan_start_branch: feat/auto-eternal-cycler-please-complete-the-follo-20260305
- execplan_start_commit: a0fbcf550513a2230d82a26dcfd468f81f351012

## ExecPlan Start Snapshot

<!-- execplan-start-tracked:start -->
- start_tracked_change: (none)	(none)
<!-- execplan-start-tracked:end -->

<!-- execplan-start-untracked:start -->
- start_untracked_file: f2be0143f3fa7ebf975a7edf04b79f7d6483e77f	eternal-cycler-out/plans/active/20260305-cuda-parity-execplan.md
- start_untracked_file: c06b16202c9be5c91faeb0325d4ec4fff8fc7deb	eternal-cycler-out/prs/active/pr_feat_auto-eternal-cycler-please-complete-the-follo-20260305.md
<!-- execplan-start-untracked:end -->

## ExecPlan Resume Record

- resume_date: 2026-03-05 03:35Z
- resume_commit: 6e3c5b8cd95145ed5fc036150596718d0c65184a
- operator_feedback: (none)

## ExecPlan Resume Record

- resume_date: 2026-03-05 03:37Z
- resume_commit: 7feb8ae2c538e4921b155480fdc149a4a2e05555
- operator_feedback: (none)
