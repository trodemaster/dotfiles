---
name: manage-skills
description: Add, move, rename, remove or edit a Claude Code skill in the chezmoi-managed dotfiles and machine-cfg repos. Use when asked to create or change a skill, when a skill needs to end up in ~/.claude/skills/, or when an edit to a skill doesn't show up.
---

# Managing skills

## Pick the repo

| Repo | For | How an edit goes live |
|---|---|---|
| `~/Developer/dotfiles/skills/<name>/` | Useful on any machine. **Public repo:** no real names, hostnames, addresses or employer details, in commit messages too | Commit, push, then `chezmoi update`. The links point at chezmoi's own copy in `~/.local/share/chezmoi`, so an edit in `~/Developer/dotfiles` does nothing until then |
| `~/Developer/machine-cfg/skills/<name>/` | Work-only or personal-only. Private, with a separate repo for each | Right away: the links point at this checkout. Commit and push so other hosts get it |

If both have a skill with the same name, machine-cfg wins. Only these two folders are linked: a skill in `machine-cfg/<host>/skills/` is not loaded.

## Add, rename or remove

1. Run `git pull` first. Other hosts push to these repos.
2. Create, move or delete the folder. The entry file must be named exactly `SKILL.md`.
3. Commit and push from inside the repo, so direnv picks the right GitHub account.
4. For dotfiles, run `chezmoi update`. For machine-cfg, run `chezmoi apply`. Either one adds and removes the links in `~/.claude/skills/`. Don't create them by hand.
5. Check that `ls -l ~/.claude/skills/<name>` points where you expect.

To review or improve a skill's content, use `skill-optimizer`.
