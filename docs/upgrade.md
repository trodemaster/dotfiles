# Upgrade a machine that has the old layout

These steps are for machines that get their settings from this repository through chezmoi, a tool that copies settings files into your home folder and runs setup scripts. Do this once on each machine that was set up before the settings moved into this repository's `home/` folder. To check, run `ls ~/.local/share/chezmoi/home`. If you see "No such file or directory", the machine has the old layout.

Do not run `chezmoi apply` before step 1 of "Upgrade". It can fetch the new `machine-cfg` without the matching new version of this repository, and then most of your Claude settings are lost until you finish these steps.

## Before you start

`machine-cfg` is the private repository that holds your own settings. Work and personal machines use different ones, so each needs this once. Skip a check if you don't have a `machine-cfg`.

1. Save your own work in `~/Developer/dotfiles` and `~/Developer/machine-cfg`. In each folder, run `git status`. If it lists files you want to keep, commit and push them.

2. Check that `machine-cfg` can install its own files:

   ```bash
   cd ~/Developer/machine-cfg && git pull && ls -d chezmoi.toml .chezmoiroot home gitconfig
   ```

   If any name is reported missing, stop. Add it as [machine-cfg.md](machine-cfg.md) describes, then commit and push. This repository no longer supplies your git name and email, or your Claude, AWS and Copilot settings. Without those files, Claude's settings stop following `machine-cfg`.

3. On a machine that uses Copilot, check that `copilot/excluded-skills` exists in `machine-cfg`. If it is missing, Copilot gets no skills.

4. Move any aliases that you still use, such as ones for Vault, into `bash_profile` in `machine-cfg`. This repository no longer has them.

5. Look for Claude settings that you or another program changed only on this machine:

   ```bash
   cp ~/.claude/settings.json ~/claude-settings-before.json
   ```

   Settings that are also in `machine-cfg` are replaced by its version. Afterwards, compare the two files. If a change you want is gone, such as a hook that Rex added, put it in `claude/settings.json` in this machine's `machine-cfg` folder and run `chezmoi apply`.

## Upgrade

1. Open a terminal and run this command. Do not leave out `--init`, which rebuilds chezmoi's own settings:

   ```bash
   chezmoi update --init
   ```

   If you see an error that mentions `path-dirs`, `--init` was left out. Run `chezmoi apply`, then run `chezmoi update --init`.

   If you see "permission denied" for a script in `/tmp`, that machine does not allow programs to run from `/tmp`. Go to the next step. chezmoi now runs its scripts from another folder.

   If you see "source state requires chezmoi version", your chezmoi is too old. Run `chezmoi upgrade`, then run this step again.

2. Apply the settings again. Settings from `machine-cfg`, such as the ones for Claude, change only at this step:

   ```bash
   chezmoi apply
   ```

   If it stops with an error, fix what the message names, then run `chezmoi apply` again.

3. Check that nothing is left to change:

   ```bash
   chezmoi status
   ```

   If you see any lines, run `chezmoi diff` to see what is different.

4. Open a new terminal.

## Check your settings and skills

1. In `machine-cfg`, open the `claude/settings*.json` files and find `sandbox.excludedCommands`, the list of commands that may run outside Claude's sandbox. An entry must end in ` *` to match a command that has arguments: `"limactl *"`, not `"limactl"`.

2. Run `ls ~/.claude/skills`. If a skill that you wrote on this machine is missing, add it to `skills/` in one of the two repositories. The `manage-skills` skill explains which one.

## Remove leftover files

If you ran `chezmoi update` without `--init`, it may have copied files that belong to this repository into your home folder. Look for `~/README.md`, `~/dotfiles.code-workspace`, `~/docs/machine-cfg.md`, `~/docs/ghostty-keys-002.png` and an empty `~/home` folder. Open each file before you delete it, in case it is your own.

## What was tested

| System | What was tested |
| --- | --- |
| Ubuntu 26.04 | The steps above, and an upgrade that started with plain `chezmoi update`, then the recovery above. Both included a machine that does not run programs from `/tmp`. |
| macOS | The steps above and the recovery, in a temporary home folder with chezmoi 2.75.0. The steps above also with 2.53.0. The setup scripts were left out, so their part of the upgrade is not tested on macOS. |
