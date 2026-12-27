---
name: screenshot-window
description: "Capture one macOS app window as an image and look at it. Use when asked to screenshot, show, view or check an app's window, or when seeing a native app's window would answer the question. For web pages, use a browser tool."
compatibility: Requires macOS 26 or later on Apple Silicon and Screen Recording access.
allowed-tools: Bash(make -C ~/.claude/skills/screenshot-window *), Bash(~/.claude/skills/screenshot-window/bin/wincap *), Read
---

# Screenshot a window

`wincap` finds a window by app name and saves a picture of it. Output is JSON.

```bash
~/.claude/skills/screenshot-window/bin/wincap capture --app "Ghostty" --title "part of the title"
```

Then `Read` the `path` it returns.

**Run it alone, exactly as written above.** It must run outside the sandbox. Claude Code's settings allow that only for a call that starts with this `~/.claude/...` path and contains nothing else. With a pipe, `cd`, redirect, `$(...)` or a different path, it stays in the sandbox and fails with `"error": "timeout"`. Don't put it in the background either.

| Option | Effect |
|---|---|
| `--app <name>` | Part of the name shown in the menu bar, any case |
| `--title <text>` | Part of the window title |
| `--window-id <id>` | One exact window, from `list` |
| `--out <path>` | Where to save. Default: the user's screenshot folder |
| `--format png\|jpg\|tiff` | Default `png` |

`wincap list --app <name>` shows the windows with their IDs, titles and positions. It leaves out minimized windows and other Spaces (add `--include-offscreen`), and menu bar items (add `--all-layers`).

## When it fails

| Result | Do this |
|---|---|
| `ambiguous_match` | Choose from `candidates` by title, then use `--window-id`. Ask only if the titles don't settle it |
| `no_matching_window` | Run `list` without `--app` to find the right app name |
| `timeout` | Check that the call was run alone, as above, then try once more. If it still fails, use `dangerouslyDisableSandbox: true` |
| `capture_failed` about permissions | Stop, and ask the user to grant Screen Recording (below) |
| The shell can't find or run `wincap` | Build it once: `make -C ~/.claude/skills/screenshot-window build`. If that fails with "Operation not permitted", build outside the sandbox |

## Screen Recording access

System Settings > Privacy & Security > Screen Recording needs two entries: the terminal app, and `wincap` itself. Add `wincap` by its real path (`realpath ~/.claude/skills/screenshot-window/bin/wincap`).

Each rebuild cancels `wincap`'s entry, unless `PERSONAL_CODESIGN_IDENTITY` names a stable signing identity when you build. Never write the identity itself in this repo.
