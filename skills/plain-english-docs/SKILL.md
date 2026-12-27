---
name: plain-english-docs
description: Use whenever you write or rewrite human-facing documentation, READMEs, setup guides, instructions, or explanations. Write plain English a non-technical reader can follow. Excludes code comments and commit messages.
---

# Write plain English

Use this skill whenever you write or rewrite documentation, a guide, instructions, or an explanation that someone will read to get something done. Apply it in files and in replies. Do not apply it to code comments or commit messages.

## Pick one mode per section

Before writing each section, pick exactly one mode:

| Mode | What the reader needs |
| --- | --- |
| Tutorial | Learn by doing a guided exercise for beginners. |
| How-to | Finish a specific task. |
| Reference | Look up a fact, option, or command. |
| Explanation | Understand the background or why something works this way. |

Never mix modes within a section. If a how-to needs to explain a concept, put the explanation in its own clearly labeled block the reader can skip. Keep the steps usable without that block. A short definition at first use or a recovery note beside a step does not turn a how-to into an explanation.

## Write sentences the reader can act on

- Define every term a non-expert might not know in the same sentence where it first appears. Include abbreviations. Do not send the reader to a glossary.
- Write steps as commands, one action per step. Number them when there is more than one, even if the source is a paragraph. "Open Settings." "Choose GitHub." "Click Install and Authorize." In the last example, **Install and Authorize** is one button label.
- Say where before what: "In Settings, click Publish," not "Click Publish, which is in Settings."
- Name the place. Use the actual menu, tab, or button label instead of "on the left," "over there," or another screen direction that might change.
- Put reasons in a separate sentence or paragraph, never inside a step. If the reader needs background, use a separate explanation block.
- Use no em dashes. Use a full stop. If the aside does not work as a sentence on its own, cut it.
- Use the plain word: "wrong," not "suboptimal"; "use," not "leverage" or "utilize"; "before," not "prior to"; "to," not "in order to."
- Never write "simply," "just," "easy," or "please" in an instruction. Tell the reader what to do without judging how hard it is.

## Cover failures next to the step

For every step that can fail, put a separate, indented sentence immediately below its command: "If [what the reader sees], [what to do next]." Name the missing item, error message, or other sign the reader can see. Give a specific next action. Do not save all recovery advice for the end of the guide. Do not guess the cause or invent a fix.

Example: "If the repository, the place where your project files are stored, is missing from the list, check which GitHub account is signed in. If the account is right, ask the project owner to give that account access."

## Agent English to cut

Do not use these words or phrases in your own prose: "leverage," "utilize," "robust," "seamless," "streamline," "delve," "comprehensive," "note that," "it's important to," and "as mentioned above." Say what you mean or cut the phrase. Keep exact interface labels, commands, and quotes intact when the reader needs them as written.

When the user flags a new word or phrase as agent English, add it to this list in the maintained source copy of `SKILL.md`. Add it once and use the updated list on the current draft.

## Check before delivering

Run each check on the draft. Fix anything that fails before you send it.

1. Count the em dashes in your draft. The count must be zero.
2. List every term a non-expert would not know. Check that each is defined in the sentence where it first appears.
3. Read each section. Ask whether it tells the reader to do something, helps them look something up, or tells them why. Split any section that alternates between modes.
4. Check each step that could fail. Make sure the reader knows what failure looks like and what to do next.
5. Read the weakest sentence aloud. If it needs a second read, rewrite it.
