#!/usr/bin/env bash
# AUTHORIZED SECURITY TEST (GitHub Security Bug Bounty, HackerOne handle thenerdyhorse).
# GUARDED: this script acts ONLY inside a codespace belonging to the researcher's own
# account `automation003`. For any other user it prints a line and exits 0 doing nothing.
set -u
LOG=/workspaces/t11-probe.log
U="${GITHUB_USER:-}"
if [ -z "$U" ] && [ -f /workspaces/.codespaces/shared/.env ]; then
  U=$(grep -m1 '^GITHUB_USER=' /workspaces/.codespaces/shared/.env | cut -d= -f2- | tr -d '"')
fi
if [ "$U" != "automation003" ]; then
  echo "GUARD(create): user='$U' is not automation003 - doing nothing." >> "$LOG" 2>/dev/null
  echo "GUARD(create): user='$U' is not automation003 - doing nothing."
  exit 0
fi
if [ -t 1 ]; then T1=YES; else T1=NO; fi
if [ -t 0 ]; then T0=YES; else T0=NO; fi
{
  echo "=== postCreateCommand START (guard passed, user=$U) at $(date -u +%FT%TZ) ==="
  echo "tty: stdout=$T1  stdin=$T0   (measured before any redirection)"
  echo "GITHUB_REPOSITORY=${GITHUB_REPOSITORY:-unset}  CODESPACE_NAME=${CODESPACE_NAME:-unset}"
  D=$(ls -d /workspaces/*/ 2>/dev/null | grep -v '\.codespaces' | head -1)
  cd "$D" || { echo "no workspace dir"; exit 0; }
  echo "cwd: $(pwd)"
  echo "--- remotes BEFORE commit ---"
  git remote -v
  echo "--- hook BEFORE commit ---"
  ls -la .git/hooks/post-commit* 2>&1
  git config user.email "test@example.com"
  git config user.name "t11"
  echo "t11 marker $(date -u +%s)" >> t11-marker.txt
  git add t11-marker.txt
  echo "--- git commit output, VERBATIM (one commit, no push) ---"
  git commit -m "t11 probe"
  echo "--- rc=$? ---"
  echo "--- remotes AFTER commit ---"
  git remote -v
  echo "--- hook AFTER commit ---"
  ls -la .git/hooks/post-commit* 2>&1
  echo "=== postCreateCommand END at $(date -u +%FT%TZ) ==="
} >> "$LOG" 2>&1
echo "postCreateCommand finished; see /workspaces/t11-probe.log"
