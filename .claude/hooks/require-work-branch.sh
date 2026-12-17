#!/usr/bin/env bash
# PreToolUse hook (Bash): block `git commit` / `git push` unless on a fresh work branch.
#
# Rules (one branch per feature, fix, or operational effort):
#   1. Never commit/push on main or master, and never push to main/master.
#   2. Branch name must state the effort type:
#        feat/<slug>, fix/<slug>, ops/<slug>
#      optionally prefixed with claude/ (cloud sessions), e.g. claude/feat-file-tree.
#   3. A branch whose pull request is already merged or closed is finished:
#      start a new branch from origin/main instead of reusing it.
# The command is walked in execution order, so branch switches before or after a
# commit are judged correctly. `git -C <dir>` is allowed only for this repository.
# Exit 2 blocks the tool call and shows stderr to Claude.
exec python3 "$(dirname "$0")/require_work_branch.py"
