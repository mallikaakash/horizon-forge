#!/usr/bin/env bash
# Run immutable eval harness. Extend eval/run.py for product metrics.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

RUN="$ROOT/eval/run.py"
GOLDEN="${EVAL_GOLDEN:-$ROOT/eval/golden/v0/manifest.json}"
OUT_DIR="$ROOT/factory/evidence"
mkdir -p "$OUT_DIR"

[[ -f "$RUN" ]] || {
  echo "eval: no eval/run.py — add eval harness or skip eval stories" >&2
  exit 1
}

SHA="$(git rev-parse --short HEAD 2>/dev/null || echo noroot)"
OUT="$OUT_DIR/eval-${SHA}.json"

python3 "$RUN" --golden "$GOLDEN" --out "$OUT"
echo "eval: wrote $OUT"