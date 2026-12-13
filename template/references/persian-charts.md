# Charts for the user's reports (matplotlib + Persian)

How to build the charts that go into a presentation, for this user, from this archive. The chart rules in `dual-path-query.md` still hold (raw Persian strings, Vazirmatn, Persian digits, unit on the axis); this file is the runnable form plus the traps that cost time.

## Working setup

matplotlib is a **user** install: `PYTHONPATH=/opt/data/home/.local/lib/python3.14/site-packages`. A bare `import matplotlib` from the hermes venv fails, and `python3 -m ensurepip` fails too because the venv is not writable — that is not a reason to build charts with PIL by hand. Use the PYTHONPATH form.

Font lives at `/opt/data/documents/fonts/Vazirmatn-Regular.ttf` and is loaded with `fm.fontManager.addfont()`; no system install needed. Downloading it needs `curl -L` (the repo redirects).

Keep the generator script at `/opt/data/work/scripts/make_charts*.py`, write PNGs to `/opt/data/documents/reports/`, `dpi=160` and a 13-inch wide figure so the labels survive Telegram's downscale.

```bash
cd /opt/data/work/scripts && \
  PYTHONPATH=/opt/data/home/.local/lib/python3.14/site-packages python3 make_charts.py
```

Verify Persian direction before sending: compare an mpl render against a PIL render (PIL has raqm, it is the reference) and require `corr(mpl, pil) > corr(mpl, pil[::-1])` on several labels. The asymmetric-glyph ink test is not reliable for every word — on a word where the tall glyph does not dominate, it fails while the correlation test passes on the same chart's labels; trust the correlation test.

## Layout rules for presentation charts

- One idea per figure. Cost vs revenue, cost-per-unit vs price, coverage share, volume + growth as two stacked panels, inflation indices — not one dense multi-axis chart.
- **Pin `set_ylim` explicitly** whenever you annotate percentages or mean lines. Autoscale puts a `y=0` annotation outside the axes and it silently disappears; the bug is invisible in code review.
- Percentages sit above the bar as `offset points` annotations, not inside the bar.
- A reference line (mean, 100%) needs a label placed in axes coordinates (`transform=ax.transAxes`) or at a data point; a bare `axhline` reads as noise.
- Source line in small grey text at `ax.text(0.995, 0.02, ..., transform=ax.transAxes, ha='right')`, naming the exact columns — every number must be traceable to a column.
- Persian digits everywhere (`str.maketrans("0123456789", "۰۱۲۳۴۵۶۷۸۹")`), including tick labels, annotations and the y-axis formatter.
- Log scale for anything spanning two orders of magnitude (indices from 100 to 7000); format the ticks as plain Persian integers so the log axis is not cryptic.
- Label the annotated points only at the meaningful years (first, peak, latest), not on every marker — full coverage turns the chart into a table.

## Parse the numbers from the wiki page, then reconcile

Read the wiki page, not the raw xlsx (see `dual-path-query.md`). Before charting, assert the extracted series against the page's own stated totals:

- `sum(opex)` must reproduce the page's multi-year total.
- `opex/trips` must reproduce the page's cost-per-unit column; `revenue/trips` the price column.
- If a derived column does not reproduce from the two base columns, stop — that is a different definition, not rounding.

A trend chart built on numbers that do not reconcile is worse than no chart, because it survives review.

## What the user expects in the reply

- State which path answered (Path 1 / Path 2) and the source page.
- Headline finding in one or two sentences, then split the series into **named periods** with the breakpoints labelled — the user presents this, so the narrative structure matters as much as the numbers.
- Report constant-price (deflated) figures alongside nominal whenever costs span years with high inflation; a nominal-only trend overstates growth. Deflate by the document's own cost-per-unit series rather than inventing an external CPI.
- Flag any source column that is a simple derivation of another (a "government share" that is literally `cost/3`) and tell the user not to build a conclusion on it.
- Flag definitional mismatches between two source documents (same quantity, different totals) rather than silently picking one.
- Send the PNGs as `MEDIA:/absolute/path.png` lines with a one-line bilingual caption each, and keep the generator script path in the reply so the charts can be rebuilt.
