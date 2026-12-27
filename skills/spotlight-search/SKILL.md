---
name: spotlight-search
description: "Find local files on macOS with Spotlight (mdfind) by name, content, type or date, across the whole disk and inside PDFs and Office files. Use when asked to find or locate a file or document and the folder isn't known, or to list recently changed documents. Not for searching code in a known repo, and it can't see hidden folders such as .git."
allowed-tools: Bash(mdfind *), Bash(mdls *), Bash(mdimport *), Read
---

# Spotlight search

**Run `mdfind` outside the sandbox.** If settings have `"mdfind *"` in `sandbox.excludedCommands`, a call that is only `mdfind` gets out by itself. Otherwise, or with a pipe, loop or `$(...)`, set `dangerouslyDisableSandbox: true`. Inside it, every search returns nothing, with no error, and `mdutil -s` says "Spotlight server is disabled". Never report "not found" from a sandboxed search.

## Queries

```bash
mdfind "quarterly report"                       # name or content; all words must match
mdfind 'budget OR invoice'                      # either word; OR in capitals
mdfind '"project status"'                       # exact phrase; needs the inner quotes
mdfind -name "quarterly_report"                 # name only
mdfind -onlyin ~/Downloads "invoice 2026"       # one folder and below
mdfind 'kind:pdf budget'                        # also kind:word, kind:presentation, kind:spreadsheet
mdfind 'kMDItemTextContent == "*budget*"cd'     # content only; cd = ignore case and accents
mdfind 'kMDItemFSContentChangeDate > $time.today(-7) && kMDItemTextContent == "*meeting*"cd'
mdfind 'kMDItemFSCreationDate > $time.iso(2026-01-01)'
```

- Plain word searches ignore case. `kMDItem...` comparisons don't unless you add `cd` after the closing quote. `CONTAINS[cd]` is not supported here: it matches nothing.
- Combine `kMDItem...` conditions with `&&` and `||`. Those don't work between plain words. `kind:` doesn't work inside them; use `kMDItemContentType == "com.adobe.pdf"`.
- Results are paths only, in no order. For text around a match, run `rg -C 3` on the file, or `pdftotext <file> - | rg -C 2` for a PDF.

Newest first:

```bash
mdfind -onlyin ~/Downloads "query" | while IFS= read -r f; do
  printf '%s\t%s\n' "$(mdls -raw -name kMDItemFSContentChangeDate "$f")" "$f"
done | sort -r | cut -f2-
```

## What it misses

- Anything under a folder whose name starts with a dot (`.git`, `.obsidian`), and folders listed in Spotlight's privacy settings. Use `rg --hidden` there.
- Text inside images.

If a file you know exists is missing, refresh just that file or folder with `mdimport -i <path>`. It needs no `sudo`, and new content can be found in seconds. Don't rebuild the whole index with `mdutil -E`.
