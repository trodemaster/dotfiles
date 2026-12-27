# dotfiles

Chezmoi-managed dotfiles repo. `chezmoi apply` renders templates and runs scripts to configure the system.

Planned work is in `TODO.md`.

## Layout

`.chezmoiroot` makes `home/` the chezmoi source: only what is in it reaches `~`. `CLAUDE.md`, `README.md`, `docs/`, `skills/` and `tools/` are for working on this repo and stay out of `~`. In templates, `.chezmoi.sourceDir` is `<repo>/home` and `.chezmoi.workingTree` is `<repo>`.

| Path | What it is |
|---|---|
| `home/.chezmoi.toml.tmpl` | chezmoi's own config. After it changes, each host needs one `chezmoi update --init` |
| `home/.chezmoiscripts/` | every `run_*` script. Setup is split by topic (`run_onchange_darwin-NN-*`, `run_onchange_ubuntu-NN-*`), so an edit reruns only that topic. End each with `exit 0` unless a failure should stop the apply |
| `home/.hooks/` | run by chezmoi around `apply`, `update`, `diff`, `status` (see machine-cfg below) |
| `home/.chezmoiexternal.toml` | files downloaded from a URL (`powerline-go`). Pin versions: a "latest" lookup makes every chezmoi command fail offline |

**chezmoi versions:** `.chezmoiversion` is the oldest that works; an older chezmoi refuses to run at all. `run_onchange_ubuntu-30-chezmoi.sh.tmpl` upgrades Ubuntu hosts to its `WANT` version. Raise `WANT` first, and `.chezmoiversion` only once hosts have it.

A script named `run_everytime_before_x` is not a "before" script. chezmoi only reads `before_`/`after_` right after `run_`, `run_once_` or `run_onchange_`.

## Chezmoi Conventions

| Prefix/suffix | Effect |
|---|---|
| `dot_` | Maps to `~/.` — e.g. `dot_bash_profile.tmpl` → `~/.bash_profile` |
| `symlink_` | Creates a symlink — e.g. `dot_local/bin/symlink_rex.tmpl` → `~/.local/bin/rex -> ...` |
| `.tmpl` | Rendered as a Go template before writing |
| `run_everytime_` | Shell script run on every `chezmoi apply` |
| `run_onchange_` | Shell script run when its content changes |
| `run_once_` | Shell script run exactly once (tracked in chezmoi state) |

`machine-cfg` is a separate repo at `~/Developer/machine-cfg` with a different upstream per system type (work vs personal). Many dotfile templates pull in machine-cfg content at render time.
Every use of it is optional: with no checkout, everything here still applies. The git name and email, Claude, Copilot and AWS settings, and Obsidian plugins all live there, not here.

**`docs/machine-cfg.md` is the definition of the machine-cfg layout**, shared by the work and personal repos. When a change here adds, moves or drops something read from machine-cfg, or changes one of the files it tells people to copy, update it in the same commit. Keep private details out of it.

**machine-cfg can also be its own chezmoi source.** If it has a `chezmoi.toml`, `home/.hooks/machine-cfg-source.sh` runs chezmoi a second time with it after every `apply`, `update`, `diff` and `status`. It then installs its own files (Claude settings, for example) and this repo needs to know nothing about them. A file must belong to one source only. When you name a file (`chezmoi diff ~/.bashrc`), only this repo is used; for a machine-cfg file use `chezmoi cfg diff <file>`. `home/.hooks/pull-machine-cfg.sh` pulls machine-cfg first.

**This repo is public and meant to be shared; machine-cfg is private.** Nothing about a particular person's or employer's systems goes here: no real hostnames, addresses, public keys, email addresses, internal domains, or scripts that only make sense on those systems. Put them in machine-cfg. That covers docs, examples, comments and commit messages too: use placeholders such as `<hostname>` and `/Users/<you>`.

**Per-host and per-family config:** don't put hostnames in shared templates. A host's own config goes in `machine-cfg/<hostname>/`; test for the file with `stat`. Hosts named `<family>-<anything>` also get `machine-cfg/<family>/bash_profile` and `machine-cfg/<family>/scripts` when that directory exists (`home/.chezmoitemplates/family-dir`).

**PATH:** every directory comes from one list, `home/.chezmoitemplates/path-dirs`, used by both `dot_bash_env.tmpl` and `dot_bash_profile.tmpl`. machine-cfg directories are included only if they exist at apply time, so run `chezmoi apply` after creating a new `scripts/` directory.

**Retiring a file:** chezmoi does not delete a file it stops managing. When you delete one from this repo, add its target path to `home/.chezmoiremove`.

## Skill System

Claude Code skills live in two places depending on scope:

| Location | Scope | Examples |
|---|---|---|
| `dotfiles/skills/<name>/` | Common — applies on all systems (work and personal) | cross-environment tools |
| `machine-cfg/skills/<name>/` | Work- or personal-focused — machine-cfg has separate upstreams per system type | Adobe-specific, infra tools |

`run_everytime_skills.sh.tmpl` runs on every `chezmoi apply` and syncs both sources into `~/.claude/skills/` as symlinks. machine-cfg skills are applied first; dotfiles skills add to but cannot override them. A machine-cfg that uses Copilot links these on to `~/.copilot/skills/` itself, minus the skills in its `copilot/excluded-skills`.

All cross-agent skill entry files must be named exactly `SKILL.md`, including case. Claude may tolerate other casing, but Copilot does not.

**Chezmoi source vs working repo:** `~/Developer/dotfiles` is the working git repo where edits are made. Chezmoi's actual source directory is `~/.local/share/chezmoi` — a separate copy. `chezmoi apply` reads from `~/.local/share/chezmoi`, not from `~/Developer/dotfiles` directly.

**To add or move a skill:** see the `manage-skills` skill for the correct commit/chezmoi-update/chezmoi-apply workflow — don't manually symlink into `~/.claude/skills/`.

## Git / gh Commands — Always cd First

**Always `cd` into a repo before running `git` or `gh` commands.** direnv loads `.envrc` based on the shell's working directory. `git -C <path>` and `gh -R <repo>` change where git/gh operate but do NOT change the shell's cwd — direnv never fires and the wrong `GH_CONFIG_DIR` (wrong GitHub account) is used.

```bash
# Wrong — direnv won't load dotfiles/.envrc
git -C ~/Developer/dotfiles push

# Correct
cd ~/Developer/dotfiles && git push
```

This applies to all repos that use `.envrc` for credential switching.

## Key Files

- `home/dot_bash_env.tmpl` → `~/.bash_env` — non-interactive shell env; used by Claude via `BASH_ENV` (must be set in `machine-cfg/claude/settings.json`'s `env.BASH_ENV`); resolves direnv via `direnv exec` (not `direnv export bash`, which is unreliable in cold non-interactive shells)
- `home/dot_bash_profile.tmpl` → `~/.bash_profile` — interactive shell setup; runs `direnv hook bash`.
- `home/private_dot_ssh/private_config.tmpl` → `~/.ssh/config` — two `Include` lines that read machine-cfg's ssh config live. ssh password login is turned off only once `~/.ssh/authorized_keys` has a key

## Status Line Tools

`chezmoi apply` does **not** build the status line programs; that is deliberate. Claude settings in machine-cfg run `claude-statusline` from PATH, so on a new machine, or when the status line is blank, build it once (needs Go):

```bash
cd ~/Developer/dotfiles/tools/claude-statusline && make install
```

It installs to `$GOPATH/bin` (`~/Developer/go/bin`, already on PATH). Run it again after changing the source. `tools/copilot-statusline` works the same way for Copilot CLI.

## Claude Settings

This repo does not manage `~/.claude/settings.json`. machine-cfg does, as its own chezmoi source; see its `CLAUDE.md`. A host without that keeps whatever settings it has.
