#!/usr/bin/env bash
# test.sh — run the test suite, optionally filtering by module name
#
# Usage:
#   bash scripts/test.sh           # run all tests
#   bash scripts/test.sh Maybe     # run only tests matching "Maybe"
#   bash scripts/test.sh Store     # run only Store comonad tests

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$ROOT"

if [[ $# -gt 0 ]]; then
  PATTERN="$1"
  echo "Running tests matching: $PATTERN"
  cabal test all --test-option="-p" --test-option="$PATTERN" \
        --test-show-details=streaming
else
  echo "Running all tests..."
  cabal test all --test-show-details=streaming
fi
