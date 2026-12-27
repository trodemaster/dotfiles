---
name: direnv
description: How direnv reaches Claude Code and VS Code Copilot shells through BASH_ENV and chezmoi. Use when an environment variable is missing or wrong in a Bash tool call, a credential switch (such as GH_CONFIG_DIR) doesn't take effect, an .envrc is blocked, or when editing .envrc files, dot_bash_env.tmpl, or the direnv entries in settings.json.
---

# direnv in agent shells

Every `Bash` tool call is a new non-interactive bash process. Only the working directory carries over. Bash sources `$BASH_ENV` (`~/.bash_env`) at startup, and that file loads the `.envrc` for the current directory. It also wraps `cd`, so the environment is resolved again after each directory change.

- `cd <repo> && git push` works in one call: the `cd` wrapper loads that repo's `.envrc` first, and unloads the previous one.
- `git -C <repo>` and `gh -R <repo>` don't change directory, so they run with the wrong credentials.
- A command that starts in the repo already has the right environment.

**Never run `direnv export`, `direnv exec` or `direnv dump`, or print the whole environment.** They put secrets in the transcript. To check a secret, print only whether it is set: `echo "${VAR:+set}"`.

## A variable is missing or wrong

Check in this order:

1. `pwd`: is the shell where you think it is?
2. `direnv status`: is there an `.envrc`, and is it allowed? A blocked one also prints `bash_env: direnv failed to resolve env for ...` on stderr. Read the `.envrc`, then run `direnv allow` in that directory. It only records trust, so run the original command in the next call.
3. `echo $BASH_ENV`: if it is empty, the settings below are missing, and nothing in `~/.bash_env` ever ran.
4. `~/.config/direnv/direnv.toml`: a stale `[whitelist] prefix` can point at an old project root.
5. Only then suspect `dot_bash_env.tmpl`. Before you edit it, read [reference.md](reference.md): each odd-looking line there prevents a specific failure.

## .envrc files

They are local to the machine, ignored by git, and need `direnv allow` after every edit. The usual one picks a GitHub account:

```bash
export GH_CONFIG_DIR="$HOME/.config/gh-<account>"
```

## Where each piece lives

| Piece | Source |
|---|---|
| `~/.bash_env` | `dotfiles/home/dot_bash_env.tmpl`, plus `machine-cfg/bash_env` and `machine-cfg/<host>/bash_env`, added when chezmoi renders it |
| Interactive shells | `direnv hook bash` in `~/.bash_profile` |
| VS Code Copilot | `~/.bashrc` exports and sources `BASH_ENV`. Needs `"chat.agentHost.shellTool.initScript.enabled": true` in `machine-cfg/copilot/vscode-agent-settings.json` |
| Claude settings | `machine-cfg/claude/settings.json` |

machine-cfg has separate work and personal repos, so each needs these settings of its own:

```json
"env": { "BASH_ENV": "@HOME@/.bash_env" },
"sandbox": { "excludedCommands": ["direnv *"] },
"permissions": { "deny": ["Bash(direnv export*)", "Bash(direnv exec*)", "Bash(direnv dump*)"] }
```

The deny rules cover direct calls only. The `direnv exec` inside `~/.bash_env` still runs.
