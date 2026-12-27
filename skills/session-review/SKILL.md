---
name: session-review
description: Review the current Claude Code session for friction (permission prompts, denied or sandbox-blocked commands, retries, skills that misfired) and propose settings and skill changes that prevent it next time. Use when asked to review the session, tune permissions, or reduce prompts based on what just happened.
allowed-tools: Read, Bash(jq *), Bash(git status *), Bash(git diff *), Bash(git log *)
---

# Session review

Find what slowed this session down, propose the smallest change that fixes each cause, and apply only what the user accepts.

To build an allowlist from many past sessions, the bundled `/fewer-permission-prompts` is the better tool.

## 1. Find the friction

Look back through this conversation for:

- **Prompts and denials**, for Bash and for MCP tools.
- **Every `dangerouslyDisableSandbox: true`**: what was blocked (a path, a host, a socket, a signal)?
- **Commands that failed and were retried**: what would have made the first try work?
- **Skills**: one that should have loaded and didn't, one that loaded for the wrong task, or one that gave wrong instructions. Wrong instructions are the most valuable finding. Quote the line and what really happened.

Then read `~/.claude/settings.json` and the project's `.claude/settings.json`, so you don't propose what is already there.

## 2. Choose the fix

| Cause | Fix |
|---|---|
| A safe command prompts | `permissions.allow`, as narrow as what was used: `Bash(gh pr view *)`, not `Bash(gh *)` |
| A write outside the allowed folders | `sandbox.filesystem.allowWrite` for that folder, after the secrets check below |
| A host is blocked | `sandbox.network.allowedDomains` |
| A tool can't work in the sandbox | `sandbox.excludedCommands`. `"foo"` matches only `foo` with no arguments, so write `"foo *"`. A call with a `cd`, redirect or `$(...)`, or piped to a command that isn't excluded, stays sandboxed anyway |
| A rule Claude must follow every time | A hook. Text in a skill or `CLAUDE.md` is guidance only |
| A skill was wrong or didn't load | Edit that skill |

A one-off needs no change. Neither does an escape that was right to need approval.

**Never propose allowing these without a prompt:** `sudo`; deleting or discarding work (`rm -rf`, `git reset --hard`, `git clean`, `git checkout --`); force pushes; merging, closing or releasing on GitHub; dropping database objects; writing to system folders; and anything that prints credentials (`gh auth token`, `direnv export`, files in `~/.ssh` or `~/.aws`). Interpreters such as `python3 *`, `node *` and `npx *` can run anything, so allow a specific script instead.

**Secrets check for a new `allowWrite` folder:** list likely secret files first, by name only.

```bash
find <path> -maxdepth 4 \( -iname "*.pem" -o -iname "*.key" -o -iname "id_*" -o -iname ".env*" \
  -o -iname "*credential*" -o -iname "*token*" -o -iname "*secret*" -o -iname "*.p12" -o -iname ".netrc" \) 2>/dev/null
```

Block each one found by its exact path. Use `denyRead` and `denyWrite` for a fixed secret such as an ssh key, but only `denyRead` for a file that a tool here has to write, such as a generated certificate key.

## 3. Propose

Show each change as a diff, with the file it goes in and the moment in this session that caused it. List what you left out and why. Then ask which to apply, and wait.

**Put the change where it will last.** If chezmoi builds `~/.claude/settings.json`, a direct edit is overwritten at the next apply. When `~/Developer/machine-cfg/claude/settings.json` exists, edit the right layer there instead, as that repo's `CLAUDE.md` explains. Something only one project needs goes in that project's `.claude/settings.json`.

## 4. Apply

Make the accepted edits, check each file with `jq empty <file>`, and check that the merged result is what you meant (`chezmoi cfg diff ~/.claude/settings.json` for machine-cfg).

Then run `git status` in each repo this session touched, and offer to commit and push what is left. Stage files by name. Follow the repo's own branch rules. If it has none and you are on the main branch of a shared repo, make a branch.
