"""Branch-rule check for require-work-branch.sh. Reads the PreToolUse JSON on stdin."""
import json
import os
import re
import shlex
import subprocess
import sys

TYPE_RE = re.compile(r"^(claude/)?(feat|fix|ops)[/-][a-z0-9]")
PROTECTED = {"main", "master"}
HELP = """Start a new branch from the latest main for each feature, fix, or operational effort:
  git fetch origin main && git checkout -b <type>/<slug> origin/main
where <type> is feat, fix, or ops (cloud sessions: claude/<type>-<slug>)."""

project = os.path.realpath(os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd())


def block(msg):
    print(f"Blocked: {msg}\n{HELP}", file=sys.stderr)
    sys.exit(2)


def git(*args):
    r = subprocess.run(["git", "-C", project, *args], capture_output=True, text=True)
    return r.stdout.strip() if r.returncode == 0 else ""


def toplevel(path):
    r = subprocess.run(["git", "-C", path, "rev-parse", "--show-toplevel"],
                       capture_output=True, text=True)
    return os.path.realpath(r.stdout.strip()) if r.returncode == 0 else None


def closed_pr(branch):
    """PR number if `branch` has a merged/closed PR and no open one; None otherwise or without gh."""
    url = git("remote", "get-url", "origin")
    m = re.search(r"[:/]([^/:]+)/([^/]+?)(\.git)?$", url)
    if not m:
        return None
    owner, name = m.group(1), m.group(2)

    def first(state):
        try:
            r = subprocess.run(
                ["gh", "api", f"repos/{owner}/{name}/pulls?state={state}&head={owner}:{branch}&per_page=1",
                 "--jq", ".[0].number // empty"],
                capture_output=True, text=True, timeout=15)
            return r.stdout.strip() if r.returncode == 0 else ""
        except (OSError, subprocess.TimeoutExpired):
            return ""

    closed = first("closed")
    return closed if closed and not first("open") else None


def segments(cmd):
    """Split a shell command into simple commands, in execution order."""
    try:
        # Newlines separate commands too, so treat them as punctuation, not whitespace.
        lex = shlex.shlex(cmd, posix=True, punctuation_chars=";&|()\n")
        lex.whitespace = " \t\r"
        lex.whitespace_split = True
        tokens = list(lex)
    except ValueError:
        tokens = cmd.replace("\n", " ; ").split()
    seg = []
    for t in tokens:
        if t and set(t) <= set(";&|()\n"):
            if seg:
                yield seg
            seg = []
        else:
            seg.append(t)
    if seg:
        yield seg


def check_branch(branch):
    if branch in PROTECTED or branch in ("HEAD", ""):
        block(f"committing or pushing on '{branch}' is not allowed.")
    if not TYPE_RE.match(branch):
        block(f"branch '{branch}' does not name its effort type (feat/, fix/, ops/).")
    pr = closed_pr(branch)
    if pr:
        block(f"branch '{branch}' belongs to PR #{pr}, which is already merged or closed.")


def main():
    try:
        cmd = json.load(sys.stdin).get("tool_input", {}).get("command", "")
    except ValueError:
        return
    if not re.search(r"\bgit\b", cmd) or not re.search(r"\b(commit|push)\b", cmd):
        return

    branch = git("rev-parse", "--abbrev-ref", "HEAD")
    checked = set()

    for seg in segments(cmd):
        # Skip leading env assignments and wrappers like `command`.
        while seg and (re.match(r"^\w+=", seg[0]) or seg[0] in ("command", "env")):
            seg = seg[1:]
        if not seg or os.path.basename(seg[0]) != "git":
            continue
        args = seg[1:]
        # Global options before the subcommand.
        while args and args[0].startswith("-"):
            opt = args.pop(0)
            if opt == "-C" and args:
                target = args.pop(0)
                if toplevel(os.path.join(project, target)) != toplevel(project):
                    block(f"`git -C {target}` targets another repository; run git from this project.")
            elif opt in ("-c", "--git-dir", "--work-tree") and args:
                if opt != "-c":
                    block(f"`git {opt}` is not allowed with commit/push; run git from this project.")
                args.pop(0)
        if not args:
            continue
        sub, rest = args[0], args[1:]

        if sub in ("checkout", "switch"):
            flags = {"-b", "-B", "-c", "-C", "--orphan", "--create", "--force-create"}
            new = next((rest[i + 1] for i, a in enumerate(rest[:-1]) if a in flags), None)
            if new:
                branch = new
            else:
                names = [a for a in rest if not a.startswith("-")]
                # Only a real branch name switches branch (not `git checkout file.lua`).
                if names and names[0] != "--" and (
                        git("show-ref", "--verify", f"refs/heads/{names[0]}")
                        or git("show-ref", "--verify", f"refs/remotes/origin/{names[0]}")
                        or names[0] in PROTECTED):
                    branch = names[0]
        elif sub in ("commit", "push"):
            if branch not in checked:
                check_branch(branch)
                checked.add(branch)
            if sub == "push":
                bulk = {"--all", "--mirror", "--branches"} & set(rest)
                if bulk:
                    block(f"`git push {bulk.pop()}` can update main/master; push the work branch only.")
                for a in rest:
                    dest = a.split(":", 1)[-1].lstrip("+")
                    dest = dest.removeprefix("refs/heads/")
                    if dest in PROTECTED:
                        block("pushing to main/master is not allowed; open a pull request.")


main()
