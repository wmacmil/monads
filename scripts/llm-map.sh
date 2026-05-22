#!/usr/bin/env bash
# llm-map.sh — map a claude prompt across all .hs source files
#
# Usage:
#   ./scripts/llm-map.sh "explain the key monad law demonstrated in this file"
#   ./scripts/llm-map.sh "identify connections to operads or topoi"
#   ./scripts/llm-map.sh "suggest one additional test for this module"
#
# Output goes to docs/llm-output/<module-name>.md
# Requires: claude CLI  (https://claude.ai/code)

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <prompt>" >&2
  exit 1
fi

PROMPT="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
OUT_DIR="$ROOT/docs/llm-output"
mkdir -p "$OUT_DIR"

echo "Mapping prompt across $(find "$ROOT/src" -name '*.hs' | wc -l | tr -d ' ') source files..."
echo ""

find "$ROOT/src" -name '*.hs' | sort | while read -r file; do
  rel="$(realpath --relative-to="$ROOT/src" "$file")"
  out_name="${rel//\//_}"
  out_name="${out_name%.hs}.md"
  out_path="$OUT_DIR/$out_name"

  echo "→ $rel"
  {
    echo "# LLM output for \`$rel\`"
    echo ""
    echo "**Prompt:** $PROMPT"
    echo ""
    echo "---"
    echo ""
    # Feed the file as context, then ask the prompt
    claude --print "The following is a Haskell module from a (co)monad playground. $PROMPT

---

$(cat "$file")"
  } > "$out_path" 2>&1
  echo "  saved → docs/llm-output/$out_name"
done

echo ""
echo "Done. Results in $OUT_DIR"
