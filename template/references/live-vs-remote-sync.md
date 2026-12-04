# Live archive vs GitHub Wiki: sync audit

When the user asks only whether the live skill/archive matches the GitHub Wiki, and says not to change anything: **do not clone, do not push**. Compare hashes and report. No git repo exists on this machine, so `git status` / `git log` / `git diff` cannot answer; the GitHub API is the source of truth.

## Name mapping (not one-to-one)

| On GitHub | Live counterpart |
|---|---|
| `SCHEMA.md` (and `Home.md`, a same-size copy of it) | `/opt/data/documents/SCHEMA.md` |
| `doclib.py` | `/opt/data/documents/doclib.py` |
| `Skills-And-Automation.md` | `skills/productivity/document-archive/SKILL.md` |
| `Ingest-Workflow.md` | `references/ingest-procedures.md` |
| `Wiki-Layer.md` | `references/wiki-page-contract.md` |
| `references/<name>.md` | same name under `references/` |
| `README.md`, `Architecture.md`, `CLI-Reference.md`, `Design-Decisions.md`, `Collection-*.md`, `_Sidebar.md`, `_Footer.md` | GitHub only, no live file in `documents/` |

Comparing by filename alone pairs the wrong files: the wiki's long pages (`Ingest-Workflow.md`) carry the short reference names.

## Procedure

1. Read `pushed_at` from the repo API, to know how old the last sync is.
2. List the root and `references/` directories from the API (`contents/...`) with sizes.
3. For each pair, fetch the raw file from `raw.githubusercontent.com/<owner>/<repo>/main/<path>`, hash it locally, compare with the live file's hash.
4. Report in four buckets: SAME, DIFF (live changed), remote-only, local-only.

Size difference alone proves a file changed; only the hash proves which side is newer, and `pushed_at` gives the direction (anything DIFF with a remote push weeks old means the live copy moved on).

## Pitfalls

- Create the scratch directory (`mkdir -p`) before writing fetched files; otherwise the fetch silently writes nothing and the read raises `FileNotFoundError`, which looks like a network error and is not one.
- The live `SKILL.md` is far larger than the wiki's `Skills-And-Automation.md`. That gap is normal drift, not a fetch failure; report both sizes so the user can judge.
- Remote files with no live counterpart still matter: they are the only copy, so deleting them from the repo would lose content that exists nowhere else.
