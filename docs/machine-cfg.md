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
- dotfiles works with any of these files missing, or with no machine-cfg at all.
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
├── claude/
│   ├── settings.json           Claude settings for every machine
│   ├── settings.darwin.json    added on macOS
│   └── settings.linux.json     added on Linux
├── rex/hosts.lua
├── obsisian/
│   ├── vaults                  names of the vaults to link plugins into
│   └── plugins/<name>/
├── aws/config
├── copilot/
│   ├── settings.json
│   ├── copilot-instructions.md
│   ├── mcp-config.json
│   ├── permissions-config.json
│   ├── vscode-mcp.json
│   ├── vscode-agent-settings.json
│   ├── excluded-skills         skills Copilot must not get
│   └── hooks/*.json
├── sshd/10-login-grace.conf
├── <family>/                   shared by machines named <family>-<anything>
│   ├── bash_profile
│   ├── claude/settings.json
│   └── scripts/
└── <host>/                     one machine
    ├── CLAUDE.md               index of this machine's notes
    ├── bash_env
    ├── bash_profile
    ├── ssh_config
    ├── authorized_keys
    ├── portlist
    ├── skhdrc
    ├── rex.lua
    ├── scripts/
    ├── claude/settings.json
    └── copilot/settings.json
```

Anything else in the repository, such as notes or service files, is ignored by dotfiles.

Keep each `<host>/CLAUDE.md` short. Claude loads it every time it works in that folder, so use it as an index: what the machine is, the rules that always apply, what is still open, and a table that says which file covers which topic. Put the details in those files, such as `storage.md` or `<service>/README.md`.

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
| `gitconfig` | Included at the end of `~/.gitconfig`, so its values win. **Put your name and email here.** dotfiles does not set them, and git refuses to commit without them | Shared only. Read live |
| `ssh_config` | Included by `~/.ssh/config` | Host first, then shared. The first value found wins. Read live |
| `authorized_keys` | A marked block in `~/.ssh/authorized_keys`, the list of keys allowed to log in | Shared, then host. Lines outside the block are kept |

"Read live" means a change works immediately, with no apply.

ssh password login is turned off only when `~/.ssh/authorized_keys` contains a key.

### Packages

| File | What it does | Shared and host |
| --- | --- | --- |
| `portlist` | On macOS, installs the listed MacPorts packages. MacPorts is a package manager | Both. Removing a line does not uninstall anything |

### Other

| File | What it does | Shared and host |
| --- | --- | --- |
| `skills/<name>/` | Linked into `~/.claude/skills/` | Shared only. A skill here wins over a dotfiles skill of the same name |
| `<host>/scripts/ghostty-activate` | On an Ubuntu desktop, its presence turns on the Mac-style keyboard setup: Command acts as Ctrl, and F-keys open apps. It must open or focus the Ghostty terminal | Host only |

## Files machine-cfg installs itself

After each plain `chezmoi apply`, `update`, `diff` or `status`, dotfiles runs chezmoi again for machine-cfg, if `chezmoi.toml` exists there. dotfiles needs to know nothing about these files. If you name a file in the command, this second run is skipped. Use `chezmoi cfg` instead, for example `chezmoi cfg diff ~/.claude/settings.json`.

| File | Where it goes | Shared and host |
| --- | --- | --- |
| `claude/settings*.json` | Merged into `~/.claude/settings.json` | All are added together. See below |
| `sshd/10-login-grace.conf` | Copied to `/etc/ssh/sshd_config.d/` with sudo. On Linux, sshd is reloaded | Shared only |
| `rex/hosts.lua` | Linked to `~/.config/rex/hosts.lua`. Rex is a terminal app | Shared only |
| `<host>/rex.lua` | Linked to `~/.config/rex/local.lua`, which `rex/hosts.lua` loads. Rex settings for one machine | Host only |
| `<host>/skhdrc` | On macOS, linked to `~/.skhdrc`, the keyboard shortcuts for skhd | Host only |
| `obsisian/plugins/<name>/` | Linked into each vault named in `obsisian/vaults`. Obsidian is a notes app, and a vault is a folder of notes | Shared only |

A machine-cfg that needs AWS or GitHub Copilot settings, usually the work one, can also install these. They need the [extra files](#extra-files-for-aws-and-copilot).

| File | Where it goes | Shared and host |
| --- | --- | --- |
| `aws/config` | Linked to `~/.aws/config` | Shared only |
| `copilot/settings.json` | Merged into `~/.copilot/settings.json` | A host file replaces the shared one, which must also exist |
| `copilot/copilot-instructions.md`, `mcp-config.json`, `permissions-config.json` | Linked into `~/.copilot/` | Shared only |
| `copilot/hooks/*.json` | Linked into `~/.copilot/hooks/` | Shared only |
| `copilot/excluded-skills` | Names of skills Copilot must not get, one per line. Every other skill in `~/.claude/skills/` is also linked into `~/.copilot/skills/`. **Without this file, no skills are linked** | Shared only |
| `copilot/vscode-mcp.json` | On macOS, linked to `mcp.json` in the VS Code user settings folder | Shared only |
| `copilot/vscode-agent-settings.json` | Merged into the VS Code user `settings.json`. Its values win | Shared only |

In `~/.copilot/settings.json`, these keys keep the machine's own value: `model`, `effortLevel`, `theme`, `timelineExpansion`, `enabledPlugins`, `extraKnownMarketplaces`.

Work and personal may install different files this way. **Never install a file here that dotfiles also installs.** Each would overwrite the other.

### How Claude settings are merged

First, the files in the repository are combined, in this order:

1. `claude/settings.json`, for every machine. This one must exist.
2. `claude/settings.darwin.json` on macOS, or `claude/settings.linux.json` on Linux.
3. `<family>/claude/settings.json`.
4. `<host>/claude/settings.json`.

Put each setting in the first file where it is true for every machine that reads it. Each later file only needs what is different:

| In a later file | Effect |
| --- | --- |
| A list, such as `permissions.allow` | Its entries are added to the earlier ones |
| An object, meaning a group of settings in `{ }` | Its keys are merged with the earlier ones |
| Any other value | Replaces the earlier one |
| `"key!": value` | Replaces a whole list or object instead of adding to it |
| `"key": null` | Drops the key |

In any file, `@HOME@` stands for the home folder. Use it instead of a real path, so one file works on every machine.

The result is then merged with the machine's own `~/.claude/settings.json`:

| Tier | Keys | Which value is used |
| --- | --- | --- |
| Managed | Every key in the repository's files that is not listed below | The repository's, at every apply |
| Local | `model`, `modelSettings`, `effortLevel`, `theme`, `tui`, `agentPushNotifEnabled`, and any key the repository's files do not have | The machine's. The repository's is used only on a machine with no settings yet |
| Combined | `enabledPlugins`, `extraKnownMarketplaces` | Both. The machine's value wins for an entry that is in both |

Claude never writes to the repository, so changing models causes no git changes. A managed key deleted from the repository stays on each machine until you delete it there.

## File formats

The values below are examples.

**`bash_profile` and `bash_env`** are plain bash. `bash_env` runs before every agent command, so keep it to `export` lines and print nothing.

```bash
export GH_CONFIG_DIR="$HOME/.config/gh-work"
```

**`gitconfig`** is a normal git settings file.

```ini
[user]
	name = Me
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

**`claude/settings.json`** is a normal Claude Code settings file, plus the additions under [How Claude settings are merged](#how-claude-settings-are-merged). These entries connect it to dotfiles:

```json
{
  "env": { "BASH_ENV": "@HOME@/.bash_env" },
  "statusLine": { "type": "command", "command": "claude-statusline" },
  "sandbox": { "excludedCommands": ["direnv *"] }
}
```

- `BASH_ENV` loads `~/.bash_env` for Claude's commands.
- `claude-statusline` must be built once on each machine. See "Status Line Tools" in the dotfiles `CLAUDE.md`.
- `skills/direnv/SKILL.md` in dotfiles explains the `direnv` entry. direnv loads settings for each project folder.

Check that each file is valid with `jq . <file>`. An invalid one stops the apply with an error.

**`obsisian/vaults` and `copilot/excluded-skills`** have one name per line. A vault name is its path inside your home folder.

**`rex/hosts.lua`** has one entry per remote machine.

```lua
rex.host{ label = "server1", endpoints = { "ssh://server1" } }
```

End it with this line, which loads `<host>/rex.lua` on a machine that has one:

```lua
pcall(require, "local")
```

## Create one from scratch

You need dotfiles installed first. See the [README](../README.md).

1. Create the repository folders:

   ```bash
   mkdir -p ~/Developer/machine-cfg && cd ~/Developer/machine-cfg && git init -b main && mkdir -p scripts skills claude home/.chezmoiscripts home/dot_claude home/dot_config/rex
   ```

2. Create each file under [Files to copy](#files-to-copy), with exactly the contents shown.

3. Make the command runnable:

   ```bash
   chmod +x scripts/chezmoi-cfg
   ```

4. Add the files you need from [File formats](#file-formats). Start with `gitconfig`, `claude/settings.json` and `ssh_config`.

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
!claude/settings.darwin.json
!claude/settings.linux.json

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
{{- /* Skip a target when this checkout has no file for it. The same on work and personal: a line for a
target this repo does not install does nothing. */ -}}
{{- $cfg := .chezmoi.workingTree }}
{{- $links := dict
  ".skhdrc" (joinPath .chezmoi.hostname "skhdrc")
  ".config/rex/hosts.lua" "rex/hosts.lua"
  ".config/rex/local.lua" (joinPath .chezmoi.hostname "rex.lua")
  ".claude/settings.json" "claude/settings.json"
  ".aws/config" "aws/config"
  ".copilot/settings.json" "copilot/settings.json"
  ".copilot/copilot-instructions.md" "copilot/copilot-instructions.md"
  ".copilot/mcp-config.json" "copilot/mcp-config.json"
  ".copilot/permissions-config.json" "copilot/permissions-config.json"
  "Library/Application Support/Code/User/mcp.json" "copilot/vscode-mcp.json"
}}
{{- range $target, $source := $links }}
{{-   if not (stat (joinPath $cfg $source)) }}
{{ $target }}
{{-   end }}
{{- end }}
{{- if ne .chezmoi.os "darwin" }}
.skhdrc
Library/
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

`home/dot_config/rex/symlink_local.lua.tmpl`

```
{{ .chezmoi.workingTree }}/{{ .chezmoi.hostname }}/rex.lua
```

`home/dot_claude/modify_settings.json.tmpl`

```bash
#!/usr/bin/env bash
# Builds ~/.claude/settings.json. stdin = the live file, stdout = the new one.
#
# The repo's settings come in layers, each one adding to the layers before it:
#   claude/settings.json              every host
#   claude/settings.<os>.json         darwin or linux
#   <family>/claude/settings.json     hosts named <family>-<anything>
#   <hostname>/claude/settings.json   one host
# Objects are merged, lists are joined, and any other value replaces the earlier one. A layer can also
# say "key!": value to replace a whole list or object, or "key": null to drop a key.
# @HOME@ in any value becomes the home directory.
#
# The result is then merged with the live file:
#   managed  every key in the repo's settings, except the local ones: the repo wins
#   local    the keys below, and any key the repo doesn't have: the live file wins
# Local keys in the repo only seed a host that has no settings yet. For plugins, entries the live file
# lacks are added. A managed key deleted from the repo stays in the live file.
{{- $cfg := .chezmoi.workingTree }}
{{- $family := splitList "-" .chezmoi.hostname | first }}
{{- $files := list "claude/settings.json" (printf "claude/settings.%s.json" .chezmoi.os) }}
{{- if ne $family .chezmoi.hostname }}{{ $files = append $files (joinPath $family "claude/settings.json") }}{{ end }}
{{- $files = append $files (joinPath .chezmoi.hostname "claude/settings.json") }}
LAYERS=(
{{- range $files }}
{{-   $file := joinPath $cfg . }}
{{-   if stat $file }}
  {{ $file | quote }}
{{-   end }}
{{- end }}
)
LOCAL='["model","modelSettings","effortLevel","theme","tui","agentPushNotifEnabled"]'
ADDITIVE='["enabledPlugins","extraKnownMarketplaces"]'

cur=$(cat; printf x); cur=${cur%x}   # keep trailing newlines

if ! command -v jq >/dev/null 2>&1; then
  echo "warning: jq not found; ~/.claude/settings.json not updated. Install jq and apply again" >&2
  printf '%s' "$cur"
  exit 0
fi

repo=$(jq -n --arg home "$HOME" '
  def layer($b): reduce ($b | to_entries[]) as {$key, $value} (.;
    if $key | endswith("!") then .[$key[:-1]] = $value
    elif $value == null then del(.[$key])
    elif ($value | type) == "object" then
      .[$key] = ((if (.[$key] | type) == "object" then .[$key] else {} end) | layer($value))
    elif ($value | type) == "array" and (.[$key] | type) == "array" then .[$key] += ($value - .[$key])
    else .[$key] = $value end);
  reduce inputs as $l ({}; layer($l))
  | walk(if type == "string" then gsub("@HOME@"; $home) else . end)
' "${LAYERS[@]}") || exit 1

# new host, or an unreadable live file: start from the repo's settings
if ! printf '%s' "$cur" | jq -e 'type == "object"' >/dev/null 2>&1; then
  printf '%s\n' "$repo"
  exit 0
fi

new=$(jq -n --argjson live "$cur" --argjson repo "$repo" --argjson local "$LOCAL" --argjson additive "$ADDITIVE" '
  $live + ($repo | with_entries(select(.key as $k | ($local + $additive | index($k)) == null)))
  | reduce $additive[] as $k (.;
      if ($repo | has($k)) then .[$k] = ($repo[$k] + ($live[$k] // {})) else . end)
') || exit 1

# Same settings in another order or layout: keep the live bytes, so nothing shows as changed.
same='def norm: walk(if type == "array" then sort else . end); ($a | norm) == ($b | norm)'
if jq -en --argjson a "$cur" --argjson b "$new" "$same" >/dev/null; then
  printf '%s' "$cur"
else
  printf '%s\n' "$new"
fi
```

`home/.chezmoiscripts/run_sshd-login-grace.sh.tmpl`

```bash
#!/usr/bin/env bash
# Install sshd/10-login-grace.conf and reload sshd. Does nothing when it is already in place.
# macOS starts sshd for each connection, so there is nothing to reload there.
SRC={{ joinPath .chezmoi.workingTree "sshd/10-login-grace.conf" | quote }}
DST=/etc/ssh/sshd_config.d/10-login-grace.conf
[ -f "$SRC" ] && [ -d "${DST%/*}" ] || exit 0 # no ssh server here
cmp -s "$SRC" "$DST" && exit 0

sshd=$(command -v sshd || echo /usr/sbin/sshd)
old=$(cat "$DST" 2>/dev/null)
sudo install -m 644 "$SRC" "$DST" || exit 1
if ! sudo "$sshd" -t; then
	# put back what was there, so sshd can still start
	if [ -n "$old" ]; then printf '%s\n' "$old" | sudo tee "$DST" >/dev/null; else sudo rm "$DST"; fi
	echo "sshd rejected the config; $DST left as it was" >&2
	exit 1
fi
echo "Installed $DST"
# the service is called ssh or sshd, depending on the distribution
for unit in ssh sshd; do
	systemctl cat "$unit.service" &>/dev/null || continue
	sudo systemctl try-reload-or-restart "$unit.service"
	break
done
exit 0
```

`home/.chezmoiscripts/run_obsidian-plugins.sh.tmpl`

```bash
#!/usr/bin/env bash
# Link each folder in obsisian/plugins into the Obsidian vaults named in obsisian/vaults (paths under the
# home directory, one per line). A vault that doesn't exist on this host is skipped.
shopt -s nullglob
SRC={{ joinPath .chezmoi.workingTree "obsisian" | quote }}
[ -f "$SRC/vaults" ] || exit 0

while read -r vault; do
  dst="$HOME/$vault/.obsidian/plugins"
  [ -n "$vault" ] && [ -d "$dst" ] || continue
  for plugin in "$SRC"/plugins/*/; do
    link="$dst/$(basename "$plugin")"
    if [ ! -e "$link" ] && [ ! -L "$link" ]; then ln -s "$plugin" "$link"; fi
  done
done <"$SRC/vaults"
exit 0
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

### Extra files for AWS and Copilot

Copy these only if you use them. dotfiles installed them until December 2026. Until you add them, existing machines keep the files they have, but they stop following the repository.

Before you add the Copilot files, create `copilot/excluded-skills`. To get the names that used to be excluded, run this in the dotfiles checkout and copy the names it prints:

```bash
git show b28b524:run_everytime_skills.sh.tmpl | grep '^COPILOT_EXCLUDED_SKILLS'
```

`home/dot_aws/symlink_config.tmpl`

```
{{ .chezmoi.workingTree }}/aws/config
```

`home/dot_copilot/symlink_copilot-instructions.md.tmpl`

```
{{ .chezmoi.workingTree }}/copilot/copilot-instructions.md
```

`home/dot_copilot/symlink_mcp-config.json.tmpl`

```
{{ .chezmoi.workingTree }}/copilot/mcp-config.json
```

`home/dot_copilot/symlink_permissions-config.json.tmpl`

```
{{ .chezmoi.workingTree }}/copilot/permissions-config.json
```

`home/dot_copilot/modify_settings.json.tmpl`

```bash
#!/usr/bin/env bash
{{- $src := joinPath .chezmoi.workingTree .chezmoi.hostname "copilot/settings.json" }}
{{- if not (stat $src) }}{{ $src = joinPath .chezmoi.workingTree "copilot/settings.json" }}{{ end }}
# Builds ~/.copilot/settings.json. stdin = the live file, stdout = the new one. The repo file wins,
# except for the keys below, which keep the live value. The two object ones are merged per entry.
SRC={{ $src | quote }}
RUNTIME_KEYS='["model","effortLevel","theme","timelineExpansion","enabledPlugins","extraKnownMarketplaces"]'

cur="$(cat)"

if ! command -v jq >/dev/null 2>&1; then
    echo "warning: jq not found; settings.json not merged" >&2
    if [ -n "$cur" ]; then printf '%s\n' "$cur"; else cat "$SRC"; fi
    exit 0
fi

# Missing, empty, or invalid live file (first apply): seed from the repo.
if ! printf '%s' "$cur" | jq -e 'type == "object"' >/dev/null 2>&1; then
    cat "$SRC"
    exit 0
fi

jq --argjson live "$cur" --argjson keys "$RUNTIME_KEYS" '
    . as $repo
    | reduce $keys[] as $k ($repo;
        if ($live | has($k)) then
            if (($repo[$k] | type) == "object" and ($live[$k] | type) == "object")
            then .[$k] = ($repo[$k] + $live[$k])
            else .[$k] = $live[$k]
            end
        else . end)
' "$SRC"
```

`home/private_Library/Application Support/Code/User/symlink_mcp.json.tmpl`

```
{{ .chezmoi.workingTree }}/copilot/vscode-mcp.json
```

`home/.chezmoiscripts/run_after_copilot-links.sh.tmpl`

```bash
#!/usr/bin/env bash
# Link ~/.copilot/skills to the same skills as ~/.claude/skills, and copilot/hooks/*.json into
# ~/.copilot/hooks. dotfiles has already filled ~/.claude/skills when this runs.
shopt -s nullglob
REPO={{ .chezmoi.workingTree | quote }}
[ -d "$REPO/copilot" ] || exit 0

# Skills that use credentials must not reach Copilot, which cannot block them. Without the list, link none.
EXCLUDED="$REPO/copilot/excluded-skills"
if [ -f "$EXCLUDED" ]; then
  mkdir -p ~/.copilot/skills
  for link in ~/.copilot/skills/*; do
    name=${link##*/}
    if [ -L "$link" ] && { [ ! -L ~/.claude/skills/"$name" ] || grep -qxF -- "$name" "$EXCLUDED"; }; then rm "$link"; fi
  done
  for skill in ~/.claude/skills/*; do
    name=${skill##*/}
    [ -L "$skill" ] || continue
    grep -qxF -- "$name" "$EXCLUDED" && continue
    if [ -L ~/.copilot/skills/"$name" ] || [ ! -e ~/.copilot/skills/"$name" ]; then
      ln -sfn "$(readlink "$skill")" ~/.copilot/skills/"$name"
    fi
  done
else
  echo "copilot: $EXCLUDED is missing, so no skills were linked" >&2
fi

mkdir -p -m 700 ~/.copilot/hooks
for link in ~/.copilot/hooks/*; do
  if [ -L "$link" ] && [ ! -e "$link" ]; then rm "$link"; fi
done
for hook in "$REPO"/copilot/hooks/*.json; do ln -sfn "$hook" ~/.copilot/hooks/; done
exit 0
```

`home/.chezmoiscripts/run_vscode-copilot-settings.sh.tmpl`

```bash
#!/bin/bash
set -e

FRAGMENT="{{ .chezmoi.workingTree }}/copilot/vscode-agent-settings.json"
[ -f "$FRAGMENT" ] || exit 0

{{ if eq .chezmoi.os "darwin" -}}
TARGET="{{ .chezmoi.homeDir }}/Library/Application Support/Code/User/settings.json"
{{ else -}}
TARGET="{{ .chezmoi.homeDir }}/.config/Code/User/settings.json"
{{ end -}}

# Skip if VS Code has never been run (no user settings dir yet), and don't create it ourselves.
[ -d "$(dirname "$TARGET")" ] || exit 0

command -v jq >/dev/null 2>&1 || { echo "vscode-copilot-settings: jq not found, skipping" >&2; exit 0; }

[ -f "$TARGET" ] || echo '{}' > "$TARGET"

# VS Code writes settings.json as JSONC: it can leave a trailing comma before the
# final closing brace, which strict JSON (jq) rejects. Strip only that one trailing
# comma, at that one anchored position, rather than a blanket comment/comma strip
# that could mangle string values containing "//" (e.g. URL keys).
CLEANED="$(mktemp "${TMPDIR:-/tmp}/vscode-settings.XXXXXX")"
python3 -c "
import re, sys
with open(sys.argv[1]) as f:
    content = f.read()
content = re.sub(r',(\s*)\}\s*\Z', r'\1}', content, count=1)
sys.stdout.write(content)
" "$TARGET" > "$CLEANED"

# VS Code reads MCP servers from its dedicated mcp.json. Remove legacy server
# settings here, while preserving chat.mcp.discovery.enabled from the policy fragment.
TMP="$(mktemp "${TMPDIR:-/tmp}/vscode-settings.XXXXXX")"
if jq -s '(.[0] | del(.mcp, .["mcp.servers"])) * .[1]' "$CLEANED" "$FRAGMENT" > "$TMP" 2>/dev/null; then
  mv "$TMP" "$TARGET"
else
  echo "vscode-copilot-settings: failed to merge into $TARGET (invalid JSON?), left unchanged" >&2
  rm -f "$TMP"
fi
rm -f "$CLEANED"
```

## Check an existing one

1. Go to the checkout:

   ```bash
   cd ~/Developer/machine-cfg
   ```

2. List which of the known files it has:

   ```bash
   for f in .chezmoiroot chezmoi.toml .gitignore scripts/chezmoi-cfg home/.chezmoiignore home/symlink_dot_skhdrc.tmpl home/dot_config/rex/symlink_hosts.lua.tmpl home/dot_config/rex/symlink_local.lua.tmpl home/dot_claude/modify_settings.json.tmpl home/.chezmoiscripts/run_obsidian-plugins.sh.tmpl gitconfig claude/settings.json bash_env bash_profile ssh_config authorized_keys portlist skills claude/settings.darwin.json claude/settings.linux.json aws/config rex/hosts.lua copilot obsisian/plugins; do [ -e "$f" ] && echo "yes  $f" || echo "no   $f"; done
   ```

   If any of the first nine says `no`, copy it from [Files to copy](#files-to-copy). Every machine-cfg should also have the next two, `gitconfig` and `claude/settings.json`. The rest are optional.

3. List the per-machine and per-family files:

   ```bash
   ls -d */{bash_env,bash_profile,ssh_config,authorized_keys,portlist,skhdrc,scripts,claude/settings.json,copilot/settings.json} 2>/dev/null
   ```

4. Compare each file under [Files to copy](#files-to-copy) with yours. They should be the same on work and personal, except for files you added on purpose.

## Keep this file correct

Update this file in the same commit when dotfiles starts or stops reading something from machine-cfg, or when a file under [Files to copy](#files-to-copy) changes. The other system learns about the change only from here. Don't put host names, addresses, keys or work details in it, because this repository is public.
