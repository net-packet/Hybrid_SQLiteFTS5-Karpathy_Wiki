# Parity with the upstream `llm-wiki` skill — adopt / skip / verified gaps

Door for one recurring question: *"the official Nous `research/llm-wiki` skill does X — should we?"*
Read this before proposing or importing anything from that pattern.

**Mode: report first, don't implement.** When the user asks to compare / evaluate / "propose improvements", deliver findings plus a ranked plan and stop. Editing `SKILL.md`, `doclib.py`, or the repo on the back of a review request is out of scope until the user picks items — same read-only discipline as the status-reporting section.

**Answer a risk question from upstream's own text first.** When the user worries about a consequence —
page sprawl, "we deleted the budget ceiling", duplicate pages — quote what upstream actually prescribes and
mark each line as theirs or ours *before* proposing anything. Do not invent a numeric guard ("at most 3 new
pages per collection") and present it as the fix: upstream's `Page Thresholds` block puts **no cap on
creation at all**, and a number we made up is read as a rule the user should follow. Upstream's only brake on
volume is the passing-mention filter plus "if an ingest would touch 10+ existing pages, confirm the scope
first" — and that one gates *changing* pages, not creating them.

## The two skills optimize different things

Upstream is the Karpathy *pattern*: a flat prose wiki with no index, no database, pages found by grep. Its
checks therefore measure **page quality** (frontmatter, confidence, staleness, contradictions, tags). Ours is
a Persian document archive: SQLite/FTS5 retrieval, mandatory citations, arithmetic verification, several
collections, raw files that include scans and spreadsheets. Our checks measure **retrieval and number
correctness**.

Copy the checks that fire on *our* data, not the layout. A structural feature imported because upstream has
it, with nothing here that reads it, is decoration — the mirror of the rule in `wiki-promotion.md`:
*a gate without a trigger is dead text; so is a metadata field without a consumer.*

## Verdict table

| Topic | Upstream | Ours | Verdict |
|---|---|---|---|
| Page YAML frontmatter (title/created/updated/type/tags/sources) | required on every page | none; metadata lives in `index.db` + `log.md` | **Skip wholesale.** No consumer: `search` reads SQLite, not the file. Adopt only the fields a check would read (updated / superseded-by) — and only together with that check. |
| Tag taxonomy in `SCHEMA.md` | 10–20 mandatory tags | none; collections are the axis | **Skip.** At this size tags only add drift. |
| Orientation triad (SCHEMA → `index.md` → last ~30 log lines) | marked CRITICAL, every session | `cat SCHEMA.md` only | **Adopt.** Cheapest real gain: `log.md` is the only record of *why*, and not reading it restarts every pass from zero. |
| Contradiction policy (both claims + dates + frontmatter flag) | 4 steps + `contested:` | content-lint reports to user, never silently overwrites; intra-document conflicts get a contradictions subsection | **Mostly have it.** Missing: a marker for *cross-page* conflicts that lint can surface. Add only if lint reads it. |
| Staleness / confidence signals | `updated` age >90 days, `confidence: low` | none | **Adopt the idea, not the format** — a status line in the page's `>` blockquote, read by a lint warning. |
| Lint depth | 10 checks | 6 errors + 1 warning (check 7) | **Adopt three; no schema change needed:** inbound-link orphan (we only test "listed in index", so a page linked only from `index.md` passes), ≥2 outbound links, page >200 lines. `doclib.py links` / `graph` already compute the data. |
| Bulk ingest (read all → one search pass → one index update → one log entry) | 6 steps | per-file flow only | **Adopt as text.** The user sends batches; 10 steps × N is avoidable waste. |
| Filing valuable answers (`queries/`, `comparisons/`) | yes | analytic answers die in chat | **Worth adding later.** Costs lint + index changes. |
| `_archive/` for superseded pages | move + rewrite inbound links | delete, three places to clean | **Skip.** This user wants retired things purged completely, not parked. |
| Index header (`Last updated`, `Total pages: N`) | required | none | Optional; only if lint uses it as a completeness signal. |
| log.md heading `## [YYYY-MM-DD] action \| subject` | fixed action vocabulary | free-form `## <date> — <title>` | **Adopt.** Free-form headings cannot be counted, filtered, or rotated. |
| Obsidian / obsidian-headless | full section | — | Irrelevant here (headless server, non-Obsidian workflow). |

## The `Page Thresholds` block, line by line

Upstream's gate is a five-line block in the official SKILL.md. Answer "do we comply?" from the block, not
from memory:

| Upstream line | Ours | Status |
|---|---|---|
| Create when an entity/concept appears in **2+ sources OR is central to one source** | create when the topic owns a dedicated section, is in the title, or the document is wholly about it + the three-part test; **for a concept/standard/equipment model** a claim in the prose of 2+ independent sources also qualifies | **Half → partly restored.** "Central" is redefined structurally (dedicated section carrying numbers/dates/terms) and the count arm stays dropped for **entities** — table recurrence never creates one. For **concepts** the 2+ arm came back redefined as a *prose claim*, because these topics never take a heading and recurrence is their only evidence. Stricter on substance, looser on source count. |
| **Add to** the existing page when a source mentions something already covered | rule 3 "extend, don't create" + ingest step 9(b) | **Yes**, text only — nothing checks it (`behaviour-audit.md`). |
| **DON'T create** for passing mentions, minor details, or things outside the domain | tests 2 and 3 catch passing mentions and trivia | **Two of three.** "Outside the domain" exists only at *collection* scope (`COLLECTION.md`, `collection-scope.md`), never as a page-level rule. |
| **Split** a page over ~200 lines | rule 4, same number | **Prose yes, mechanism no** — our lint does not measure page size (verdict-table item 3). |
| **Archive** a fully superseded page (`_archive/` + drop from index) | in-page supersession note + the raw file's index row dropped (rule 7ج) | **Intent only, and the folder stays skipped on purpose** — this user wants retired things purged, not parked. Never import `_archive/` just to close this line. |

### What upstream actually produces (measured on a 4-document corpus)

Corpus: a contracts report with one dedicated section per contractor, a payment table of eight rows with no
prose, a single-topic technical procedure, and a budget supplement whose title is its subject — with one
contractor name shared by two documents.

| | Upstream `llm-wiki` | Ours |
|---|---|---|
| Topic pages from 4 sources | 10 (4 entities + 5 concepts + 1 comparison) | 5 (3 entities + 2 concepts) |
| Page per source document | none — raw files are Layer 1 | 4 (`wiki/sources/`) |
| Files on disk | 17 | 17 (4 raw + 4 sources + 5 topical + index/log) |
| Page size | 23–38 lines | 32–41 lines, table-heavy |
| Agent cost | 131 s / 7 tool calls | 618 s / 31 tool calls |
| Topics with a dedicated section | identical page set | identical page set |

Three things to carry into every sprawl answer:

- **The `2+` arm fires on a table row plus one passing sentence.** Upstream gave a full entity page to a name
  that appeared as a single row of the payment table and once inside another document's risk note; ours gave
  none. A 30-row table plus one shared reference document is therefore 30 entity pages upstream, 0 here —
  this is the mechanism behind "page count explodes", and our dedicated-section test is what blocks it.
- **No `sources/` layer means a document's own subject becomes a concept page.** Two of upstream's five
  concepts were source 1 and source 2 rewritten. Rule 3 suppresses that here because the `sources/` page
  already holds the subject.
- **Their pages are shorter than our contract.** Upstream practices 23–38 lines while rule 4 asks for 40, so
  "we build fewer pages" is the designed outcome, not a defect to repair.

## Measuring a claimed difference (A/B harness)

Arguing from skill prose about what upstream "would" do is the failure mode — run both.

1. Build the corpus yourself, 4–6 short documents (~30–45 lines) with the discriminators inside: one
   document with a dedicated section per named party, one bare table of many rows, one single-topic
   technical document, one whose title is its subject, and one name shared across two documents. Persian
   documents are the honest test — Persian digits and headings exercise the real path.
2. `scripts/ab-parity-sandbox.sh <inbox> <work>` builds both sides: `official/` gets only the raw files,
   `ours/` gets `doclib.py`, `SCHEMA.md`, a **copy** of the live `index.db` and a collection skeleton.
3. Dispatch two subagents **in parallel**, each told to follow exactly one skill verbatim (official:
   `research/llm-wiki/SKILL.md`; ours: `SKILL.md` + `SCHEMA.md` + `references/ingest-procedures.md`), same
   file list, same order, one wiki vs collection routing, archive pre-approved, and a hard boundary: write
   only inside their own sandbox, never the live archive or the repo. Tell the "ours" side not to re-`add`
   the pre-existing paths that came in with the copied `index.db`.
4. **Verify on disk yourself** — subagent output is a self-report. Count files and line counts on both trees,
   run `lint`, then compare the file sets. The file set is a solid finding; page *content* quality is not
   (two different agents wrote them).
5. Check the live archive afterwards (`DOCLIB_ROOT=/opt/data/documents python3 doclib.py stats` and
   `git status --short` in the repo) and say so in the report — the "nothing live was touched" claim is only
   credible with that line in it.

## Verified state of our implementation (measurements, not wishes)

Re-measure before quoting; this is a baseline, not a promise.

- No page starts with `---`. Metadata is in `index.db` (`files` table) and `log.md`.
- `lint` emits seven issue types: broken link, missing source, orphan page, not-in-index, no-source page,
  duplicate title, candidate-without-page. Enumerate from code, not prose:
  `grep -oE 'issues\.append\(\(coll, "[^"]+"' doclib.py | sort -u`.
- Longest page sat at 179 lines — the 200-line split threshold is not hypothetical.
- `sha256` lives in the DB and is used for **dedupe on `add`**, not for drift reporting.

## Two defects that follow from the above

**1. Re-adding a changed file at the same path used to abort the whole batch — fixed.** `files` carries
`UNIQUE(collection, rel_path)` and `cmd_add` wrapped the insert in no `try/except`; the sha256 lookup ran
first and compared *content*, so a same-name file whose content changed was not recognised as already
present — the INSERT raised `IntegrityError`, `conn.commit()` was never reached, and every file added
earlier in that batch was discarded with a traceback. `add_file` now branches explicitly on
(sha256, rel_path): new → INSERT; same content, moved path → UPDATE the name/path; **same path, different
content → UPDATE the row and rewrite its chunks**. A wiki page edited today re-indexes under its existing
`file_id`, and a batch containing it still indexes the new pages beside it. Rule 7ج keeps its
new-name rule for *raw* files (the old version stays and its index row is dropped on purpose), which is a
citation decision, not a workaround for the crash.

**2. Promotion has a queue but no drain.** Upstream's step ③ ("search existing pages for entities mentioned
in this source") is the trigger our flow lacked; adding ingest step 9 restored part of it, but both still
only see topics the *current* document names. Cross-document candidates survive only because the agent
reads the collection's previous `lint` output at the start of an ingest. That read is the drain. Blind
spots: `wiki-promotion.md`.

## Version note

Local install: `research/llm-wiki` **2.1.0**. Published upstream: **2.2.0**, which adds opt-in typed graph
mode — `relations:` frontmatter, multi-hop questions, and entity merges proposed (never applied) without
user approval. That is upstream's answer to renamed/misspelled entities. Ours is lighter and already
working: spell out the variants on the page, search every variant before writing. Do not switch modes for it.

## If the user asks to implement, in this order

Shipped already: **the drift guard on `add`** (was item 1) — `add_file` now
rewrites an existing page in place (row updated, chunks rewritten, `n_chunks`
refreshed) instead of colliding on `UNIQUE(collection, rel_path)`, so one edited
page no longer discards the rest of a batch. Rule 7ج still applies to *raw* files
(a re-issued file arrives under a new name); it no longer describes a code defect.

1. Orientation triad in `SKILL.md` — text only.
2. `log.md` heading format from the next entry onwards — text only, leave old entries alone.
3. Three lint warnings from `links`/`graph` (inbound orphan, ≥2 outbound, page size).
4. Batch-ingest protocol in `ingest-procedures.md` — text only.
5. `queries/` filing — needs lint + index changes; do last.
