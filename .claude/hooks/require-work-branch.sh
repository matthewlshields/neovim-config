#!/usr/bin/env bash
# PreToolUse hook (Bash): block `git commit` / `git push` unless on a fresh work branch.
#
# Rules (one branch per feature, fix, or operational effort):
#   1. Never commit/push on main or master.
#   2. Branch name must state the effort type:
#        feat/<slug>, fix/<slug>, ops/<slug>
#      optionally prefixed with claude/ (cloud sessions), e.g. claude/feat-file-tree.
#   3. A branch whose pull request is already merged or closed is finished:
#      start a new branch from origin/main instead of reusing it.
# Exit 2 blocks the tool call and shows stderr to Claude.
set -uo pipefail

input="$(cat)"
cmd="$(printf '%s' "$input" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null)"

# Only inspect commands that run git commit or git push.
printf '%s' "$cmd" | grep -Eq '(^|[;&|[:space:]])git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+(commit|push)([[:space:]]|$)' || exit 0

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0

# A command that creates/switches branch first (git checkout -b / switch -c) is judged by
# the branch it creates.
branch="$(printf '%s' "$cmd" | grep -Eo 'git[[:space:]]+(checkout[[:space:]]+-[bB]|switch[[:space:]]+-[cC])[[:space:]]+[^[:space:];&|]+' | awk '{print $NF}' | tail -1)"
new_branch=1
if [[ -z "$branch" ]]; then
  branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)"
  new_branch=0
fi

block() {
  cat >&2 <<EOF
Blocked: $1
Start a new branch from the latest main for each feature, fix, or operational effort:
  git fetch origin main && git checkout -b <type>/<slug> origin/main
where <type> is feat, fix, or ops (cloud sessions: claude/<type>-<slug>).
EOF
  exit 2
}

# Pushing to main/master from any branch (git push origin main, HEAD:main).
printf '%s' "$cmd" | grep -Eq 'git[[:space:]]+push[^;&|]*[[:space:]:](main|master)([[:space:]]|$)' \
  && block "pushing to main/master is not allowed; open a pull request."

case "$branch" in
  main|master|HEAD|"") block "committing or pushing on '$branch' is not allowed." ;;
esac

[[ "$branch" =~ ^(claude/)?(feat|fix|ops)[/-][a-z0-9] ]] \
  || block "branch '$branch' does not name its effort type (feat/, fix/, ops/)."

# Reject reuse of a branch whose PR is merged or closed (needs gh; skipped if unavailable).
if [[ $new_branch -eq 0 ]] && command -v gh >/dev/null; then
  repo="$(git remote get-url origin 2>/dev/null | sed -E 's#(\.git)?$##; s#.*[:/]([^/]+/[^/]+)$#\1#')"
  owner="${repo%%/*}"
  closed="$(gh api "repos/$repo/pulls?state=closed&head=$owner:$branch&per_page=1" --jq '.[0].number // empty' 2>/dev/null)"
  open="$(gh api "repos/$repo/pulls?state=open&head=$owner:$branch&per_page=1" --jq '.[0].number // empty' 2>/dev/null)"
  if [[ -n "$closed" && -z "$open" ]]; then
    block "branch '$branch' belongs to PR #$closed, which is already merged or closed."
  fi
fi

exit 0
