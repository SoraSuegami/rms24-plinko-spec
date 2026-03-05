#!/usr/bin/env bash
set -euo pipefail

PLAN=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --plan)
      PLAN="${2:-}"
      shift 2
      ;;
    -h|--help)
      echo "Usage: run_event.sh --plan <plan_md>"
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

if [[ -z "$PLAN" || ! -f "$PLAN" ]]; then
  echo "COMMANDS=none"
  echo "FAILURE_SUMMARY=plan file not found"
  echo "STATUS=fail"
  exit 1
fi

commands=()

build_cmd=(./cuda/build_cuda.sh)
commands+=("${build_cmd[*]}")
if ! "${build_cmd[@]}"; then
  echo "COMMANDS=$(IFS=' | '; echo "${commands[*]}")"
  echo "FAILURE_SUMMARY=CUDA build failed"
  echo "STATUS=fail"
  exit 1
fi

if [[ -n "${EXECPLAN_GPU_TEST_TARGETS:-}" ]]; then
  mapfile -t gpu_targets < <(printf '%s\n' "$EXECPLAN_GPU_TEST_TARGETS" | tr ', ' '\n' | sed '/^$/d')
else
  mapfile -t gpu_targets < <(find tests -maxdepth 1 -type f -name 'test_cuda_*.py' | sort)
fi

if [[ ${#gpu_targets[@]} -eq 0 ]]; then
  echo "COMMANDS=$(IFS=' | '; echo "${commands[*]}")"
  echo "FAILURE_SUMMARY=no CUDA tests found (expected tests/test_cuda_*.py)"
  echo "STATUS=fail"
  exit 1
fi

test_cmd=(python3 -m pytest -q)
for t in "${gpu_targets[@]}"; do
  test_cmd+=("$t")
done
if [[ -n "${EXECPLAN_GPU_TEST_FILTER:-}" ]]; then
  test_cmd+=(-k "$EXECPLAN_GPU_TEST_FILTER")
fi

commands+=("PIR_CUDA_STRICT=1 ${test_cmd[*]}")
if ! PIR_CUDA_STRICT=1 "${test_cmd[@]}"; then
  echo "COMMANDS=$(IFS=' | '; echo "${commands[*]}")"
  echo "FAILURE_SUMMARY=CUDA pytest command failed"
  echo "STATUS=fail"
  exit 1
fi

echo "COMMANDS=$(IFS=' | '; echo "${commands[*]}")"
echo "FAILURE_SUMMARY=none"
echo "STATUS=pass"
