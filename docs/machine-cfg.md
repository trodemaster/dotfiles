# machine-cfg reference

`machine-cfg` is a private git repository that holds the settings dotfiles must not contain, because dotfiles is public. There are two: one for work machines and one for personal machines. They have the same layout and share no history, so neither can be compared with the other directly. **This file is the shared definition of that layout.** Use it to build a new machine-cfg or to check an existing one.

- [Rules](#rules)
- [Layout](#layout)
- [Files dotfiles reads](#files-dotfiles-reads)
- [Files machine-cfg installs itself](#files-machine-cfg-installs-itself)
- [File formats](#file-formats)
- [Create one from scratch](#create-one-from-scratch)
- [Check an existing one](#check-an-existing-one)
- [Keep this file correct](#keep-this-file-correct)

## Rules

- The checkout is always at `~/Developer/machine-cfg`. The path is fixed in dotfiles.
- Every file is optional. dotfiles works with any of them missing, or with no machine-cfg at all.
- The repository is private, but it is still not a place for passwords, tokens or private keys.
- Names are exact, including `obsisian`, which is a misspelling the scripts depend on.
- `<host>` means the machine's name up to the first dot. To see it, run `chezmoi execute-template '{{ .chezmoi.hostname }}'`.
- `<family>` means the part of a name before its first hyphen. A machine called `lab-7` uses the directory `lab/`, if there is one, as well as `lab-7/`.
- Files that dotfiles copies in are copied as plain text. Template code in them is not run.

## Layout

Files marked `*` make machine-cfg a chezmoi source, which means chezmoi can install files from it. chezmoi is the program that puts settings files in your home folder.

```
machine-cfg/
├── .chezmoiroot *              says that only home/ is installed
├── chezmoi.toml *              chezmoi settings for this repository
├── home/ *                     templates for the files machine-cfg installs itself
├── .gitignore
├── CLAUDE.md                   notes for Claude sessions working here
├── bash_env                    shared by all machines
├── bash_profile
├── gitconfig
├── ssh_config
├── authorized_keys
├── portlist
├── scripts/                    commands added to PATH
│   └── chezmoi-cfg *
├── skills/<name>/SKILL.md      agent skills
├── claude/settings.json
├── aws/config
├── rex/hosts.lua
├── copilot/
│   ├── settings.json
│   ├── copilot-instructions.md
│   ├── mcp-config.json
│   ├── permissions-config.json
│   ├── vscode-mcp.json
│   ├── vscode-agent-settings.json
│   └── hooks/*.json
├── obsisian/plugins/<name>/
├── <family>/                   shared by machines named <family>-<anything>
│   ├── bash_profile
│   └── scripts/
└── <host>/                     one machine
    ├── bash_env
    ├── bash_profile
    ├── ssh_config
    ├── authorized_keys
    ├── portlist
    ├── skhdrc
    ├── scripts/
    ├── claude/settings.json
    └── copilot/settings.json
```

Anything else in the repository, such as notes or service files, is ignored by dotfiles.

## Files dotfiles reads

"Shared" is the file at the top of machine-cfg. "Host" is the one in `<host>/`. A change takes effect at the next `chezmoi apply` unless the table says otherwise.

### Shell

| File | Where it goes | Shared, family and host |
| --- | --- | --- |
| `bash_profile` | The end of `~/.bash_profile`, for interactive shells | All are added, in the order shared, host, family. Later ones win |
| `bash_env` | `~/.bash_env`, for shells that agents such as Claude start | Shared, then host. **There is no family version** |
| `scripts/` | Added to PATH, the list of places the shell looks for commands | All are added, in the order family, shared, host. The first match wins, and `~/script` from dotfiles comes before all of them |

PATH is worked out during an apply. After you create a new `scripts/` directory, run `chezmoi apply`. New files in an existing one work immediately.

### Git and SSH

| File | Where it goes | Shared and host |
| --- | --- | --- |
| `gitconfig` | Included at the end of `~/.gitconfig`, so its values win | Shared only. Read live |
| `ssh_config` | Included by `~/.ssh/config` | Host first, then shared. The first value found wins. Read live |
| `authorized_keys` | A marked block in `~/.ssh/authorized_keys`, the list of keys allowed to log in | Shared, then host. Lines outside the block are kept |

"Read live" means a change works immediately, with no apply.

ssh password login is turned off only when `~/.ssh/authorized_keys` contains a key.

### Packages

| File | What it does | Shared and host |
| --- | --- | --- |
| `portlist` | On macOS, installs the listed MacPorts packages. MacPorts is a package manager | Both. Removing a line does not uninstall anything |

### Agents

| File | Where it goes | Shared and host |
| --- | --- | --- |
| `skills/<name>/` | Linked into `~/.claude/skills/`, and into `~/.copilot/skills/` if there is a `copilot/` directory | Shared only. A skill here wins over a dotfiles skill of the same name |
| `copilot/settings.json` | Merged into `~/.copilot/settings.json` | Host replaces shared |
| `copilot/copilot-instructions.md` | Linked to `~/.copilot/copilot-instructions.md` | Shared only |
| `copilot/mcp-config.json` | Linked to `~/.copilot/mcp-config.json` | Shared only |
| `copilot/permissions-config.json` | Linked to `~/.copilot/permissions-config.json` | Shared only |
| `copilot/hooks/*.json` | Linked into `~/.copilot/hooks/` | Shared only |
| `copilot/vscode-mcp.json` | On macOS, linked to `mcp.json` in the VS Code user settings folder | Shared only |
| `copilot/vscode-agent-settings.json` | Merged into the VS Code user `settings.json`. Its values win | Shared only |

In `~/.copilot/settings.json`, these keys keep the machine's own value: `model`, `effortLevel`, `theme`, `timelineExpansion`, `enabledPlugins`, `extraKnownMarketplaces`.

These skill names are never linked for Copilot: `close-security-ticket`, `disabled`, `meeting-prep`, `wiz`. The list is in `home/.chezmoiscripts/run_everytime_skills.sh.tmpl` in dotfiles.

### Other

| File | What it does |
| --- | --- |
| `aws/config` | Linked to `~/.aws/config` |
| `obsisian/plugins/<name>/` | Linked into `.obsidian/plugins/` of each known Obsidian vault that exists. Obsidian is a notes app, and a vault is a folder of notes |
| `<host>/scripts/ghostty-activate` | On an Ubuntu desktop, its presence turns on the Mac-style keyboard setup: Command acts as Ctrl, and F-keys open apps. It must open or focus the Ghostty terminal |

## Files machine-cfg installs itself

After each plain `chezmoi apply`, `update`, `diff` or `status`, dotfiles runs chezmoi again for machine-cfg, if `chezmoi.toml` exists there. dotfiles needs to know nothing about these files. If you name a file in the command, this second run is skipped. Use `chezmoi cfg` instead, for example `chezmoi cfg diff ~/.claude/settings.json`.

| File | Where it goes | Shared and host |
| --- | --- | --- |
| `claude/settings.json` | Merged into `~/.claude/settings.json` | Host replaces shared |
| `rex/hosts.lua` | Linked to `~/.config/rex/hosts.lua`. Rex is a terminal app | Shared only |
| `<host>/skhdrc` | On macOS, linked to `~/.skhdrc`, the keyboard shortcuts for skhd | Host only |

Work and personal may install different files this way. **Never install a file here that dotfiles also installs.** Each would overwrite the other.

### How Claude settings are merged

| Tier | Keys | Which value is used |
| --- | --- | --- |
| Managed | Every key in the repository file that is not listed below | The repository's, at every apply |
| Local | `model`, `modelSettings`, `effortLevel`, `theme`, `tui`, `agentPushNotifEnabled`, and any key the repository file does not have | The machine's. The repository's is used only on a machine with no settings yet |
| Combined | `enabledPlugins`, `extraKnownMarketplaces` | Both. The machine's value wins for an entry that is in both |

Claude never writes to the repository, so changing models causes no git changes. A managed key deleted from the repository file stays on each machine until you delete it there.

## File formats

The values below are examples.

**`bash_profile` and `bash_env`** are plain bash. `bash_env` runs before every agent command, so keep it to `export` lines and print nothing.

```bash
export GH_CONFIG_DIR="$HOME/.config/gh-work"
```

**`gitconfig`** is a normal git settings file.

```ini
[user]
	email = me@work.example
```

**`ssh_config`** is a normal ssh settings file. ssh refuses to run if your group or others can write to it.

```
# macOS: keys held by the Secretive app
Match exec "test $(uname) = Darwin"
  IdentityAgent ~/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh

host server1
  Hostname server1.example.com
  User me

# Keep one connection open per machine and reuse it. Add each new host here.
host server1
  ControlMaster auto
  ControlPath ~/.ssh/controlmasters/%r@%h:%p
  ControlPersist 30m
```

Leave out the `Match` block if you don't use Secretive. Put a key that exists on one machine only in `<host>/ssh_config`, under `Match all`.

**`authorized_keys`** has one public key per line. Options in front of a key limit it.

```
ssh-ed25519 AAAA... me@laptop
restrict,pty,from="192.0.2.0/24" ssh-ed25519 AAAA... tablet
```

**`portlist`** has one package per line, with optional variants. `#` starts a comment.

```
jq
ffmpeg8 +gpl2+nonfree
```

**`skills/<name>/SKILL.md`** must have that exact file name, in capitals. It starts with this header:

```markdown
---
name: my-skill
description: What it does, and when an agent should use it.
---
```

**`claude/settings.json`** is a normal Claude Code settings file. Use one file per machine, or one shared file. These entries connect it to dotfiles:

```json
{
  "env": { "BASH_ENV": "/Users/me/.bash_env" },
  "statusLine": { "type": "command", "command": "claude-statusline" },
  "sandbox": { "excludedCommands": ["direnv *"] }
}
```

- `BASH_ENV` loads `~/.bash_env` for Claude's commands. It needs the full path, so machines with different home folders need their own files.
- `claude-statusline` must be built once on each machine. See "Status Line Tools" in the dotfiles `CLAUDE.md`.
- `skills/direnv/SKILL.md` in dotfiles explains the `direnv` entry. direnv loads settings for each project folder.

**`rex/hosts.lua`** has one entry per remote machine.

```lua
rex.host{ label = "server1", endpoints = { "ssh://server1" } }
```

## Create one from scratch

You need dotfiles installed first. See the [README](../README.md).

1. Create the repository folders:

   ```bash
   mkdir -p ~/Developer/machine-cfg && cd ~/Developer/machine-cfg && git init -b main && mkdir -p scripts skills claude home/dot_claude home/dot_config/rex
   ```

2. Create each file under [Files to copy](#files-to-copy), with exactly the contents shown.

3. Make the command runnable:

   ```bash
   chmod +x scripts/chezmoi-cfg
   ```

4. Add the files you need from [File formats](#file-formats). Start with `claude/settings.json`, `ssh_config` and `gitconfig`.

5. Stop other users from changing the ssh settings:

   ```bash
   chmod go-w ssh_config
   ```

   If you see "No such file or directory", you have no `ssh_config` yet. Skip this step.

6. Preview the files machine-cfg will install:

   ```bash
   chezmoi --config ~/Developer/machine-cfg/chezmoi.toml diff
   ```

   If you see "not a directory" or "no such file", check that `.chezmoiroot` contains only the word `home`.

7. Apply everything:

   ```bash
   chezmoi apply
   ```

   If you see "machine-cfg not updated", the repository has no remote yet. Carry on. The next step adds one.

8. Commit and upload it as a **private** repository:

   ```bash
   git add -A && git commit -m "Start machine-cfg" && gh repo create machine-cfg --private --source . --push
   ```

   If `gh` reports an authentication error, run `gh auth login`, then `gh repo create machine-cfg --private --source . --push`.

9. Open a new terminal.

10. Check that nothing is left to change. This prints nothing when all is well:

    ```bash
    chezmoi status
    ```

    If it lists files, run `chezmoi diff` to see why.

### Files to copy

`.chezmoiroot`

```
home
```

`chezmoi.toml`

```toml
# chezmoi config for this repo as its own source. dotfiles runs it after its own apply, update, diff
# and status. By hand: `chezmoi cfg <command>`, e.g. `chezmoi cfg diff`.
sourceDir = "~/Developer/machine-cfg"
persistentState = "~/.config/chezmoi/machine-cfg.boltdb"
cacheDir = "~/.cache/chezmoi-machine-cfg"
scriptTempDir = "~/.cache/chezmoi-machine-cfg/tmp"

[status]
    exclude = ["always"]
[diff]
    exclude = ["always"]
```

`.gitignore`

```
.DS_Store
.envrc

# Claude's session data must stay out of git. Only its settings are kept.
claude/*
!claude/settings.json

# Obsidian plugin settings differ per machine
obsisian/plugins/*/data.json
```

`scripts/chezmoi-cfg`

```sh
#!/bin/sh
# `chezmoi cfg <command>`: run chezmoi with this repo as the source, e.g. `chezmoi cfg diff ~/.claude/settings.json`
exec chezmoi --config "$HOME/Developer/machine-cfg/chezmoi.toml" "$@"
```

`home/.chezmoiignore`

```
{{- /* Skip a target when this checkout has no file for it. */ -}}
{{- $cfg := .chezmoi.workingTree }}
{{- $host := joinPath $cfg .chezmoi.hostname }}
{{- if or (ne .chezmoi.os "darwin") (not (stat (joinPath $host "skhdrc"))) }}
.skhdrc
{{- end }}
{{- if not (stat (joinPath $cfg "rex/hosts.lua")) }}
.config/rex/hosts.lua
{{- end }}
{{- if not (or (stat (joinPath $host "claude/settings.json")) (stat (joinPath $cfg "claude/settings.json"))) }}
.claude/settings.json
{{- end }}
```

`home/symlink_dot_skhdrc.tmpl`

```
{{ .chezmoi.workingTree }}/{{ .chezmoi.hostname }}/skhdrc
```

`home/dot_config/rex/symlink_hosts.lua.tmpl`

```
{{ .chezmoi.workingTree }}/rex/hosts.lua
```

`home/dot_claude/modify_settings.json.tmpl`

```bash
#!/usr/bin/env bash
# Two tiers for ~/.claude/settings.json. stdin = the live file, stdout = the new one.
#   managed  every key in the repo file, except the local ones: the repo wins
#   local    the keys below, and any key the repo file doesn't have: the live file wins
# Local keys in the repo file only seed a host that has no settings yet. For plugins, entries the
# live file lacks are added. A managed key deleted from the repo file stays in the live file.
{{- $src := joinPath .chezmoi.workingTree .chezmoi.hostname "claude/settings.json" }}
{{- if not (stat $src) }}{{ $src = joinPath .chezmoi.workingTree "claude/settings.json" }}{{ end }}
SRC={{ $src | quote }}
LOCAL='["model","modelSettings","effortLevel","theme","tui","agentPushNotifEnabled"]'
ADDITIVE='["enabledPlugins","extraKnownMarketplaces"]'

cur=$(cat; printf x); cur=${cur%x}   # keep trailing newlines

if ! command -v jq >/dev/null 2>&1; then
  echo "warning: jq not found; ~/.claude/settings.json not merged" >&2
  if [ -n "$cur" ]; then printf '%s' "$cur"; else cat "$SRC"; fi
  exit 0
fi

# new host, or an unreadable live file: start from the repo file
if ! printf '%s' "$cur" | jq -e 'type == "object"' >/dev/null 2>&1; then
  cat "$SRC"
  exit 0
fi

new=$(jq -n --argjson live "$cur" --slurpfile repo "$SRC" --argjson local "$LOCAL" --argjson additive "$ADDITIVE" '
  $repo[0] as $repo
  | $live + ($repo | with_entries(select(.key as $k | ($local + $additive | index($k)) == null)))
  | reduce $additive[] as $k (.;
      if ($repo | has($k)) then .[$k] = ($repo[$k] + ($live[$k] // {})) else . end)
') || exit 1

# Same settings in another order or layout: keep the live bytes, so nothing shows as changed.
if jq -en --argjson a "$cur" --argjson b "$new" '$a == $b' >/dev/null; then
  printf '%s' "$cur"
else
  printf '%s\n' "$new"
fi
```

A machine that used dotfiles before December 2026 also needs the next file. It removes an old link to a Claude settings file.

`home/.chezmoiscripts/run_once_after_unlink-settings-local.sh.tmpl`

```bash
#!/usr/bin/env bash
# ~/.claude/settings.local.json used to link into this repo, so permissions Claude saved there showed
# up as git changes. Remove the link; a real file is kept.
f={{ joinPath .chezmoi.destDir ".claude/settings.local.json" | quote }}
if [ -L "$f" ] && [[ $(readlink "$f") == */machine-cfg/* ]]; then rm "$f"; fi
```

## Check an existing one

1. Go to the checkout:

   ```bash
   cd ~/Developer/machine-cfg
   ```

2. List which of the known files it has:

   ```bash
   for f in .chezmoiroot chezmoi.toml .gitignore scripts/chezmoi-cfg home/.chezmoiignore home/symlink_dot_skhdrc.tmpl home/dot_config/rex/symlink_hosts.lua.tmpl home/dot_claude/modify_settings.json.tmpl bash_env bash_profile gitconfig ssh_config authorized_keys portlist skills claude/settings.json aws/config rex/hosts.lua copilot obsisian/plugins; do [ -e "$f" ] && echo "yes  $f" || echo "no   $f"; done
   ```

   If any of the first eight says `no`, copy it from [Files to copy](#files-to-copy). The rest are optional.

3. List the per-machine and per-family files:

   ```bash
   ls -d */{bash_env,bash_profile,ssh_config,authorized_keys,portlist,skhdrc,scripts,claude/settings.json,copilot/settings.json} 2>/dev/null
   ```

4. Compare each file under [Files to copy](#files-to-copy) with yours. They should be the same on work and personal, except for files you added on purpose.

## Keep this file correct

Update this file in the same commit when dotfiles starts or stops reading something from machine-cfg, or when a file under [Files to copy](#files-to-copy) changes. The other system learns about the change only from here. Don't put host names, addresses, keys or work details in it, because this repository is public.
