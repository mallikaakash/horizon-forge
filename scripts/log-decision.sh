#!/usr/bin/env bash
# Append one row to factory/decisions.tsv
# Usage: log-decision.sh <phase> <decision> <why> <evidence> <result>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOG="$ROOT/factory/decisions.tsv"
PHASE="${1:?phase}"
DECISION="${2:?decision}"
WHY="${3:?why}"
EVIDENCE="${4:?evidence}"
RESULT="${5:?result}"

ts="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

sanitize() {
  local s="$1"
  s="${s//$'\t'/ }"
  s="${s//$'\n'/ }"
  case "$s" in [=+-@]*) s="'$s" ;; esac
  printf '%s' "$s"
}

if [[ ! -s "$LOG" ]]; then
  printf 'ts\tphase\tdecision\twhy\tevidence\tresult\n' >"$LOG"
fi

printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
  "$ts" \
  "$(sanitize "$PHASE")" \
  "$(sanitize "$DECISION")" \
  "$(sanitize "$WHY")" \
  "$(sanitize "$EVIDENCE")" \
  "$(sanitize "$RESULT")" >>"$LOG"

echo "logged: $PHASE — $DECISION"