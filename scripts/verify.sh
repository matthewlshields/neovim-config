#!/usr/bin/env bash
# Verify this config starts cleanly in a throwaway Neovim environment.
#
# - Uses `nvim` from PATH if it is 0.13+, else downloads the nightly build into
#   ~/.cache/nvim-verify (set NVIM=/path/to/nvim to choose a binary).
# - Runs with separate XDG dirs, so your real plugins/state are untouched.
# - Installs plugins, which updates nvim-pack-lock.json in the repo: commit it.
# - Runs scripts/verify.lua: startup errors, required keymaps, file tree window.
#
# Usage: scripts/verify.sh            (exit 0 = pass)
#        KEEP=1 scripts/verify.sh     (keep the temp dir for inspection)
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/nvim-verify"

version_ok() { "$1" --version 2>/dev/null | head -1 | grep -Eq 'NVIM v0\.(1[3-9]|[2-9][0-9])|NVIM v[1-9]'; }

nvim="${NVIM:-}"
if [[ -z "$nvim" ]]; then
  if command -v nvim >/dev/null && version_ok nvim; then
    nvim="nvim"
  else
    case "$(uname -s)-$(uname -m)" in
      Linux-x86_64) asset=nvim-linux-x86_64 ;;
      Linux-aarch64) asset=nvim-linux-arm64 ;;
      Darwin-arm64) asset=nvim-macos-arm64 ;;
      Darwin-x86_64) asset=nvim-macos-x86_64 ;;
      *) echo "verify: no prebuilt Neovim for $(uname -sm); set NVIM=" >&2; exit 1 ;;
    esac
    nvim="$cache/$asset/bin/nvim"
    if [[ ! -x "$nvim" ]]; then
      echo "verify: downloading Neovim nightly ($asset)"
      mkdir -p "$cache"
      curl -fsSL "https://github.com/neovim/neovim/releases/download/nightly/$asset.tar.gz" \
        | tar xz -C "$cache"
    fi
  fi
fi
echo "verify: $("$nvim" --version | head -1)"

tmp="$(mktemp -d)"
[[ -n "${KEEP:-}" ]] && echo "verify: temp dir $tmp" || trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/config"
ln -s "$repo" "$tmp/config/nvim"
# NVIM_APPNAME picks the config dir name; pin it so an inherited value
# (e.g. nvim-edge) can't point Neovim away from the linked repo.
export NVIM_APPNAME=nvim
export XDG_CONFIG_HOME="$tmp/config" XDG_DATA_HOME="$tmp/data" \
  XDG_STATE_HOME="$tmp/state" XDG_CACHE_HOME="$tmp/cache"

# Portable time limit: GNU timeout, Homebrew gtimeout, else perl alarm (stock macOS).
limit() {
  local secs="$1"; shift
  if command -v timeout >/dev/null; then timeout "$secs" "$@"
  elif command -v gtimeout >/dev/null; then gtimeout "$secs" "$@"
  else perl -e 'alarm shift; exec @ARGV' "$secs" "$@"
  fi
}

# First run installs plugins (vim.pack prompts are auto-accepted headless).
limit 300 "$nvim" --headless -c 'qa' >"$tmp/install.log" 2>&1 || true

# Second run: plugins present; check for errors. Neovim must also exit cleanly
# (a hang on exit after printing PASS still fails).
status=0
limit 120 "$nvim" --headless -c "luafile $repo/scripts/verify.lua" 2>&1 | tee "$tmp/verify.log" \
  || status=$?
# Unsilenced errors in init files print "Error detected while processing" / "E123:".
if grep -Eq 'Error detected while processing|^E[0-9]+:' "$tmp/verify.log"; then
  echo "verify: startup errors above" >&2
elif [[ $status -ne 0 ]]; then
  echo "verify: Neovim exited with status $status" >&2
elif grep -q '^VERIFY PASS' "$tmp/verify.log"; then
  exit 0
fi
echo "verify: FAILED (install log: $tmp/install.log)" >&2
[[ -z "${KEEP:-}" ]] && cat "$tmp/install.log" >&2
exit 1
