# Promoting topics into `entities/` and `concepts/`

Answer-from-inspection guide for two recurring questions: "where do concepts/entities
pages come from?" and "why are eligible topics still not promoted?". Neither is
obvious from the tree.

## The gate

A page in `entities/` or `concepts/` exists when the source devotes **a dedicated
section** to the topic — a block, table or row carrying numbers, dates, terms or
conditions — **or** the topic is the document's title / whole subject. **Source
count is not a creation condition**; two rows inside one spreadsheet are **one**
source, which now only means one link in `## منابع`.

The test has three parts, all required — a specific **name**, **concrete facts**
in the source (numbers, dates, commitments, counterparties), and **enough
substance for 40 lines in 2–5 real sections**. The depth part is the brake; it is
also the **weaker** test than it looks. A
source is central to a topic when it **devotes a dedicated section to it** (being
wholly about it, or carrying it in the title, are the strongest cases of the same
thing). A name that only shows up inside sentences, or as one row of a table, is
not central. The section test is the operative one: it is what makes a report with
one paragraph per contractor qualify that contractor — against **one** document,
not the corpus.

**Do not tighten "central" to "in the title".** That reading is what keeps both
directories empty: a 30-line report with a section per company names three eligible
entities and, read that way, promotes zero.

**No approval gate.** The model decides what these two directories contain;
nobody signs off before the file is written. The gate that used to sit here was
never part of the upstream pattern, and it is the wrong shape for this write:
promotion produces no new facts (it consolidates facts already cited in
`sources/`), and it is reversible without version control — `raw/` is immutable
and the page is a derived view, so a wrong page is deleted or rewritten and
re-derived from `sources/`; nothing is lost. What replaces approval is three
machine checks plus post-hoc review:

1. the threshold above;
2. a `## منابع` block linking the source pages the page draws on — **one is
   legitimate** when it qualified as central to a single source — with a citation
   per claim;
3. rule 3 — extend an existing page, never write a second one for the same topic.

Review is after the fact: read the page and its `## منابع` block. The risk this
leaves is not a *wrong* page but a *thin* page — which is what rules 1–3 are for.

- One source → a `sources/` page only.
- Empty `entities/`/`concepts/` dirs right after collection setup are the
  **correct** state, not neglect. Never pre-create pages "to fill in later".

## The gate has no trigger — this is why eligible topics sit unpromoted

A rule of the form "only create when X" is a **prohibition**: it states when you may
not build, never that anyone must test X. Nothing fires by itself.

Concretely, the Ingest Flow in `SKILL.md` was nine steps, every one scoped to **a
single document**, and it ends at `sources/`. No step re-reads earlier sources or
compares the new document against them. Eligibility has therefore only ever been
evaluated per-document, at the instant that document arrived — never re-evaluated.

Consequence: a topic that qualified weeks ago (by the section or title test) is still unpromoted
today, and stays that way until the user asks. Two source documents arriving days
apart each correctly see "1 source → no", and nothing ever revisits the pair.

**Rule: whenever a gate of the form "only when X" is added, add the workflow step
that evaluates X and reports the result.** A gate without a trigger is dead text —
the rule was never violated, which is exactly why nobody noticed.

**Half-fixed — and the missing half is the interesting one.** Ingest step 9 now
evaluates the threshold and promotes inside the same pass, but only over what
*that document* surfaced. It does not scan the corpus, and it is handed no list:
step 9 runs *before* step 10 (`lint`), so check 7 cannot feed it even in
principle. The queue drains only if the agent **reads the collection's previous
`lint` output at the start of the ingest**; otherwise every pass starts from zero
salience and old candidates wait indefinitely. `Ingest-Workflow.md` still promises
"older candidates are picked up by the next ingest" — nothing implements that
hand-off, so the promise holds only by this manual read.

The diagnosis stays because the shape recurs: any future "only when…" rule needs
its step in the same commit, **and** that step needs an input path that actually
reaches the things the rule is about. A detector that runs after its consumer is
decoration.

## `lint` detects a missing page only partially — know its blind spot

`lint` runs over **files that exist**. Enumerate what it actually emits instead of
trusting the schema prose (docs describe intent, code describes behaviour):

    grep -oE 'issues\.append\(\(coll, "[^"]+"' /opt/data/documents/doclib.py | sort -u

A linter over present files cannot, in general, report an absent file. Check 7
works around that by treating the *existing* pages as evidence of what is missing:

- it reads **table cells** from every `sources/` page (header rows skipped);
- normalises them (ZWNJ → space, ي/ی, ك/ک) and drops dates, pure numbers, unit
  tails and aggregate labels;
- counts how many distinct source **documents** each value appears in;
- reads a second channel — names marked **bold** in a page's prose — and checks the
  name really occurs outside the tables (`_prose_norm`); that is the only
  mechanical stand-in for rule 4's "claim in 2+ independent sources";
- splits the result by rule 4's page classes and prints both as warnings, capped at
  10 per collection: `[کاندید مفهوم]` when the name is claimed in the prose of 2+
  sources (the `concepts/` route), `[نام تکراری، فهرست‌شده]` when it only repeats
  inside table cells (an entity needs a dedicated section — never a reason to
  create). Latin names (`ISO 10816`, `VM-6320`) pass in the prose channel only;
  the table channel stays Persian-only, or every money column spawns a candidate.

Blind spots, and they are not small:

- **Plain prose is invisible.** Only a name marked **bold** inside the prose counts
  as a claim, and only once the page set holds 2+ source pages. A topic argued in
  paragraphs with no bold marker stays unreported, and a single-source collection
  can never produce a candidate at all — that silence reads as "clean" and is not.
- **Whole cell only.** The candidate must be the *entire* cell value. A topic
  living inside longer cells ("۶۰ آسانسور + ۱۲۶ پله برقی", "تکمیل پله برقی‌های
  خط ۱") across three documents stays invisible while being plainly eligible.
- **Spelling variants do not merge.** «صنم» and «صنام» stay two candidates — and
  the sharper failure is the quiet one: each variant has spread 1, so the topic is
  *hidden* rather than duplicated. Same for a contractor renamed between contracts
  («توسعه آسیا» → «توسعه و سرمایه‌گذاری آسه تک»): no string overlap at all.
  Normalise by hand, record the variants on the page, and search every variant
  before writing.
- **No dismissal state.** Warnings reprint on every run until a page exists. Treat
  the list as a queue to drain, never as a status indicator; a section that can
  never come back empty becomes wallpaper.

**Do not "just widen it" to full text.** A prose n-gram scan over the same five
office-works pages returned 49 phrases repeated across ≥3 documents — every one of
them a section heading («منابع Sources», «مرتبط Related», «جمع اعلامی») — plus 183
at exactly 2. Widening needs semantic filtering, not a bigger regex; the table
bound is a deliberate trade of recall for a list that stays credible.

When `lint` prints its clean line, the correct reading is "no problem among the
files I looked at" plus "no tabulated topic waiting" — never "nothing is missing".
Never cite `lint` as proof the wiki is complete.

Validate the check before trusting it: run it against a collection where the
answer is already known and confirm it returns exactly those names — no more, no
fewer. When it was installed it returned precisely the four contractors repeated
across the 1404 and 1405 payment reports, and nothing for the single-source
collections.

## Threshold: what upstream actually does when it runs

Upstream's written gate is "**≥2 independent sources OR central to one source**",
word for word. Our `SCHEMA.md` rule 4 **no longer carries the count**: it was
removed as a creation condition after the measurement below and replaced by the
three-part test (specific name · concrete facts in the source · substance for 40
lines in 2–5 real sections). The count was never the operative rule anyway; the
**reading** of "central" was.

Measured, not inferred: the upstream skill was run verbatim on one 30-line report
with a dedicated section per contractor. It produced **7 pages** — three
`entities/`, three `concepts/`, one `comparisons/` — and its own summary called
**every one** of them "central to one source". Single-source pages are thus normal
upstream, marked `confidence: medium` rather than withheld. Upstream's own lint
agrees: it flags pages citing *only one* source as candidates for corroboration,
which presupposes such pages exist.

So the gate that matters in practice is **"does the source say enough about it"**,
not "how many documents mention it". The count survives only as a fact worth
stating on the page ("بر پایهٔ ۲ سند"), and the brake against sprawl is the depth
test: a topic that cannot fill ~40 lines from 2–5 real sections stays a row in its
`sources/` page. Neither is a creation gate.

**Why the sentence carries a count at all — three jobs, and only one of them fires here.** Upstream's count is (1) a noise filter: a name met once in passing is rarely worth a page, and repetition across independent documents is the cheapest checkable proxy for notability; (2) an escape hatch for the document that *is* about the topic — the `OR central` arm was there from the start, which is the author conceding the count alone is wrong; (3) a ceiling on the agent's output per ingest, so one long PDF cannot spawn dozens of pages. Job 1 is what a small corpus wants, and the section/depth test does it better — it is checkable at write time instead of waiting for a second document. Job 2 is the arm that actually fires. Job 3 is the one being dropped: a deliberate trade, not an oversight — the brake becomes per-topic depth (~40 lines from 2–5 real sections), with no aggregate ceiling. If an aggregate brake is wanted, log the number of pages a pass promoted.

**Never propose a numeric creation cap** ("at most N new pages per ingest"). Upstream has none, and its text says the opposite: one source can legitimately touch 5–15 wiki pages, called normal and desired; its single approval gate fires when an ingest would mass-update **10+ existing** pages — churn on pages that exist, not creation. A home-made cap is a new number with no precedent, and this user checks a new number against the official skill. Answer a sprawl worry with measurements instead: count the source pages' H2/H3 headings and separate named topics from structural ones (`## محتوا`, `### جمع‌بندی`, `### ردیف‌ها`) — most headings are structural, which is why six documents are a 4–8-page corpus, not a 33-page one. If a hard brake is still demanded, the honest options are the depth test as written or logging the per-pass promote count for review — not a new gate, and never a filter that re-closes what the section test opened (a topic argued in prose, or carried as a table cell repeated across documents).

The design is asymmetric on purpose: **too few pages raises no error at all, too many costs money.** Upstream therefore leans toward under-creation, which is why an empty `entities/` looks like a clean state rather than a fault. Before removing a threshold of this shape — here or in another rule — name the loss you are accepting: a threshold quietly carries a budget rule as well as a relevance rule.

**Ported thresholds arrive in pieces — capture every line, not just the create line.** Upstream's page-thresholds block is **five** lines, and each has its own standing here — "do we respect that block?" is answered per line, never yes/no:

1. *Create* when 2+ sources **or** central to one → **rewritten; the count arm half restored.** "Central" is now structural (a dedicated section / title / whole document) and the raw count was dropped — then brought back **for concepts only** and redefined as a *claim in the prose of 2+ sources*, because a standard or equipment model never takes a heading and recurrence is the only evidence it will ever produce. Entities keep the strict structural test: table recurrence alone never creates one. Implemented in rule 4, mirrored in lint check 7.
2. *Add to the existing page* when a source covers something already there → **step 9(b)**. It was missing, which is why a page froze at the numbers of its first source while the missing line read as installed.
3. *Do not create* for passing mentions, minor details, or things outside the domain → **two arms of three**: passing mentions and thin detail are caught by the name/facts/depth test; "outside the domain" has no sentence in rule 4 — domain lives at collection level (`COLLECTION.md` in/out-of-scope plus `collection-scope.md`), so it holds *in effect* (an off-subject document never enters the collection) but is unwritten as a page rule.
4. *Split* a page past ~200 lines → **text only**: the length rule carries the same number (40–120 recommended, >200 → split and link), but nothing measures page length; it is one of the three upstream checks not yet installed (`upstream-parity.md`, lint-depth row).
5. *Archive* a superseded page into `_archive/` → **skipped by design**, not an oversight: this user wants retired things purged, not parked (`_archive/` row in the verdict table).

A partially ported rule is worse than an absent one because it looks done — so walk the block line by line before reporting it as respected, and check the verdict table before importing a line that may already have been ruled on.

**State of the repo:** the wording above is fixed. `SCHEMA.md` rule 4 now writes
the three-part test with no source count; `## منابع` needs **≥1** source-page link
(as many as the sources that actually discuss the topic); step 9 runs both halves
(create and update) and reports `promoted:` and `updated:`; `doclib.py add`
rewrites an edited page in place. The narrower sentence is gone — do not fall back
to it, and if you meet it in an older copy of the schema, say which reading you
used.

**Method for the next disagreement about upstream behaviour:** throwaway wiki
under `cache/scratch/`, one synthetic document in `raw/`, `/opt/data/skills/research/llm-wiki/SKILL.md`
handed to a subagent with instructions to follow it verbatim and ingest that file,
then count what it wrote. Reading the prose alone produced the wrong answer twice;
one three-minute run settled it. Never answer "upstream would / would not" from
the text alone.

## Ordering: upstream updates concept pages *during* ingest

Upstream, ingest writes the source summary **and** updates the entity/concept pages
it touches in the same pass — one source can legitimately touch a dozen pages.
Here, ingest used to terminate at `sources/` with promotion as a separate, later
act; step 9 folds it back in, but scoped to the one document being ingested — and
it now covers both halves: **(a) create** for topics this source treats as
subjects, **(b) update** for topics that already have a page and gain facts from
this source (add the figure, link the new source page, overwrite nothing
silently). The update half needed the index fix below; without it, an updated
page could not be re-indexed, so the new fact was unfindable and the write was
effectively lost.

**Empty directories are not evidence that nothing qualifies.** In `office-works`
eight topics had already crossed the threshold — four short table cells repeated
across the 1404/1405 payment reports, plus «آسانسور و پله برقی» (four documents,
and in a title), «آسه تک» (three), and «یارانه» (two) — while both directories sat
empty. Read an empty `entities/` as "step 9 has not been run against this
collection yet", never as "the corpus has nothing eligible". The second reading is
the comfortable one and it is wrong.

## Don't promote early — the wiki layer has a break-even point

Field reports on the upstream pattern put break-even around a couple of dozen
sources within one collection: below that, answering from the wiki costs about as
much as reading the sources directly and the layer saves nothing; above it, token
cost drops sharply. This user's collections sit well below that.

The break-even number is **context for the user, never a reason to defer a page
that already qualifies.** Once a topic passes the section test in the pass you are
running, write the page: "the mechanism exists" is not an answer to "when will
these pages actually get written?". Use the number only to explain why the wiki
layer is still small, and never to postpone a qualified page.

## "Archive it" is an execution request — a read-only constraint does not suspend step 9

A turn that arrives as "آرشیوش کن / archive this" asks for the work to be done. A
"فقط گزارش بده / just report, change nothing" from an earlier question in the same
conversation applies to **that** question; it does not license skipping promotion
in the ingest that follows. When both appear close together the temptation is to
stay conservative and write a summary instead of a page — that is the failure, and
it leaves no trace except one false line in `log.md`.

Corollary: never write "promote: none / آستانه برآورده نشد" until **both** branches
were tested separately. Judged only by `lint`'s list, the "central to the title"
branch is invisible, so the sentence is true about the list and false about the
rule. And when a topic does qualify, build the page in that same pass — "the
mechanism exists now" is not an answer to "when will these pages be written?".

## No command creates them — they are authored by hand

`doclib.py`'s complete subcommand set is: `add`, `search`, `list`, `show`,
`rm`, `reindex`, `stats`, `collections`, `links`, `lint`, `graph`, `ur-*`,
`note-*`. **There is no `concept-new` or `entity-new`.** Grep it before claiming
otherwise. `doclib.py` touches those two paths only to *read* them (see lint,
below).

To create one:

1. Write `collections/<c>/wiki/concepts/<slug>.md` (or `entities/<slug>.md`).
2. Give it a `## منابع` block linking the **source pages** it draws on (≥1; 2+ is
   common but never a condition).
3. Add a row for it in the collection's `wiki/index.md`.
4. Index it: `doclib.py add collections/<c>/wiki/entities/` — `add` accepts a
   **directory**, and directories are **not** restricted to `raw/`.

**Slug is English kebab-case even when the content is Persian** — follow the
SCHEMA's own examples (`entities/pars-steel.md`, `concepts/delay-penalty.md`).
The Persian title goes in the H1, never the filename.

**The page has no shape contract — do not improvise one per page.** The contract
in `SCHEMA.md` is written for `sources/` (`## خلاصه` / `## محتوا` / `## منابع` /
`## مرتبط`); copying it onto an entity or concept page yields an empty `## محتوا`,
because the real content there is typed tables of already-cited facts. Proposed
layout, canonical-name/variant rules, and the upstream comparison →
`references/entity-pages.md`.

**When a comparison against upstream is what was asked for, report and stop.** A
audit turn ("چه تفاوتی دارد / مقایسه کن، فقط گزارش") ends with a proposal and an
explicit request for approval; editing `SCHEMA.md`, adding lint checks, or
reshaping `index.md` before the user answers is the failure mode. Diagnosis worth
reusing: with step 9 in place the remaining gap is **structure and maintenance**
(no page contract, no `updated`/`confidence`, no alias-merge check, no incoming-
link check), not the trigger — say that plainly instead of re-litigating the
gate.

## Re-indexing an existing page: rewritten in place (the old failure is fixed)

The old shape: `add` decided "already indexed" by `sha256` alone, while `files`
carried `UNIQUE(collection, rel_path)` with no `ON CONFLICT` arm. A second `add`
of a page whose text had changed could neither match (hash differs) nor insert
(same path) → `IntegrityError: UNIQUE constraint failed: files.collection,
files.rel_path`. Worse, `add` on a **directory** aborted mid-loop and committed
nothing, so a batch containing one edited page added **none** of the new ones —
and `search` kept returning the page's old text, quietly undercutting "search the
spelling variants before writing".

`doclib.py add_file` now handles three cases explicitly:

- new file → `INSERT` + chunks;
- same `sha256`, different `rel_path` (page moved) → `UPDATE name, rel_path`;
- **same `rel_path`, different `sha256` (page edited) → `UPDATE` the row and
  rewrite its chunks** (`DELETE` the old chunks, re-`INSERT`, refresh `n_chunks`).

No duplicate `INSERT`, so one edited page no longer poisons the whole batch, and
the FTS triggers keep `search` in step. Verified on a copy: an edited page
re-indexed under its **existing** `file_id`, a new page indexed alongside it, the
new text found by `search`, and a second run reporting "already present" for both
(idempotent). The manual `rm` dance is no longer needed; keep it only as a
fallback for a copy of `doclib.py` that predates the fix.

## What `lint` enforces (and what it exempts)

- Every page under `sources/`, `entities/`, `concepts/` must be linked from
  `index.md`, or lint reports it as not-in-index.
- `entities/` and `concepts/` are **exempt** from the "page has no `raw/`
  reference" rule — a concept page legitimately cites other wiki pages rather
  than raw files. `sources/` pages are **not** exempt and still need a raw link.
- Orphan pages (no incoming links and not in the index) are flagged too.
- The `## منابع` block's link count is **not** machine-checked: no code
  counts those links, and check 5 exempts these two directories entirely, so a
  promoted page citing nothing still passes lint. The count is a writing rule,
  not a guarantee.
- **There is no entity ID.** Identity is the slug plus the H1; duplicate
  detection is exact H1 string equality, so «صنم»/«صنام» are two unrelated pages
  to the checker. `search` matches FTS5 prefix-AND with folding for
  ي/ك/أ/إ/آ/ة/ى and ZWNJ only — no fuzzy match, no synonyms, no alias table.
  Record the variants inside the page and search each one by hand.

## Finding promotion candidates

- Grep the existing `sources/` pages for proper nouns and terms that recur
  across **≥2** source files — the only signal `lint` can compute. Overlap is one
  way to qualify, **not** the test: a topic named in one section of one document
  is eligible too, and no grep sees it. No new data is needed either way; a topic
  may already qualify and simply not have been promoted yet — so read the section
  headings of every source page before concluding there is nothing.
- Watch for **spelling variants of one entity** across documents; normalize them
  into a single entity page and record the variants.
- A newly arriving document **can** create pages on its own — anything it gives a
  dedicated section qualifies. What it more often does is *update* pages already
  there (which is why a page frozen at the numbers of its first source is a
  symptom of a missing update step, not of a missing threshold). Neither happens
  by itself; step 9 is the only trigger, and it only sees the document in hand.
- **Create the page without asking** — that is the policy now (`SCHEMA.md`
  rule 4). Search for the name and its spelling variants first; extend a near
  page rather than writing a second one; report one line
  (`promoted: <slug>, <slug>`). Review is reading the page and its `## منابع`
  block — **not `git show`: the archive is not a git repo**, only
  `/opt/data/work/repo` is versioned.
- **Before writing "it is reversible because X", confirm X exists.** "The wiki
  is under git, one `git revert` away" got written into three documents while
  `git -C /opt/data/documents rev-parse` would have said "not a repository".
  Reversibility here rests on immutable `raw/` plus pages being derived views —
  a version-control claim is a *different* argument and must be checked first.
- This exemption covers `entities/` and `concepts/` **only**. Creating a
  collection, editing `SCHEMA.md`, deleting a file, or installing anything still
  stops and asks — those are one-way.
