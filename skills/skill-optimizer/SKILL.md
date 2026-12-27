---
name: skill-optimizer
description: Review and improve existing skills so that they are correct, short and still needed. Use when asked to review, audit, optimize, trim or fix a skill or a set of skills, when a skill gives wrong instructions or loads at the wrong time, or after moving to a newer Claude model.
---

# Skill optimizer

A skill should hold only what Claude can't know or would get wrong: facts about this setup, tool behavior that surprises, limits that prevent harm, and the user's decisions. Everything else gets in a better model's way.

**Wrong instructions cost more than long ones.** Find those first. If a skill is correct and earns its place, leave it alone.

## Built-in tools

Use these instead of doing the step by hand. New ones appear often, so check `https://code.claude.com/docs/en/skills.md` and `commands.md` beside it. When a built-in covers something below, use it and remove that part here.

| Need | Use |
|---|---|
| Cost and use of each skill on this machine | `claude -p "/skill-doctor"` |
| Dated wording, contradictions, missing files | The `claude-api` skill with `prompt-audit <path>` (users type `/doctor prompt-audit <path>`). It doesn't run a skill's commands, so it can't tell whether they work |
| Broken frontmatter | `claude plugin validate <folder of skills>` |
| Measured comparison of two versions, or tuning a description | The `skill-creator` skill. It is thorough and slow, so keep it for a skill that matters or a result in doubt |
| Tests for a skill that ships in a plugin | `claude plugin eval` |
| Hiding a skill without deleting it | `skillOverrides`: `name-only`, `user-invocable-only` or `off` |

## Check the claims

This is the step no built-in does. Read each skill in full with its files, then test what it says:

- Run its commands, read-only ones only, and compare options with the tool's own `--help`. Try them in the sandbox and outside it. The worst failures are silent, such as an empty result with no error.
- Compare it with `CLAUDE.md`, the user's memories, and other skills on the same subject. Where two disagree, test which is right.
- Check that the paths, branches and settings it names exist, and that any status it gives is current.
- Read `git log` for lines that look odd. A choice the user made isn't clutter, even if you would choose differently.

## Edit

- **Cut** what Claude does well without being told, general knowledge, stories about how a rule came about, and steps whose order doesn't matter.
- **Keep** exact commands where only one way is safe, confirmation before harmful actions, and the reason for a rule that looks strange.
- **Point to status, don't copy it.** Name the file or command that has the current answer.
- **Put the most important rule first.** Only the start of a long skill survives compaction.
- **Move out** detail that only some requests need, into a file beside `SKILL.md`, and say when to read it.
- **Move a rule that must hold every time** into a setting or hook. A skill can't enforce anything.
- **Description:** say what it does and when to use it, in kinds of request rather than lists of phrases. Name the neighboring skill when the two could be confused.
- **Merge or remove** skills that do the same job. Ask before you delete one.

Edit the source, not an installed copy. Leave alone skills that a plugin, claude.ai or a tool installs. In a chezmoi setup, `manage-skills` says where the source is and how an edit goes live.

## Prove it

Test in new sessions, because this one already knows the answers. Use requests the user would really type, that don't name the skill, plus one or two that should not load it.

```bash
claude -p "<request>" --permission-mode plan --output-format stream-json --verbose --no-session-persistence </dev/null \
  | jq -r 'select(.type=="assistant").message.content[]? | select(.type=="tool_use") | .name + " " + (.input.skill // .input.command // "")'
```

- Did the right skill load, and did the first commands follow it? If not, fix the wording and run it again. If better wording doesn't help, the fix belongs in a setting.
- **Is the skill still needed?** Run the same request with `--settings '{"skillOverrides":{"<name>":"off"}}'`. If the result is as good, propose removing the skill or the part that made no difference.

Each run uses the user's plan, so test the skills you changed most. Plan mode still runs read-only commands, so avoid requests that would show private data.

## Report

Lead with what was wrong and is now right, then what is still weak or untested, then the decisions only the user can make. Sizes come last.
