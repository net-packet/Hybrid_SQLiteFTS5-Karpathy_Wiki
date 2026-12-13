# Upstream comparison: Nous `llm-wiki` vs this archive

When the user asks how our method compares with the official Nous Research skill — or proposes adopting something from it — start here instead of re-deriving the comparison.

## Where the full text lives

- Docs page `hermesagent.com/docs/user-guide/skills/optional/research/research-llm-wiki` is a summary; it truncates or omits the `references/` files entirely.
- Canonical copy on disk: `/opt/hermes/optional-skills/research/llm-wiki/` — `SKILL.md` plus `references/typed-graph.md`. Read it there. A `raw.githubusercontent.com/.../skills/...` path 404s because the skill ships inside the package, not the repo tree.
- The copy installed under `/opt/data/skills/research/llm-wiki/` can lag the published version (2.1.0 vs 2.2.0). Check `version:` in its frontmatter before quoting it as current.

## What each side optimises

| Axis | Upstream | This archive |
|---|---|---|
| Search | `search_files` grep over `.md` | SQLite FTS5 + Persian folding |
| Numbers | no arithmetic rule at all | every figure cited; three sum checks |
| Structure | one flat vault | `collections/<theme>/` |
| Page metadata | YAML frontmatter (type/tags/confidence/updated) | none — `index.db` + `log.md` |
| Promotion trigger | ingest step ③ searches pages for entities the source mentions | ingest step 9 + reading the previous `lint` queue |
| Lint | 10 checks + report + log line | 6 error checks + 1 warning |
| Sources | frontmatter `sources:` | mandatory `## منابع` block |
| Notes / books | no equivalent | `user-note`, `user-reading` |

## Deliberately not adopted

Do not cargo-cult these in on a future "let's match the official skill" impulse. Each was weighed and rejected:

- **Frontmatter on every page** — no consumer; metadata already lives in `index.db` and `log.md`. The topic-page contract says so explicitly.
- **Tag taxonomy** — collections are the axis; tags on a few dozen pages are noise.
- **`_archive/`** — this user wants retired material purged completely, not parked.
- **`_meta/topic-map.md`, splitting `index.md` at 50 entries** — meaningless below ~100 pages.
- **Obsidian / obsidian-headless sync** — not in use here.
- **Typed graph mode** — needs `relations:` frontmatter and an external dependency; by its own scope test it only pays off when questions are multi-hop, and ours are single-page lookups plus arithmetic. The transferable part is the alias discipline, which we do in prose (`## نام‌ها و املای دیگر`).

## What was taken from it

- Topic-page contract for `entities/`/`concepts/`: a five-part frame (canonical H1, one-line quote, `## خلاصه`, `## منابع` with ≥1 source-page link (upstream writes 2-tier; our rule 4 dropped the count), `## مرتبط`) plus a free 2–5 section body, `## نام‌ها و املای دیگر` mandatory on a multi-name entity, and no frontmatter. Canonical text: `SCHEMA.md` → "Topic Page Contract".
- Bulk-ingest batching: read all → one search pass → one index update → a single log entry.
- Log prefix `## [YYYY-MM-DD] action | subject`.
- "A merge done wrong is worse than a merge not done" — propose, never auto-merge.

## Where this archive is ahead

Upstream's Page Thresholds is a gate with no trigger: nothing re-tests it when a second source arrives, and only the optional graph mode ever proposes merges. Our `lint` check 7 is an actual detector, partial as it is. Copying their structure would import that defect, not fix ours — so when comparing, keep the direction of the fix in view.
