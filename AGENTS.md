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
