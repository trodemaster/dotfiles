# Upgrade a machine that has the old layout

These steps are for machines that get their settings from this repository through chezmoi, a tool that copies settings files into your home folder and runs setup scripts. Do this once on each machine that was set up before the settings moved into this repository's `home/` folder. To check, run `ls ~/.local/share/chezmoi/home`. If you see "No such file or directory", the machine has the old layout.

Do not run `chezmoi apply` before step 1. It can fetch the new `machine-cfg` without the matching new version of this repository, and then most of your Claude settings are lost until you finish these steps.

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

## Remove leftover files

If you ran `chezmoi update` without `--init`, it may have copied files that belong to this repository into your home folder. Look for `~/README.md`, `~/dotfiles.code-workspace`, `~/docs/machine-cfg.md`, `~/docs/ghostty-keys-002.png` and an empty `~/home` folder. Open each file before you delete it, in case it is your own.

## What was tested

| System | What was tested |
| --- | --- |
| Ubuntu 26.04 | The steps above, and an upgrade that started with plain `chezmoi update`, then the recovery above. Both included a machine that does not run programs from `/tmp`. |
| macOS | The steps above and the recovery, in a temporary home folder with chezmoi 2.75.0. The steps above also with 2.53.0. The setup scripts were left out, so their part of the upgrade is not tested on macOS. |
