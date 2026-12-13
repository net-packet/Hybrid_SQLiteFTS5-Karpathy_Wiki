# Answering "what does the system actually do?"

The user periodically asks for a read-only audit of this archive — "does the
system do X?", "where exactly is this enforced?" — and a plausible answer built
from `SCHEMA.md` prose is the failure mode. Docs state intent; only the code
states behaviour, and this archive has a wide gap between the two.

## The four labels

Tag every behaviour in the answer with exactly one of these. A bullet whose tag
is missing reads as "implemented" and then gets trusted.

- **In code** — name the function and line (`_promotion_candidates`,
  `doclib.py:804`).
- **Delegated to the agent** — a sentence in `SKILL.md` / `Ingest-Workflow.md`
  telling the model to do it, with nothing checking that it happened.
- **Model judgement** — no rule at all; the model decides. Say so plainly.
- **Undefined anywhere** — searched docs and code, found nothing. This is a
  real and useful answer: nothing defines the *difference* between an entity and
  a concept beyond the directory one-liners (`SCHEMA.md:25-26`), and there is no
  entity-page template.

## Probe, don't infer

The code writes to the live archive, so probe in a scratch root — `DOCLIB_ROOT`
redirects the whole database and collections tree:

```bash
SB=/tmp/sb; rm -rf $SB; mkdir -p $SB/collections/t/wiki/sources $SB/collections/t/raw/files
cd /opt/data/documents && DOCLIB_ROOT=$SB python3 doclib.py add $SB/collections/t/wiki/sources/p1.md -c t
# edit the page, add again, then search for the new text
```

This is how the `IntegrityError` on re-adding an edited page surfaced (see
`wiki-promotion.md`): reading `add_file` alone would not show that a directory
`add` commits **nothing** when one file inside it is stale.

To probe a *gate* rather than a single function — the page set our three-part
test produces versus what upstream's skill produces from the same documents —
use the A/B harness in `upstream-parity.md` with `scripts/ab-parity-sandbox.sh`.
And the stub above writes to `/tmp`; prefer `~/cache/scratch/` here.

## Claims that look enforced and are not

Check these before repeating the prose form of any of them:

- **The three-part test** — prose (`SCHEMA.md` rule 4: specific name, concrete
  facts in the source, substance for 40 lines). Nothing evaluates it. The one
  mechanical signal nearby is the *table-cell* count, and it feeds the lint
  warning only. A rule being prose is expected here; do not mistake the silence
  of the checker for evidence that the test was applied.
- **`## منابع` with ≥1 link** — unchecked; check 5 exempts `entities/` and
  `concepts/`, so a page with no citations passes lint. (≥2 became ≥1 when the
  source count stopped being a gate; the check still counts nothing.)
- **Re-indexing an edited page** — this one *is* mechanical now: `add_file`
  rewrites the row and its chunks in place. Verify it by re-adding an edited page
  and searching for the new text, not by reading the code.
- **"Extend, don't create"** — prose. The only mechanical guard is exact H1
  duplicate detection (`doclib.py:917-923`), which misses spelling variants.
- **"Older candidates are picked up next ingest"** — nothing implements the
  hand-off; `lint` (step 10) runs after promotion (step 9) and no step reads its
  output back.

When several of these land in one answer, close with the honest summary: the
system is not silent because everything is fine, it is silent because the checks
are narrow. Never present a passing `lint` as evidence of completeness.

## Reporting style for these audits

The user asks for findings only ("فقط گزارش بده", "فقط توضیح") and does not want
fix proposals riding along. Answer with findings, file:line evidence, the label,
and verification status — then stop.

For a *comparison* ask ("a scenario with N files, run it both ways, report what
landed in each wiki folder") the shape he wants is: the test corpus first, then
the full file list per method — one line per file with its line count, grouped by
folder — then the overlap, then what each side has that the other does not, then
cost, then the line confirming the live archive and repo are untouched. Report
the *file sets* as findings and label page-content quality as indicative, since
two different agents wrote the two sides. When a finding is a defect in something you
wrote yourself earlier, say so plainly instead of framing it as the system's
quirk.
