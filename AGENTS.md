# machin-notes — agent orientation

## Layout

- `src/data.src` — the backend seam (bkn primary / sqlite fallback), copied
  from machin-tasks' `app/data.src` and adapted: notes records, no caching
  (this is a one-shot CLI, not a long-lived GUI). Collection `m365/notes`.
- `src/notes.src` — output helpers, `guide` (embedded JSON, cli-guide-spec),
  `help-json`, `feedback`.
- `src/cmds.src` — CRUD commands + `main()` dispatch.
- `build.sh` — `machin encode` + `machin build --static` → `build/machin-notes`.

Keep every source file under 500 LOC.

## Build & verify

```sh
./build.sh
machin check src/data.src src/notes.src src/cmds.src
```

Smoke (sqlite, no server needed):

```sh
export MDK_NOTES_BACKEND=sqlite MDK_NOTES_DB=/tmp/n.db
echo hi | ./build/machin-notes new t --stdin
./build/machin-notes list
```

Conformance: `cli-spec-conformance check ./build/machin-notes --specs output,guide`
— currently 19/19.

## The web UI

`src/ui.src` + `web/page.html` (embedded at build time by `gen_page.py` →
`src/gen_page.src`, gitignored-ish generated file). Endpoints mirror CLI verbs
under `/api/notes`. Loopback only, foreground. Structural rules learned the
hard way:

- **Handlers must never reach probe()** — it writes globals, and machin's
  race checker flags any global write reachable from a machweb handler.
  probe() runs once in main()/cmd_ui before serve; after that the backend
  globals are read-only.
- **No cached sqlite handle** — each store op opens and closes its own handle
  (machweb serves each request in its own goroutine; a shared handle is a
  data race). Cost is nothing at notes scale.
- **req.path carries the query string** — route matches must strip it
  (route_path) or `?search=` breaks exact matches.

## Hard rules

- stdout is a versioned JSON API. Additive changes only. Logs never go to stdout.
- Errors: typed JSON `{"ok":false,"error":{code,type,message,recoverable,suggestions}}`
  + matching semantic exit code. No internal retries.
- Every write stamps `_mtime` (ms); bkn deletes write a `sync/tombstones`
  record FIRST, then DELETE — order matters, sync resurrects non-tombstoned
  deletes.
- bkn ids are ULIDs, sqlite ids are ints — both are opaque strings in the API.
- `write_file` returns bytes written, `-1` on error (not 0 on success).

## CI / release

`ci.yml`: typecheck + build + smoke on every push. `release.yml`: tag `v*` →
linux amd64+arm64 static binaries + SHA256SUMS, with the same release guard as
the other m365 repos (tag must be on master, CI green). Asset names:
`machin-notes-linux-<arch>`, no version in the filename — the machin-365
catalog.json contract.
