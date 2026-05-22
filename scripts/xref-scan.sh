#!/usr/bin/env bash
# xref-scan.sh — scan /experiments for theory cross-references and
#                write CONNECTIONS.md in the playground root.
#
# Usage: bash scripts/xref-scan.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
EXPERIMENTS="$(cd "$ROOT/../.." && pwd)"  # /experiments/haskell/monads/../../..
# Adjust if experiments is not 3 levels up:
if [[ ! -d "$EXPERIMENTS/topologies" ]]; then
  EXPERIMENTS="$HOME/experiments"
fi

OUT="$ROOT/CONNECTIONS.md"

KEYWORDS=(operad topos institution dendroidal dendritic coalgebra comonad sheaf cofree)

echo "# Connections to /experiments (auto-generated)" > "$OUT"
echo "" >> "$OUT"
echo "*Run \`make xref\` to regenerate.  Experiments root: \`$EXPERIMENTS\`*" >> "$OUT"
echo "" >> "$OUT"
echo "---" >> "$OUT"
echo "" >> "$OUT"

for kw in "${KEYWORDS[@]}"; do
  echo "## Keyword: \`$kw\`" >> "$OUT"
  echo "" >> "$OUT"

  hits=$(grep -rli "$kw" "$EXPERIMENTS" \
         --include="*.hs" --include="*.md" --include="*.agda" \
         --exclude-dir=".git" --exclude-dir="dist-newstyle" \
         --exclude-dir=".stack-work" 2>/dev/null | \
         grep -v "$ROOT" | head -15 || true)

  if [[ -z "$hits" ]]; then
    echo "*No hits found.*" >> "$OUT"
  else
    while IFS= read -r f; do
      rel="$(realpath --relative-to="$EXPERIMENTS" "$f")"
      echo "- \`$rel\`" >> "$OUT"
    done <<< "$hits"
  fi

  echo "" >> "$OUT"
done

echo "Written: $OUT"
