# `lint` — six errors, one warning

```bash
python3 doclib.py lint                      # every collection
python3 doclib.py lint -c office-works      # one
```

Output on a clean wiki:

```
ویکی: 12 صفحه در 1 مجموعه

✅ ایرادی در فایل‌های موجود پیدا نشد — یعنی «مشکلی در چیزهایی که نگاه کردم نبود»، نه «چیزی کم نیست».
```

## The seven checks

| # | Check | Flags |
|---|---|---|
| 1 | broken link | `[[target]]` or `[x](target)` where `target.md` does not exist |
| 2 | orphan page | no incoming link **and** not listed in `index.md` |
| 3 | missing from `index.md` | a page under `sources/`, `entities/`, `concepts/` not listed |
| 4 | missing source | a citation to `../raw/...` where the file does not exist |
| 5 | no citation | a `sources/` page containing no reference to `raw/` at all |
| 6 | duplicate title | two pages whose first `# ` heading is identical |
| 7 | **concept candidate** — *warning* (`[کاندید مفهوم]`) | a name appearing in the **prose** of 2+ `sources/` pages with no `entities/`/`concepts/` page — a standard, equipment model or named process (rule 4's second route to `concepts/`) |
| 7b | **repeated name, listed only** — *warning* (`[نام تکراری، فهرست‌شده]`) | a name found only in **table cells** across 2+ `sources/` pages — for an **entity** this is never a reason to create a page; a dedicated section is required |

Check 7 is deliberately not an error. It answers the question the other six
cannot: what is **missing**, rather than what is malformed. It never blocks
ingest, it is capped at 10 names per collection, and it is advisory only —
creating the page is a judgement call that belongs to ingest step 9.

## What lint cannot check

This is the important half.

| Not checked | Why it matters |
|---|---|
| whether a number is **correct** | lint sees a citation exists, not that page 3 says 480 |
| whether the citation points at the **right** page | `ص ۳` is a string |
| whether the prose is **true** | no tool can check that |
| whether `index.md` has the right column count | it is a markdown table, not parsed |
| whether the frontmatter `source:` is present on a web page | not in the schema |
| whether a repeated topic lives only in **prose** | check 7 reads table cells, not sentences |
| that «صنم» and «صنام» are the same entity | no spelling-variant merging; variants are a human note on the page |

Lint proves **structure**, not **truth**. A wiki can pass lint with every number
wrong. The only defence is the citation rule plus reading the source.

## Reading the output

```
[office-works] لینک شکسته: sources/contract → sources/contract-1405
```

Means: the page `sources/contract.md` links to `sources/contract-1405`, which
does not exist. Usually a rename that missed one link.

```
[office-works] صفحه یتیم: sources/budget-1405
```

Means: nothing links to it and it is not in `index.md`. Fix by adding a row to
`index.md` — or by deleting the page if it was a mistake.

```
[office-works] صفحه بی‌منبع: sources/notes-on-meeting
```

Means: the page cites nothing under `raw/`. Either add the citation or move the
content into a page that has one.

## Exit code

`0` always — `lint` is advisory, and a wiki that fails lint must still be
ingestable, otherwise the check gets bypassed. Watch the printed list, not `$?`.

A clean run means "no problems in the files that exist". It does **not** mean
nothing is missing; check 7 is the only part that looks for absence, and it
only sees names that appear in tables.

## The graph view

```bash
python3 doclib.py graph -c office-works
```

Prints in-degree and out-degree per page. A page with in-degree 0 is an orphan
by another name; a page with out-degree 0 is a leaf that cites nothing further.

```bash
python3 doclib.py links sources/contract-1405 -c office-works
```

Shows both directions for one page — useful before renaming it.
