---
name: safari-browser
description: Drive a real browser (Safari Technology Preview, through the safari-mcp-stp MCP server) to open URLs, read pages, click, fill in forms, take screenshots, and inspect network requests and console errors. Use whenever a live page would settle the question, even if nobody says "browser" - checking that a link works, confirming a UI change renders before calling it done, reproducing a page bug, reading a page that needs JavaScript or a login, or debugging a blank page, failed request or redirect loop.
---

# Safari browser

## Standard flow

```
create_tab()                      # no url yet, see Network requests below
set_viewport_size(1440, 2200)     # every session, even for one quick read
navigate_to_url(url)
get_page_content(...)             # read; note the uid=N of anything you need
page_interactions([...])          # send all clicks and typing in one call
close_tab(handle)
```

- **Always set the viewport.** The default is about 1024x641, which gives you a tablet layout. The setting belongs to the window, so once is enough. The result may be a little shorter than you asked for.
- **Leave signed-in tabs open.** If a skill or the user relies on a login in this browser, reuse the tab from `list_tabs` and skip `close_tab`. Closing it can lose the login.

If the tools time out or act as if the server is offline, run `open "/Applications/Safari Technology Preview.app"`, wait a moment and retry once. If that fails, tell the user to reconnect `safari-mcp-stp` in `/mcp`.

## Reading

The defaults of `get_page_content` hide a lot: it reads the visible area only, and cuts every paragraph to 15 words.

| You want | Pass |
|---|---|
| A quick look | nothing |
| Full text | `region: "entire_page"`, `maxWordsPerParagraph: 500` |
| Content inside an embedded frame | `includeSubframes: true` |

- Apps that render late can return just `root`. Read again after a few seconds.
- `uid`s are only good until the next read or page change.
- `evaluate_javascript` is for what text can't tell you, such as computed values. `$uid(N)` is in its documentation but **fails here** (`Can't find variable: $uid`), so find elements with `document.querySelector`. One call can run for at most 30 s.
- `screenshot` returns a file path. `Read` that file to see it.

## A page that won't load or looks wrong

**`navigate_to_url` reports success even when the load failed.** Check `page_info`: the title is `Failed to open page`.

If the page loads but is wrong, go in this order:

1. `page_info`: is this the page you expected?
2. `list_network_requests` with `filter: {status_min: 400}`, then `get_network_request(id)` for the headers and the error body.
3. `browser_console_messages`. **Each read empties the list.** Pass `clear: false` if you want to read it again.
4. `screenshot`, to see what it looks like.

**Network requests:** the first load of `create_tab(url: ...)` isn't recorded. Open an empty tab, then navigate.

## Saving a page as Markdown

`savePath` writes JSON, not Markdown. Pull out the text:

```bash
jq -r .content saved.json > page.md
```

- Pass `maxWordsPerParagraph: 500`, or most paragraphs end in `…`.
- Menus, footers and cookie notices are included. Remove them by hand.
- Tables turn into loose lines of cell text. Rebuild the ones you need.
- Many docs sites serve clean Markdown if you add `.md` to the URL. Try that first.
- Save the pages you need, not a whole site or book. For a full copy, point the user to the site's own download.

For a PDF, `navigate_to_url` returns nothing, so call `get_page_content` afterwards. You get plain text with no headings, whatever format you ask for.
