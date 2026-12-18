<p align="center">
  <img src="docs/icon.svg" width="112" alt="machin-notes — a paper note with a markdown hash">
</p>

# machin-notes

Agent-first, local-first notes for [machin-365](https://github.com/javimosch/machin-365)
— a Notion-shaped job done the machin way: markdown bodies, your data on your
own computer, and every operation a scriptable CLI command with JSON on stdout.
Single native binary, no runtime. Part of the Machin desktop ecosystem.

- **CLI-first, agent-first.** stdout is the API: JSON by default, typed errors
  with semantic exit codes, embedded `guide` and `help-json`
  ([cli-specs](https://cli-specs.intrane.fr/) conformant — output + guide,
  19/19). An agent can drive it end to end with no external docs.
- **Local-first storage**, same seam as machin-tasks:
  - **local bkn** (preferred): the suite-managed bkn from
    `$MACHIN_365_HOME/config.json` (`local_port`/`local_token`), collection
    `m365/notes`. Every write stamps `_mtime` for last-writer-wins sync;
    deletes write a `sync/tombstones` record first so they propagate.
  - **SQLite fallback**: `$MDK_NOTES_DB` >
    `$MACHIN_365_HOME/data/notes/notes.db` > `~/.local/share/mdk-notes/notes.db`
    — used when no bkn endpoint is configured or reachable.
- Force a backend with `MDK_NOTES_BACKEND=bkn|sqlite`, or point at any bkn
  with `MDK_NOTES_BKN_URL` + `MDK_NOTES_BKN_TOKEN`.
- **No lock-in.** `export` writes one plain `.md` file per note (frontmatter +
  body); `import` reads them back. Your notes are never hostage.

## Use

```sh
machin-notes new "deploy runbook" --stdin --tags ops,infra < runbook.md
machin-notes list [--tag ops] [--limit n] [--text]
machin-notes search sqlite
machin-notes show <id> [--body-only|--text]
machin-notes set <id> [--title t] [--body s|--stdin] [--tags a,b]
machin-notes append <id> --stdin < addition.md
machin-notes rm <id>
machin-notes export ~/notes-md        # plain markdown files out
machin-notes import ~/notes-md        # …and back (upserts by frontmatter id)
machin-notes guide                    # the full embedded mental model (JSON)
machin-notes help-json                # machine-readable command catalog
machin-notes feedback "<message>"     # best-effort relay feedback
machin-notes ui [--port N] [--no-open]  # local web UI in your browser
```

## The web UI

`machin-notes ui` serves a single-page UI on **127.0.0.1 only** (default port
17631) and opens your browser: sidebar with search, editor with markdown
preview, ctrl+s saves. It is a second client of the same store — the JSON
endpoints under `/api/notes` mirror the CLI verbs exactly, so agents can drive
the same HTTP surface the page uses. Foreground process, Ctrl-C stops it.
`/guide` and `/llms.txt` are served too (cli-guide-spec).

A note is `{id, title, body, tags, created, updated}` — body is plain
text/markdown, tags one comma-separated string. Ids are opaque strings and are
backend-local (sqlite ints vs bkn ULIDs).

## Backend selection, honestly

The backend is probed once per process. If you want bkn (and sync), start the
suite service **first**: `machin-365 service start`. Otherwise the note lands
in SQLite — two separate stores, no automatic merge. This is the same
behaviour as machin-tasks.

## Build

Requires `machin` on PATH:

```sh
git clone https://github.com/javimosch/machin-notes
cd machin-notes && ./build.sh         # → build/machin-notes (~7 MB static)
```

## What this is not (yet)

- No native desktop window yet — the embedded web UI (`machin-notes ui`) is
  the fast interface today; a machin-desktop app over the same store is the
  planned follow-up for the non-technical audience, same as Tasks/Chat.
- No full-text index — search is client-side substring, fine at notes scale.
- No rich text or embedded media — markdown and links.

## License

MIT
