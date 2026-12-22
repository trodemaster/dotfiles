#!/bin/bash
# chezmoi hook, run before apply and update: fast-forward ~/Developer/machine-cfg to its upstream before
# chezmoi reads any template, so the new content is what gets applied. (A run_ script is too late for
# .chezmoiignore.) Never fails the apply: a missing checkout is skipped; a failed pull
# (dirty/conflicting tree, diverged branch, no network, auth) only prints a warning.
DIR="$HOME/Developer/machine-cfg"

[ -d "$DIR/.git" ] || exit 0
[[ " ${CHEZMOI_ARGS:-} " =~ \ (--dry-run|-[a-zA-Z]*n[a-zA-Z]*)\  ]] && exit 0 # a dry run changes nothing

warn() { echo "warning: machine-cfg not updated: $*" >&2; }

cd "$DIR" || { warn "cannot cd to $DIR"; exit 0; }

# HTTPS remote; git's configured credential helper supplies the login. Never prompt: a
# prompt would hang the apply.
export GIT_TERMINAL_PROMPT=0

# direnv picks the right GitHub account (GH_CONFIG_DIR) from .envrc; it only fires in an
# interactive shell, so wrap the pull the way ~/.bash_env does.
GIT=(git)
if command -v direnv >/dev/null 2>&1; then GIT=(direnv exec "$DIR" git); fi

TIMEOUT=()
if command -v timeout >/dev/null 2>&1; then TIMEOUT=(timeout 60); fi

if out=$("${TIMEOUT[@]}" "${GIT[@]}" pull --ff-only --quiet 2>&1); then
    [ -n "$out" ] && echo "$out"
    echo "machine-cfg: up to date ($(git rev-parse --short HEAD))"
else
    # drop git's multi-line "hint:" advice; keep the fatal:/error: lines, joined on one line
    warn "$(printf '%s\n' "$out" | grep -v '^hint:' | grep -v '^[[:space:]]*$' | tr '\n' ' ' | sed 's/ *$//')"
fi
exit 0
