# dotfiles

Blake's settings for macOS and Ubuntu. They are installed by chezmoi, a tool that copies settings files into your home folder and runs setup scripts.

## Set up a new machine

1. Open a terminal, the app where you type commands.
2. Run this command:

   ```bash
   cd ~ && sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply trodemaster
   ```

   If you see an error that `git` is missing, run this command instead. It uses the copy of git, the tool that downloads the settings, that is built into chezmoi:

   ```bash
   cd ~ && sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply --use-builtin-git true trodemaster
   ```

   If it stops with an error from a setup script, fix what the message names, open a new terminal, and run `chezmoi apply`.

3. Open a new terminal.

## Add private settings

Skip this section if you have no `machine-cfg` repository, the private project that holds settings for one group of machines. Everything here works without it.

1. Sign in to GitHub, the site that stores the project:

   ```bash
   gh auth login
   ```

2. Download the private settings:

   ```bash
   gh repo clone machine-cfg ~/Developer/machine-cfg
   ```

   If you see "Could not resolve to a Repository", run `gh auth status` and check which account is signed in.

3. Apply them:

   ```bash
   chezmoi apply
   ```

Your git name and email come from `machine-cfg/gitconfig`. Without it, git asks for them at your first commit. Set them with `git config --file ~/Developer/machine-cfg/gitconfig user.name "Your Name"`, and the same for `user.email`.

To make a new `machine-cfg`, or to see what goes in one, read the [machine-cfg reference](docs/machine-cfg.md).

## Get the latest settings

1. Run this command:

   ```bash
   chezmoi update
   ```

   If the machine has not been updated for a long time, check first whether it has the [old layout](docs/upgrade.md).

   If you see "config file template has changed", run `chezmoi update --init`. It also rebuilds chezmoi's own settings.

   If you see "source state requires chezmoi version", your chezmoi is too old. Run `chezmoi upgrade`, then run the update again.

   If chezmoi says a file "has changed since chezmoi last wrote it", choose `diff` to see the difference before you choose `overwrite` or `skip`.

## Commands

| Command | What it does |
| --- | --- |
| `chezmoi update` | Downloads the latest settings, then applies them. |
| `chezmoi apply` | Applies the settings already downloaded. It does not download newer ones from this repository. |
| `chezmoi diff` | Shows what would change, without changing anything. |
