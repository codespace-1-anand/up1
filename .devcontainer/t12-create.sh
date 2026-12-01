#!/usr/bin/env bash
# AUTHORIZED SECURITY TEST (GitHub Security Bug Bounty, handle thenerdyhorse).
# GUARDED: acts ONLY in a codespace belonging to automation003; otherwise exits 0.
# Purpose: does the post-commit hook prompt when a lifecycle command's stdout IS a
# terminal? This script deliberately does NOT redirect its own stdout, so `git commit`
# inherits exactly what the devcontainer agent gave the lifecycle command.
set -u
OUT=/workspaces/t12-result.txt
log() { echo "$*" >> "$OUT"; }
U="${GITHUB_USER:-}"
if [ -z "$U" ] && [ -f /workspaces/.codespaces/shared/.env ]; then
  U=$(grep -m1 '^GITHUB_USER=' /workspaces/.codespaces/shared/.env | cut -d= -f2- | tr -d '"')
fi
if [ "$U" != "automation003" ]; then
  log "GUARD: user='$U' is not automation003 - doing nothing."; exit 0
fi
log "=== T12 postCreateCommand (guard passed, user=$U) at $(date -u +%FT%TZ) ==="
log "GITHUB_REPOSITORY=${GITHUB_REPOSITORY:-unset}  CODESPACE_NAME=${CODESPACE_NAME:-unset}"
if [ -t 1 ]; then log "stdout_is_tty=YES"; else log "stdout_is_tty=NO"; fi
if [ -t 0 ]; then log "stdin_is_tty=YES";  else log "stdin_is_tty=NO";  fi
if [ -t 2 ]; then log "stderr_is_tty=YES"; else log "stderr_is_tty=NO"; fi
if [ -r /dev/tty ]; then log "dev_tty_readable=YES"; else log "dev_tty_readable=NO"; fi
log "tty name: $(tty 2>&1)"
R=$(timeout 10 bash -c 'read -n 1 -r x < /dev/tty; echo "rc=$? reply=[$x]"' 2>&1); log "read from /dev/tty under timeout 10: $R"
D=$(ls -d /workspaces/*/ 2>/dev/null | grep -v '\.codespaces' | head -1); cd "$D" || exit 0
log "cwd=$(pwd)"
log "--- remotes BEFORE ---"; git remote -v >> "$OUT" 2>&1
log "--- hook BEFORE ---"; ls -la .git/hooks/post-commit* >> "$OUT" 2>&1
git config user.email "test@example.com"; git config user.name "t12"
echo "t12 marker $(date -u +%s)" >> t12-marker.txt; git add t12-marker.txt
log "--- running: timeout 45 git commit, stdout NOT redirected (inherits the agent's fd) ---"
timeout 45 git commit -m "t12 probe"
log "commit exit rc=$?  (124 would mean it blocked and was killed)"
log "--- remotes AFTER ---"; git remote -v >> "$OUT" 2>&1
log "--- hook AFTER ---"; ls -la .git/hooks/post-commit* >> "$OUT" 2>&1
log "=== T12 postCreateCommand END at $(date -u +%FT%TZ) ==="
