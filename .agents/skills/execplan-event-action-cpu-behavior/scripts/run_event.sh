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

collect_changed_paths() {
  {
    git diff --name-only --relative HEAD --
    git ls-files --others --exclude-standard
  } | sed '/^$/d' | sort -u
}

has_foundational_change() {
  local path
  while IFS= read -r path; do
    case "$path" in
      pir/protocols.py|pir/__init__.py|pir/primitives/*|requirements.txt|tests/*)
        return 0
        ;;
    esac
  done < <(collect_changed_paths)
  return 1
}

derive_test_targets() {
  local path
  declare -A targets=()

  while IFS= read -r path; do
    case "$path" in
      pir/rms24/*|tests/test_correctness.py)
        targets["tests/test_correctness.py"]=1
        ;;
      pir/plinko/*|tests/test_plinko_pir.py|tests/test_prp.py|tests/test_pmns.py|tests/test_iprf.py|tests/test_plinko_utils.py)
        targets["tests/test_plinko_pir.py"]=1
        targets["tests/test_prp.py"]=1
        targets["tests/test_pmns.py"]=1
        targets["tests/test_iprf.py"]=1
        targets["tests/test_plinko_utils.py"]=1
        ;;
      pir/keyword_pir/*|tests/test_keyword_pir.py|tests/test_cuckoo.py)
        targets["tests/test_keyword_pir.py"]=1
        targets["tests/test_cuckoo.py"]=1
        ;;
      pir/protocols.py|pir/primitives/*|pir/__init__.py)
        echo "__FULL__"
        return 0
        ;;
    esac
  done < <(collect_changed_paths)

  if [[ ${#targets[@]} -eq 0 ]]; then
    return 1
  fi

  printf '%s\n' "${!targets[@]}" | sort
}

commands=()

filter_expr="${EXECPLAN_TEST_FILTER:-}"
if [[ -n "${EXECPLAN_TEST_TARGETS:-}" ]]; then
  mapfile -t scoped_targets < <(printf '%s\n' "$EXECPLAN_TEST_TARGETS" | tr ', ' '\n' | sed '/^$/d')
else
  if targets_output="$(derive_test_targets 2>/dev/null)"; then
    if [[ "$targets_output" == "__FULL__" ]]; then
      scoped_targets=()
    else
      mapfile -t scoped_targets < <(printf '%s\n' "$targets_output" | sed '/^$/d')
    fi
  else
    scoped_targets=()
  fi
fi

run_full="${EXECPLAN_RUN_FULL_TESTS:-auto}"
if [[ "$run_full" != "0" && "$run_full" != "1" && "$run_full" != "auto" ]]; then
  echo "COMMANDS=none"
  echo "FAILURE_SUMMARY=invalid EXECPLAN_RUN_FULL_TESTS value: $run_full (expected 0|1|auto)"
  echo "STATUS=fail"
  exit 1
fi

if [[ "$run_full" == "auto" ]]; then
  run_full="0"
  if [[ "${EXECPLAN_SCOPE_COMPLETE:-0}" == "1" || "${EXECPLAN_FOUNDATIONAL_CHANGE:-0}" == "1" ]]; then
    run_full="1"
  elif has_foundational_change; then
    run_full="1"
  elif [[ ${#scoped_targets[@]} -eq 0 ]]; then
    # No reliable scope signal: run full suite.
    run_full="1"
  fi
fi

if [[ "$run_full" == "1" ]]; then
  test_cmd=(python3 -m pytest tests -q)
  if [[ -n "$filter_expr" ]]; then
    test_cmd+=( -k "$filter_expr" )
  fi
else
  test_cmd=(python3 -m pytest -q)
  for t in "${scoped_targets[@]}"; do
    test_cmd+=("$t")
  done
  if [[ -n "$filter_expr" ]]; then
    test_cmd+=( -k "$filter_expr" )
  fi
fi

commands+=("${test_cmd[*]}")
if ! "${test_cmd[@]}"; then
  echo "COMMANDS=$(IFS=' | '; echo "${commands[*]}")"
  if [[ "$run_full" == "1" ]]; then
    echo "FAILURE_SUMMARY=full CPU pytest command failed"
  else
    echo "FAILURE_SUMMARY=scoped CPU pytest command failed"
  fi
  echo "STATUS=fail"
  exit 1
fi

echo "COMMANDS=$(IFS=' | '; echo "${commands[*]}")"
echo "FAILURE_SUMMARY=none"
echo "STATUS=pass"
