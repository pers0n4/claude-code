#!/usr/bin/env bash
set -euo pipefail

# --plugin-dir multiple directory loading bug reproduction script
# https://github.com/anthropics/claude-code/issues/XXXX
#
# Usage:
#   cd repro/plugin-dir-multi-load
#   bash run-test.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ALPHA_DIR="$SCRIPT_DIR/plugin-alpha"
BETA_DIR="$SCRIPT_DIR/plugin-beta"
RESULTS="/tmp/plugin-dir-repro-results"

pass=0
fail=0

run_test() {
  local label="$1"
  shift
  local expected_alpha="$1"
  local expected_beta="$2"
  shift 2

  rm -rf "$RESULTS"
  # Run claude in print mode; suppress stdout/stderr
  env -u CLAUDECODE claude "$@" -p "say hi" >/dev/null 2>&1 &
  local pid=$!
  # Wait up to 30 seconds
  local waited=0
  while kill -0 "$pid" 2>/dev/null && [ "$waited" -lt 30 ]; do
    sleep 1
    waited=$((waited + 1))
  done
  kill -0 "$pid" 2>/dev/null && kill "$pid" 2>/dev/null
  wait "$pid" 2>/dev/null || true

  local got_alpha="No"
  local got_beta="No"
  [ -f "$RESULTS/alpha-loaded.txt" ] && got_alpha="Yes"
  [ -f "$RESULTS/beta-loaded.txt" ] && got_beta="Yes"

  local status="PASS"
  if [ "$got_alpha" != "$expected_alpha" ] || [ "$got_beta" != "$expected_beta" ]; then
    status="FAIL"
    fail=$((fail + 1))
  else
    pass=$((pass + 1))
  fi

  printf "  %-40s alpha=%-3s beta=%-3s  [%s]\n" "$label" "$got_alpha" "$got_beta" "$status"
}

echo ""
echo "=== --plugin-dir multi-load bug reproduction ==="
echo "Claude Code version: $(claude --version 2>/dev/null || echo 'unknown')"
echo ""

# Test 1: single alpha
run_test "Single: alpha only" "Yes" "No" \
  --plugin-dir "$ALPHA_DIR"

# Test 2: single beta
run_test "Single: beta only" "No" "Yes" \
  --plugin-dir "$BETA_DIR"

# Test 3: repeated flag (alpha, beta)
run_test "Repeated: alpha then beta" "Yes" "Yes" \
  --plugin-dir "$ALPHA_DIR" --plugin-dir "$BETA_DIR"

# Test 4: repeated flag (beta, alpha)
run_test "Repeated: beta then alpha" "Yes" "Yes" \
  --plugin-dir "$BETA_DIR" --plugin-dir "$ALPHA_DIR"

# Test 5: variadic (space-separated)
run_test "Variadic: alpha beta" "Yes" "Yes" \
  --plugin-dir "$ALPHA_DIR" "$BETA_DIR"

echo ""
echo "=== Results: $pass passed, $fail failed ==="

# Cleanup
rm -rf "$RESULTS"

if [ "$fail" -gt 0 ]; then
  echo ""
  echo "Bug confirmed: only the last --plugin-dir is loaded."
  exit 1
else
  echo ""
  echo "All plugins loaded correctly. Bug may be fixed."
  exit 0
fi
