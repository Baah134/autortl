#!/usr/bin/env bash
# Release re-hold driver. Calls tools/signoff.py UNCHANGED, one new campaign per call
# (--max-campaigns = archived campaigns + 1), so signoff's gate, archive and hold rule apply as is.
# Differences from one long signoff invocation, both about infrastructure only:
#  - before each campaign it waits until a one-line Codex probe no longer reports the usage limit;
#  - the per-tier cap of 6 campaigns counts only campaigns that produced a verdict (a history record);
#    an infrastructure no-verdict campaign (gate exit 3) is archived but not counted, per the rule that
#    infrastructure failures never count as attempts.
set -u
cd "$(dirname "$0")/.."
export PYTHONPATH="$(pwd -W)"
export AUTORTL_CODEX_BIN="C:/Users/<user>/AppData/Local/OpenAI/Codex/bin/9e1da79431da526b/codex.exe"
PY="C:/Users/<user>/autortl-private/venv-rehold/Scripts/python.exe"
DATE=2026-11-21
PREFIX=release-rehold
MAXV=6
LOG=logs/release-rehold-driver.txt
RUNNING=logs/rehold-driver.running

say() { echo "[driver $(date -u +%Y-%m-%dT%H:%M:%SZ)] $*" | tee -a "$LOG"; }

touch "$RUNNING"
trap 'rm -f "$RUNNING"' EXIT
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(pwd -W)/logs/rehold_keepawake.ps1" -RunningFile "$(pwd -W)/$RUNNING" &

probe() {
  local out
  out=$(cd "$TEMP" && timeout 300 "$AUTORTL_CODEX_BIN" exec --skip-git-repo-check "Reply with the single word OK" 2>&1)
  if echo "$out" | grep -qi "usage limit"; then return 1; fi
  echo "$out" | grep -q "OK"
}

tierinfo() {  # prints: verdict_campaigns held(0/1)
  "$PY" -c "
import json,sys,pathlib
p=pathlib.Path('curriculum/results.jsonl'); t=int(sys.argv[1])
r=[json.loads(l) for l in p.read_text(encoding='utf-8').splitlines() if l.strip()] if p.exists() else []
f=[x for x in r if x.get('tier')==t and x.get('full_tier') is True]
print(len(f), 1 if (f and f[-1].get('held')) else 0)" "$1"
}

for T in "$@"; do
  while true; do
    read -r V H <<<"$(tierinfo "$T")"
    if [ "$H" = 1 ]; then say "tier $T held after $V verdict campaigns"; break; fi
    if [ "$V" -ge "$MAXV" ]; then say "tier $T NOT held after $V verdict campaigns; stopping"; exit 1; fi
    until probe; do say "Codex usage limit (or probe failed); waiting 15 min"; sleep 900; done
    A=$(ls -d evidence/$DATE/$PREFIX-t$T-* 2>/dev/null | wc -l)
    K=$((A + 1))
    say "tier $T: launching campaign $K (verdict campaigns so far $V)"
    "$PY" -u tools/signoff.py --tiers "$T" --date "$DATE" --prefix "$PREFIX" --max-campaigns "$K" --python "$PY" >> "$LOG" 2>&1
    RC=$?
    say "tier $T campaign $K: signoff exit $RC"
    if [ "$RC" -eq 2 ]; then say "gate refused to run; stopping"; exit 2; fi
  done
done
say "all requested tiers held"
