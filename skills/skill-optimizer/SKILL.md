---
name: skill-optimizer
description: Review and improve existing skills so that they are correct, short and still needed. Use when asked to review, audit, optimize, trim or fix a skill or a set of skills, when a skill gives wrong instructions or loads at the wrong time, or after moving to a newer Claude model.
---

# Skill optimizer

A skill should hold only what Claude can't know or would get wrong. Wrong instructions cost more than long ones, so run what the skill says (read-only commands, in the sandbox and outside it) before you judge its wording. If a skill is correct and still needed, leave it alone. Check its use first, even for one skill: one that is never used may only need removing.

## Built-in tools

| Need | Use |
|---|---|
| Cost and use of each skill on this machine | `claude -p "/skill-doctor"` |
| Dated wording, contradictions, missing files | The `claude-api` skill with `prompt-audit <path>` (users type `/doctor prompt-audit <path>`). It doesn't run a skill's commands |
| Broken frontmatter | `claude plugin validate <folder of skills>` |
| Measured comparison of two versions, or tuning a description | The `skill-creator` skill. It is thorough and slow, so keep it for a skill that matters or a result in doubt |
| Tests for a skill that ships in a plugin | `claude plugin eval` |
| Hiding a skill without deleting it | `skillOverrides`: `name-only`, `user-invocable-only` or `off` |

New ones appear often. For a review of many skills, check `https://code.claude.com/docs/en/skills.md` first, and if a built-in now does something this file covers, use it and remove that part here.

## Easy to miss

- Status that is copied into a skill goes stale. Point to the file or command that has the current answer.
- A rule that must hold every time belongs in a setting or hook. A skill can't enforce it.
- Only about the first 5,000 tokens of a loaded skill survive compaction. Put detail that few requests need in a file beside it.
- A choice the user made isn't clutter. Check `git log` before you cut an odd-looking line, and ask before you delete a skill.
- Edit the source, not an installed copy, and leave skills from a plugin, claude.ai or a tool alone. In a chezmoi setup, `manage-skills` says how an edit goes live.

## Prove it

Test in new sessions, because this one already knows the answers. Use requests the user would really type, that don't name the skill, plus one that should not load it.

```bash
claude -p "<request>" --permission-mode plan --output-format stream-json --verbose --no-session-persistence </dev/null \
  | jq -r 'select(.type=="assistant").message.content[]? | select(.type=="tool_use") | .name + " " + (.input.skill // .input.command // "")'
```

Then run the same request with the skill off: `--settings '{"skillOverrides":{"<name>":"off"}}'`. **If the result is as good, cut the part that made no difference, or propose dropping the skill.** Do this again after each new model.

Run these outside the sandbox, or every command inside them fails. Each one uses the user's plan, and plan mode still runs read-only commands, so avoid requests that would show private data.

Report what was wrong, what is still weak or untested, and what only the user can decide.
