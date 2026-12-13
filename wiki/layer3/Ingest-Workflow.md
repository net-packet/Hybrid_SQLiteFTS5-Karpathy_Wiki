# Ingest workflow — the reference

**This is the only procedure.** Every other page that describes ingest defers to
this one; if something disagrees with this page, this page wins.

## The ten steps

| # | Step | Who does it |
|---|---|---|
| 1 | identify the topic | human or agent — **ask before assuming** |
| 2 | propose a collection, get confirmation | agent asks, user answers |
| 3 | place the file under `raw/` | `cp` — never edit it afterwards |
| 4 | `doclib.py add <raw path> -c <collection>` | one command |
| 5 | `doclib.py search` to confirm, `show` to read the chunk you will cite | two commands |
| 6 | write `wiki/sources/<slug>.md` with citations | human or agent |
| 7 | **`doclib.py add <wiki page> -c <collection>`** | one command — **do not skip** |
| 8 | register in `wiki/index.md` and `wiki/log.md` | two line edits |
| 9 | **promote and update** — topics this source treats as subjects; existing pages it adds facts to | write or extend pages — **no approval** |
| 10 | `doclib.py lint -c <collection>` | one command |

Step 7 is the one that gets forgotten. The page exists on disk and looks
finished, but until it is indexed `search` cannot find it — and `lint` does not
check searchability, only structure.

Step 1 has its own page: [Collections](Collections.md) lists what belongs in
each one. If no collection fits, **stop and ask** — do not create one on the fly.

## What each command prints

### Step 4 — `add` the raw file

```bash
export DOCLIB_ROOT=~/archive
python3 ~/archive/doclib.py add \
  ~/archive/collections/office-works/raw/files/contract-1405.pdf \
  -c office-works
```

```
✓ افزوده شد: contract-1405.pdf → 14 تکه (file_id=1)
```

`14 تکه` means the extractor found text. **`0` means it found none** — a scanned
PDF with no text layer. Do not install OCR; read the pages as images instead
(see the images section below).

If instead you see `قبلاً افزوده شده`, the `sha256` matched an existing row.
Nothing was duplicated — that is the dedupe working, not an error.

### Step 5 — confirm, then read

```bash
python3 ~/archive/doclib.py search "جریمه تاخیر"
```

```
2 نتیجه برای «جریمه تاخیر»:

[office-works/contract-1405.pdf — ص 3]
  ...در صورت تاخیر در پاسخ اضطراری، به ازای هر ساعت »تاخیر« ۰٫۵ درصد...
```

Note what the output carries: **which file**, **which page**, **the original
text**. That is the whole output contract.

Nothing back but step 4 succeeded? The FTS table did not receive the rows — see
[Err-FTS-Empty](../layer4/Err-FTS-Empty.md).

`search` gives you a snippet. To cite, you need the full chunk:

```bash
python3 ~/archive/doclib.py show 1
```

Prints every chunk of `file_id=1` with its page or index. **This is what you
quote from** — not the search snippet, which is truncated.

### Step 6 — write the page

`collections/office-works/wiki/sources/contract-1405.md`:

```markdown
# قرارداد نگهداشت ۱۴۰۵

**نوع:** قرارداد · **تاریخ:** ۱۴۰۵/۰۱/۰۱ · **منبع:** [contract-1405.pdf](../../raw/files/contract-1405.pdf)

## خلاصه
...

## اعداد کلیدی

| مورد | مقدار | ارجاع |
|---|---|---|
| مبلغ کل | ۴۸۰,۰۰۰,۰۰۰ ریال | ص ۱ |
| جریمه تاخیر | ۰٫۵٪ ماهانه، سقف ۱۰٪ | ص ۳ |

## نکات
...
```

Every number carries a page. **No page, no number** — that is the rule that makes
the wiki checkable six months later. The full shape, the four rules, and the
`concepts/` variant are in [Wiki-Page-Contract](Wiki-Page-Contract.md).

### Step 7 — index the wiki page too

```bash
python3 ~/archive/doclib.py add \
  ~/archive/collections/office-works/wiki/sources/contract-1405.md \
  -c office-works
```

The wiki is indexed as a source like any other file — `rel_path` becomes
`wiki/sources/contract-1405.md` instead of `files/contract-1405.pdf`.

**Without this the page is invisible to `search`.** This is not optional and it
is easy to forget, because the page already exists on disk and looks finished.
It is not finished until `search` can find it.

Verify — you should now get **two** hits, the PDF and the page:

```bash
python3 ~/archive/doclib.py search "قرارداد نگهداشت"
```

### Step 8 — register it

One row in `collections/office-works/wiki/index.md`:

```markdown
| 1 | [contract-1405](sources/contract-1405) | قرارداد | 2026-11-24 |
```

A page not listed here and not linked from anywhere else is an **orphan**, and
`lint` will say so. Read the existing `index.md` first — see
[the `index.md` trap](#the-indexmd-trap) below.

One line in `collections/office-works/wiki/log.md`:

```markdown
| 2026-11-24 | ingest | contract-1405.pdf → 14 chunks |
```

### Step 9 — promote and update

One document is enough to earn an entity or concept page — a real source is
rarely about a single thing. What decides is how the source *treats* the topic,
not how many sources mention it:

```
named, with numbers/terms, in its own section   →  entities/ or concepts/ page
named in passing, one cell, nothing behind it   →  sources/ page only
already has a page, new facts in this source    →  update that page
```

The three-part test: **a specific name**, **concrete facts in the source**
(numbers, dates, commitments, counterparties), and **enough substance for 40
lines in 2–5 real sections**. A topic that cannot fill a page stays a line in
the source page. Source count is not a creation condition — it only decides how
many source pages the `## منابع` block links (one is enough). Two rows in one
spreadsheet are still one source, which now just means one link.

The threshold is **not the same for both classes**, because the two fail in
different ways:

- **An entity** (company, organisation, contractor, unit, person) needs a
  dedicated section, a title, or the whole document. **Recurrence alone never
  creates one**: a name repeated in every monthly payment table does not earn a
  page a month.
- **A concept, model-numbered piece of equipment, standard or named process**
  has a second route: **2+ independent sources claim in their prose** — the name
  appears in their text, not merely in a table cell, footnote or list. This
  route exists only for this class, because these topics never take a heading
  and recurrence is the only evidence of importance they will ever produce.

The three-part test still applies on both routes; a dedicated section excuses
none of it.

Both halves run here, and both are silent:

- **(a) Create** for topics this source treats as subjects.
- **(b) Update** for topics that already have a page — add the new figure, date
  or clause to the right section and link the new source page. Contradicting
  figures are recorded side by side with source and date; nothing is silently
  overwritten.

**No approval step here.** That is deliberate: promotion adds no new facts — it
consolidates facts already cited in `sources/` — and it is reversible without
version control: `raw/` is immutable and the page is a derived view, so a wrong
page is deleted and re-derived from `sources/`. Review therefore happens after
the fact — read the page and its `## منابع` block — rather than before the
write. What holds the line instead is the three-part test, the citation
requirement, and rule 3.

Create the page, give it a `## منابع` block linking every source page it draws
on (one is enough), add a row in `index.md`, then index the directory
(directories are not restricted to `raw/`):

```bash
python3 ~/archive/doclib.py add ~/archive/collections/office-works/wiki/entities/
```

The page's shape is not free-form — [Wiki-Page-Contract](Wiki-Page-Contract.md)
holds the frame: five mandatory parts, `## منابع` linking **source pages**
(never raw files alone), `## نام‌ها و املای دیگر` as soon as the entity has more
than one name, and no frontmatter.

Before writing, search the existing pages for the name **and its spelling
variants** — one entity written two ways becomes two pages. A near page is
extended (rule 3), never duplicated.

Report one line: `promoted: khat-gozar, free-ride-traffic`. Review is post-hoc,
not pre-write.

Promotion happens **inside this ingest**; older candidates are picked up by the
next ingest of the same collection. There is no separate backfill sweep —
`lint` only lists what is still waiting.

### Step 10 — `lint`

```bash
python3 ~/archive/doclib.py lint -c office-works
```

Expect `✅ ایرادی در فایل‌های موجود پیدا نشد`. Seven checks run: broken links,
orphan pages, pages missing from `index.md`, citations to a raw file that does
not exist, pages with no citation at all, duplicate titles, and — as a
**warning only** — topics repeated across 2+ source pages that still have no
`entities/`/`concepts/` page (`[کاندید مفهوم]` for a concept, `[نام تکراری، فهرست‌شده]` for a
name seen only in tables). See [Wiki-Lint](Wiki-Lint.md).

That success line says "no problem in the files I looked at", not "nothing is
missing". The candidate warning is how the second half of that sentence gets
answered.

`lint` checks **structure, not searchability**. A page that was never `add`ed
passes lint and is still invisible to `search`.

Step 2 is not optional. A document in the wrong collection is worse than an
unindexed document, because it will be found in the wrong context later.

## Documents — PDF, DOCX, XLSX, PPTX, TXT, MD, CSV

```bash
cp file.pdf ~/archive/collections/office-works/raw/files/
python3 ~/archive/doclib.py add \
  ~/archive/collections/office-works/raw/files/file.pdf -c office-works
```

| Type | Extractor | `page` holds |
|---|---|---|
| PDF | `pypdf` | page number |
| DOCX | `python-docx` | `NULL` |
| XLSX | `openpyxl` | sheet index |
| PPTX | `python-pptx` | slide number |
| TXT / MD / CSV | plain read | `NULL` |

**Scanned PDF:** `pypdf` returns no text. `n_chunks` will be `0`. Do not install
an OCR engine — read the pages as images instead (next section).

## Images and screenshots

There is no local OCR. The model reads the image and the reading is stored as a
markdown sidecar beside it:

```
raw/images/screenshot-1405-08-20.png          the original
raw/images/screenshot-1405-08-20.md           what the model read
```

The sidecar starts with a `source:` header pointing at the image, then the
transcribed content. `doclib.py add` indexes the `.md`, not the `.png` — so the
image stays untouched and the text is searchable.

Why this way: OCR engines fail on Persian handwriting and on charts, and add a
heavy dependency. A vision model handles both, and the sidecar records exactly
what was read, which is auditable.

## Audio and voice

Groq Whisper, because it handles Persian well and is fast.

```bash
# 1. transcribe (the tool does this; the transcript lands beside the audio)
raw/audio/voice-1405-08-20.m4a
raw/audio/voice-1405-08-20.transcript.md

# 2. index the transcript
python3 ~/archive/doclib.py add \
  ~/archive/collections/office-works/raw/audio/voice-1405-08-20.transcript.md \
  -c office-works
```

**The 25 MB limit.** Groq rejects files over 25 MB. Split first:

```bash
ffmpeg -i long.m4a -f segment -segment_time 600 -c copy part-%03d.m4a
```

Then transcribe each part and concatenate in order. `setup.py` reports whether
`ffmpeg` is present for exactly this reason.

**The `403 error 1010` trap.** Groq returns this when the request carries a
user-agent it does not like, not when the key is wrong. Retrying with a plain
`curl` user-agent fixes it. See [Err-Groq-403](../layer4/Err-Groq-403.md).

## Web pages and blog posts

Seven steps. The header is the part people skip, and it is the part that makes
the page citable six months later.

### 1 — fetch and clean

Extract the article, then strip navigation, ads, and footers. Site-specific
noise to remove: on dev.to, every line after a `* * *` separator is an ad block.

### 2 — save to `raw/web/`

```
raw/web/YYYY-MM-DD-slug.md
```

### 3 — write the full header

```yaml
---
source: https://example.com/article
title: the actual article title
author: the actual author
published: the actual publish date
retrieved: 2026-11-24
lang: en          # or fa
---
```

All six fields. `source` is mandatory — it is the only record of where the text
came from, and **`lint` does not check it**, so an omission is silent and
permanent. The other five are what let you answer "who said this and when"
without re-fetching a page that may have changed or vanished.

### 4 — index the raw file

```bash
python3 ~/archive/doclib.py add \
  ~/archive/collections/office-works/raw/web/2026-11-24-example-article.md \
  -c office-works
```

### 5 — write the wiki page

`wiki/sources/<short-english-name>.md`. **The wiki page is written in the
language of the source** — a Persian article gets a Persian page, an English one
gets English. Do not translate; a translated citation cannot be checked against
the original by someone who reads only the original.

### 6 — index the wiki page too

```bash
python3 ~/archive/doclib.py add \
  ~/archive/collections/office-works/wiki/sources/example-article.md \
  -c office-works
```

Skipping this is the most common ingest mistake: the page exists, looks
finished, and `search` cannot find it.

### 7 — register, promote, and lint

One row in `wiki/index.md`, one in `wiki/log.md`, promote whatever this article
treats as subjects (step 9), then:

```bash
python3 ~/archive/doclib.py lint -c office-works
```

### Why the header is not optional

A web page is the only source type that can change or disappear after you saved
it. Without `retrieved` you cannot say whether you read this version or an
earlier one. Without `published` you cannot tell whether it predates the
contract it discusses.

## The `index.md` trap

Each collection's `wiki/index.md` has a **different column layout**. There is no
shared template. If you generate a row with the wrong number of columns, the
table renders broken and `lint` will not catch it.

Read the existing `index.md` before appending. Copy the header row, then add one
row with the same number of pipes.

## What never to do

| Never | Because |
|---|---|
| edit a file after it is in `raw/` | citations point at text that no longer exists |
| `add` a file from outside `collections/<name>/` | the CLI raises `ValueError: ... is not in the subpath of ...` — see [Err-Outside-Raw](../layer4/Err-Outside-Raw.md) |
| create a collection without asking | wrong-collection documents are worse than none |
| write a number in the wiki without a page reference | unverifiable |
| run `reindex` while another process is writing | SQLite single-writer, it will block |

## The whole thing, condensed

```bash
cp file.pdf ~/archive/collections/office-works/raw/files/
python3 ~/archive/doclib.py add ~/archive/collections/office-works/raw/files/file.pdf -c office-works
python3 ~/archive/doclib.py search "کلیدواژه"
python3 ~/archive/doclib.py show <file_id>          # read the chunk you will cite
# write wiki/sources/file.md
python3 ~/archive/doclib.py add ~/archive/collections/office-works/wiki/sources/file.md -c office-works
# update wiki/index.md and wiki/log.md
# promote/update the topics this source treats as subjects (step 9)
python3 ~/archive/doclib.py lint -c office-works
```

Ten steps, three of which are writing prose. The rest is one command each.

**The step everyone forgets is the second `add`.** A wiki page that is not
indexed cannot be found, and nothing warns you — `lint` checks structure, not
searchability.
