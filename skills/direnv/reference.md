# Changing dot_bash_env.tmpl

Read this before you edit `home/dot_bash_env.tmpl`. Each rule below prevents a failure that has happened.

| Rule | What breaks without it |
|---|---|
| Keep plain exports (`PATH`, the machine-cfg defaults) inside the `_BASH_ENV_GUARD` block | One tool call can source the file twice in the same process. An unguarded default then overwrites the value direnv just set |
| Keep the direnv functions and the first resolve outside the guard | They depend on the current directory and must run again. Defining them twice is harmless |
| Use `direnv exec . env -0`, not `direnv export bash` | `export` prints a difference from its own last run. In a new one-shot shell it can leave variables unset, even when repeated |
| Keep `env -u BASH_ENV` in front of `direnv exec` | direnv runs `.envrc` with `bash -c`, which would source `~/.bash_env` again, without end |
| Keep the two leading underscores in `__direnv_resolve` | Claude Code's shell snapshot drops functions whose name starts with exactly one underscore, so `cd` fails with `command not found` ([#55816](https://github.com/anthropics/claude-code/issues/55816), [#40602](https://github.com/anthropics/claude-code/issues/40602)) |
| Read with `< <(...)`, not a pipe | A pipe runs the loop in a subshell, so its exports are lost |
| Skip names that aren't valid identifiers, and readonly variables | Malformed names from system daemons, exported functions, and a readonly `TMOUT` make `export` fail |
| Keep the loop that unsets missing variables | Variables from the previous directory would stay set after `cd` |
| Warn when nothing is resolved but an `.envrc` or `.env` exists | `direnv exec` prints nothing when the file is blocked, which looks like missing credentials with no cause |

## Test a change

Edit `~/.local/share/chezmoi/home/dot_bash_env.tmpl`, then run `chezmoi apply`. That skips the commit and pull. Copy the working version back to `~/Developer/dotfiles/home/dot_bash_env.tmpl` before you commit.

Use a repo whose `.envrc` sets a known variable, and check all three cases in new tool calls:

```bash
echo "${VAR:+set}"                          # outside the repo: empty
cd <repo> && echo "${VAR:+set}"             # set
cd <repo> && cd - >/dev/null && echo "${VAR:+set}"   # empty again
```
