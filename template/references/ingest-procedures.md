# جریان ingest / Ingest Procedures

> جزئیات کامل جریان ingest. در تناقض با `SKILL.md`، **`SKILL.md` برنده است**.
>
> Full ingest flow details. When in conflict with `SKILL.md`, **`SKILL.md` wins.**

## جریان کامل ingest (۱۰ مرحله)

Complete ingest flow (10 steps)

> مرجع رسمی همین جریان در ریپوی قالب `wiki/layer3/Ingest-Workflow.md` است. این جدول خلاصهٔ آن است؛ در اختلاف، آن صفحه برنده است.
> The canonical version of this flow is `wiki/layer3/Ingest-Workflow.md` in the template repo. This table summarises it; on conflict that page wins.

| # | اقدام / Action | دستور / Command |
|---|---|---|
| 1 | تشخیص موضوع / Identify topic | — |
| 2 | پیشنهاد + تأیید مجموعه / Propose + confirm collection | — |
| 3 | کپی به پوشهٔ درست `raw/` / Copy to correct `raw/` folder | `cp <file> /opt/data/documents/collections/<coll>/raw/<type>/` |
| 4 | ایندکس فایل خام / Index raw file | `python3 /opt/data/documents/doclib.py add <path> -c <coll>` |
| 5 | تأیید جستجو + خواندن تکه / Confirm search + read the chunk | `search "<کلیدواژه>"` سپس `show <file_id>` |
| 6 | ساخت صفحهٔ ویکی / Create wiki page | `wiki/sources/<short-english-name>.md` |
| 7 | ایندکس صفحهٔ ویکی / Index wiki page | `doclib.py add <wiki-page-path> -c <coll>` — **حیاتی** |
| 8 | لینک در `index.md` + `log.md` / Link in `index.md` + `log.md` | به صفحهٔ جدید لینک بده، وگرنه **یتیم** می‌شود |
| 9 | **ارتقا و به‌روزرسانی / Promote and update** — موضوعاتی که این سند بخشی اختصاصی به آن‌ها داده، و موضوعاتی که صفحه دارند و واقعیت تازه گرفته‌اند | بدون تأیید؛ صفحهٔ تازه در `wiki/entities/`/`wiki/concepts/` یا گسترش صفحهٔ موجود + `## منابع` با ≥۱ لینک صفحهٔ منبع |
| 10 | اجرای `lint` / Run `lint` | `doclib.py lint -c <coll>` — **صفر خطا** |

**گام ۹ را با خروجی `lint` نسنج.** فهرست کاندیدها فقط **شکل ظهور نام** را می‌بیند، نه اهمیتش: `[کاندید مفهوم]` = نام در **متن** ≥۲ سند منبع آمده (راه دوم ساخت `concepts/`، قاعدهٔ ۴)؛ `[نام تکراری، فهرست‌شده]` = نام فقط در **سلول جدول** تکرار شده (برای موجودیت هیچ ارزش ساخت ندارد). هیچ‌کدام دروازهٔ ساخت نیستند. سنجیدن گام ۹ با این فهرست = انجام‌ندادن گام ۹.
**Do not evaluate step 9 from `lint` output.** The candidate list sees only **how a name appears**, not how much it matters: `[کاندید مفهوم]` / *concept candidate* = the name occurs in the **prose** of 2+ source pages (rule 4's second route to a `concepts/` page); `[نام تکراری، فهرست‌شده]` / *repeated name, listed only* = found only in **table cells** (worth nothing for an entity page). Neither is the creation gate; judging step 9 by that list is not performing step 9.

**نوشتن «promote: هیچ» در `log.md` یک ادعاست، نه انجام کار.** تا وقتی هر سه آزمون (نام مشخص، واقعیت مشخص در سند، توان ۴۰ خط) جدا سنجیده نشده، این خط را ننویس. و اگر موضوعی صفحه داشت و واقعیت تازه گرفت، `updated:` هم در گزارش بیاید — نبودنش یعنی گام (ب) اجرا نشده.
**Writing "promote: none" in `log.md` is a claim, not the work.** Do not write it until all three tests (specific name, concrete facts, 40 lines) have been checked. And if an existing page gained facts, report `updated:` too — its absence means step (b) was skipped.

**مرحلهٔ ۷ تنها مرحله‌ای است که فراموش می‌شود.** صفحه روی دیسک هست و تمام‌شده به نظر می‌رسد، ولی تا ایندکس نشود `search` پیدایش نمی‌کند. `lint` هم هشدار نمی‌دهد — ساختار را چک می‌کند، نه قابل‌جستجو بودن را.

**Step 7 is the only one that gets forgotten.** The page exists on disk and looks finished, but until it is indexed `search` cannot find it. `lint` does not warn — it checks structure, not searchability.

**ترتیب ۴ و ۵ اهمیت ندارد.** `lint` هیچ مفهومی از ترتیب ندارد؛ هر دو ترتیب در آرشیو تازه تست شد و هر دو صفر ایراد داد. ادعای قبلی («برعکس شود lint می‌بیند») با تست رد شد — باگ واقعی فقط **جا افتادن** ایندکس صفحهٔ ویکی است، نه ترتیبش.

Steps 4 and 5 have **no required order**. `lint` has no notion of sequence; both orders were run on a fresh archive and both returned zero issues. The previous claim ("reversed order makes lint report it") was disproved by test. The real bug is **omitting** the wiki-page index, not the order.

## پیش‌نیاز قبل از مرحله ۱

Prerequisites before step 1

- موضوع تشخیص داده شد؟ / Topic identified?
- مجموعه **پیشنهاد** و **تأیید** شد؟ / Collection **proposed** and **approved**?
- اگر در دو مجموعه جا داشت → **بپرس** / If it fits two, **ask**
- **خروجی `lint` قبلی همین مجموعه را خواندی؟** کاندیدهای مفهومی آن صف گام ۹‌اند؛ بدون این خواندن هر پاس از صفر شروع می‌کند و کاندیدهای قدیمی هرگز ارتقا نمی‌یابند (sweep جداگانه وجود ندارد).
- **Did you read this collection's previous `lint` output?** Its concept candidates are step 9's queue; without that read every pass starts from zero salience and old candidates are never promoted (there is no separate sweep).

## PDF / DOCX / XLSX / PPTX / TXT / MD / CSV

| مورد / Item | مقدار / Value |
|---|---|
| موتورها / Engines | `pypdf`, `python-docx`, `openpyxl`, `python-pptx` |
| تکه‌بندی / Chunking | ۱۴۰۰ کاراکتر، ۲۰۰ همپوشانی، page-aware / 1400 chars, 200 overlap, page-aware |
| DOCX خراب / Corrupt DOCX | fallback به `_docx_raw_xml()` (zipfile + regex) |

```bash
python3 /opt/data/documents/doclib.py add "collections/<coll>/raw/files/doc.pdf" -c <coll>
```

## PDF اسکن‌شده (بدون لایهٔ متن) — Scanned PDF, No Text Layer

**نشانه:** خروجی `add` می‌گوید `0 تکه` و `n_chunks=0`. این خطا نیست — سند تصویری است.
**Signal:** `add` prints `0 تکه` / `n_chunks=0`. Not an error — the PDF is image-only.

۱. **OCR نصب نکن.** موتور OCR لازم نیست؛ خود مدل صفحه را می‌خواند.
۲. صفحه‌ها را به تصویر بده و بخوان. `pymupdf` در محیط اصلی نیست؛ یک‌بار محیطش را بساز:
   `PY="$(hermes pm environment pdf-pymupdf --requirement 'pymupdf>=1.26,<3' | tail -1)"`
   سپس هر صفحه را با `page.get_pixmap(dpi=…)` به JPEG بده. تصویر بزرگ‌تر از ~۱ مگابایت با `413` رد می‌شود → نوارهای باریک (مثلاً ستون ردیف، ستون مبلغ) جدا رندر کن.
۳. متن خوانده‌شده را در sidecar بنویس: `raw/files/<name>.md` (کنار همان PDF، نه در `raw/images/`).
۴. `doclib.py add` روی sidecar بزن — PDF خام صفر تکه می‌ماند و **تنها نسخهٔ قابل‌جستجو sidecar است**.
۵. صفحهٔ ویکی **هر دو** را ارجاع می‌دهد: `../../raw/files/<name>.pdf` و `../../raw/files/<name>.md`، و در صفحه می‌نویسد «اسکن بدون لایهٔ متن؛ رونویسی در sidecar».
۶. **هر عدد را با جمع کنترل کن** (قاعدهٔ ۳ و قواعد `COLLECTION.md`) — خواندن تصویری خطا می‌دهد؛ جمع ردیف‌ها در برابر جمع اعلامی تنها سنجهٔ قابل‌اعتماد است. اختلاف → عدد را دوباره از نوار همان ستون بخوان، نه از حافظه.

1. **Do not install OCR.** No OCR engine is needed; the model reads the page.
2. Render pages to images and read them. `pymupdf` is not in the base env; build it once:
   `PY="$(hermes pm environment pdf-pymupdf --requirement 'pymupdf>=1.26,<3' | tail -1)"`
   then `page.get_pixmap(dpi=…)` per page to JPEG. Images over ~1 MB are rejected with `413` → render narrow strips (row-number column, amount column) separately.
3. Write the reading to a sidecar: `raw/files/<name>.md` (beside the PDF, not in `raw/images/`).
4. `doclib.py add` the sidecar — the raw PDF stays at zero chunks; **the sidecar is the only searchable copy**.
5. The wiki page cites **both**: `../../raw/files/<name>.pdf` and `../../raw/files/<name>.md`, and states "scanned, no text layer; transcription in the sidecar".
6. **Check every figure by summing it** (rule 3 and the collection's own `COLLECTION.md` rules) — image reading errs; rows vs the stated total is the only trustworthy test. On a gap, re-read that column's strip, never the memory of it.
7. **Render the amount column as its own narrow strip and count its values.** Overlapping crops double-count the row sitting in the overlap: if the sum **exceeds** the stated total by exactly one row's value, that row was read twice, not lost. Compare the strip's value count with the number of item rows before trusting any transcription.
8. **Row numbers in scanned contract tables are often not contiguous** (a number missing where a row was deleted upstream, totals numbered after it). Do not "fix" the numbering and do not treat a gap as a dropped row — prove completeness by the sum, then record the gap in `## تناقض‌های داخلی`.
9. **Ask the vision model for the column only** ("فقط اعداد را بنویس، هیچ توضیحی نده"). Left to describe the page it returns long reasoning and may invent rows; a column-only prompt returns a clean list you can diff against the sum.

## عکس / اسکرین‌شات — Images / Screenshots

۱. **خود مدل عکس را می‌خواند** — بدون OCR لوکال، صفر نصب.  
۲. متن استخراج‌شده را در sidecar بنویس: `raw/images/<name>.md`.  
۳. `doclib.py add` روی همان `.md`.  
۴. صفحهٔ ویکی **هر دو** را ارجاع می‌دهد: `../../raw/images/<name>.jpg` و `../../raw/images/<name>.md`.  
۵. اگر جدول/ارقام دارد → ارقام فارسی را حفظ کن و فرم لاتین را هم در پرانتز بنویس: `۱۰ (10)`.

1. **The model reads the image directly** — no local OCR, zero install.  
2. Write extracted text to a sidecar: `raw/images/<name>.md`.  
3. `doclib.py add` on that `.md`.  
4. The wiki page cites **both**: `../../raw/images/<name>.jpg` and `../../raw/images/<name>.md`.  
5. Tables/numbers: keep Persian digits and add the Latin form in parentheses: `۱۰ (10)`.

## صدا / ویس (Groq Whisper) — Audio / Voice

```bash
KEY=$(grep -E '^GROQ_API_KEY=' /opt/data/.env | head -1 | cut -d= -f2- | tr -d '"')
curl -sS https://api.groq.com/openai/v1/audio/transcriptions \
  -H "Authorization: Bearer $KEY" \
  -A "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36" \
  -F "file=@<audio>" -F "model=whisper-large-v3" -F "language=fa" -F "response_format=json"
```

۱. رونویسی با `whisper-large-v3`، `language=fa`.  
۲. ذخیره در sidecar: `raw/audio/<name>.transcript.md`.  
۳. `doclib.py add` روی transcript.  
۴. **متن خام را به کاربر نشان بده** تا اصطلاحات تخصصی را تصحیح کند — قبل از ساخت صفحهٔ ویکی.  
۵. صفحهٔ ویکی به transcript ارجاع می‌دهد.

1. Transcribe with `whisper-large-v3`, `language=fa`.  
2. Save the sidecar: `raw/audio/<name>.transcript.md`.  
3. `doclib.py add` on the transcript.  
4. **Show the raw transcript to the user** for technical-term correction, before building the wiki page.  
5. The wiki page cites the transcript sidecar.

### پیت‌فال‌های Groq — Groq Pitfalls

| # | پیت‌فال / Pitfall |
|---|---|
| 1 | بدون `-A` مرورگر → `HTTP 403 error 1010` (Cloudflare) / No browser UA → `HTTP 403 error 1010` |
| 2 | سقف ~۲۵ مگابایت → `ffmpeg` به تکه‌های ۱۰ دقیقه، ۵ ثانیه همپوشانی / ~25 MB cap → split with `ffmpeg`, 10-min chunks, 5s overlap |
| 3 | `large-v3` برای فارسی بهتر از `large-v3-turbo` / `large-v3` beats turbo for Persian |
| 4 | پارامتر `prompt` را با اصطلاحات تخصصی پر کن / Fill the `prompt` param with domain terms |
| 5 | تشخیص «فرمان vs سؤال» از صدا ممکن نیست — نشانه‌های گفتاری + همیشه تأیید / Cannot tell command from question in audio — use speech markers + always confirm |

## لینک / بلاگ — Web / Blog Links

۱. `web_extract` — HTML را بگیر؛ تبلیغات/منو/فوتر را حذف کن (نمونه dev.to: خطوط بعد از `* * *` تبلیغ است).  
۲. ذخیره در `raw/web/YYYY-MM-DD-slug.md` با هدر YAML.  
۳. `doclib.py add` روی فایل خام.  
۴. ساخت صفحهٔ ویکی در `wiki/sources/<short-name>.md` — **زبان ویکی = زبان منبع**.  
۵. `doclib.py add` **روی صفحهٔ ویکی هم بزن** — وگرنه در جستجو پیدا نمی‌شود (باگ واقعی).  
۶. لینک در `wiki/index.md` + آپدیت `wiki/log.md`.  
۷. `lint`.

1. `web_extract` — fetch HTML, strip ads/nav/footer (dev.to: lines after `* * *` are ads).  
2. Save to `raw/web/YYYY-MM-DD-slug.md` with a YAML header.  
3. `doclib.py add` on the raw file.  
4. Create the wiki page at `wiki/sources/<short-name>.md` — **wiki language = source language**.  
5. `doclib.py add` **on the wiki page too** — otherwise it stays invisible to `search` (real bug).  
6. Link in `wiki/index.md` + update `wiki/log.md`.  
7. `lint`.

هدر YAML / YAML header:

```yaml
source: <URL>
title: <title>
author: <author>
published: <publish date>
retrieved: <today>
lang: <en/fa>
```

## پیت‌فال `index.md` — هر مجموعه قالب متفاوتی دارد

Pitfall: `index.md` format differs per collection

بعضی `wiki/index.md`ها **جدول** دارند و بعضی **فهرست بولت**. `_ur_index_ensure` هر دو را می‌شناسد.

Some `wiki/index.md` files are **tables**, others **bulleted lists**. `_ur_index_ensure` handles both.

| # | قاعده / Rule |
|---|---|
| 1 | ردیف موجودِ خودمان **جایگزین** شود نه تکرار / Replace our own row, never append a duplicate |
| 2 | شمارهٔ ردیف جدول از ردیف‌های **غیرخودمان** شمرده شود / Compute the row number from rows that are **not ours** |

**تست تکرارپذیری:** یک `ur-add` دوم بزن و مطمئن شو (a) قالب درست، (b) برچسب ردیف تغییر نکرده، (c) هنوز فقط یک ردیف وجود دارد.

**Repeatability test:** run a second `ur-add` and verify (a) format is correct, (b) row label unchanged, (c) still exactly one row.

## باگ‌های واقعی که رفع شده‌اند (برنگردان)

Real bugs already fixed (do not regress)

| # | باگ / Bug |
|---|---|
| 1 | صفحهٔ ویکی ایندکس نشده → مرحلهٔ ۷ الزامی / Wiki page not indexed → step 7 is mandatory |
| 2 | ارقام فارسی در ویکی جستجو نمی‌شوند → هر دو صورت را بنویس `۱۰ (10)` / Persian digits unsearchable → write both forms `۱۰ (10)` |
| 3 | DOCX خراب → `_docx_raw_xml()` / Corrupt DOCX → `_docx_raw_xml()` |
| 4 | Groq 403 بدون UA → `-A "Mozilla/5.0..."` الزامی / Groq 403 without UA → `-A` required |
| 5 | سقف ۲۵MB Groq → `ffmpeg` split / Groq 25 MB cap → `ffmpeg` split |
| 6 | PDF اسکن‌شده → `0 تکه`، بدون sidecar در جستجو نیست / Scanned PDF → `0 تکه`; invisible to search without a sidecar |

## لغو یک ingest / Undoing an ingest

کاربر گفت «این فایل را حذف کن تا از اول بفرستم» → شش جا باید برگردد، وگرنه نسخهٔ بعدی یا تکراری رد می‌شود یا صفحهٔ قدیمی در جستجو می‌ماند.
User says "delete this file so I can resend it" → six places must be reverted, or the resend is deduped away or the old page keeps answering searches.

۱. `doclib.py rm <id>` برای **هر سه** ردیف: فایل خام، sidecar، صفحهٔ ویکی.
۲. حذف فایل خام، sidecar، و صفحهٔ `wiki/sources/<slug>.md`.
۳. اگر در گام ۹ صفحهٔ `entities/`/`concepts/` ساخته شد، آن‌ها هم حذف شوند (و ردیف‌هایشان با `rm`).
۴. خط لینک از `wiki/index.md`.
۵. کل ورودی از `wiki/log.md` (از `---` قبل از عنوان تا انتهای همان ورودی).
۶. تأیید با شاهد: `search "<کلیدواژهٔ سند>"` باید خالی شود، `grep <slug> index.md` صفر، `select count(*) from files where rel_path like '%<slug>%'` صفر، و `lint` بدون خط یتیم.

**`rm` فقط ردیف ایندکس را می‌برد؛ فایل خام می‌ماند** — حذف فایل جداگانه است. بعد از حذف کامل، `sha256` قبلی در ایندکس نیست و ارسال دوبارهٔ همان فایل رد نمی‌شود.
**`rm` deletes only the index row; the raw file survives** — deleting files is a separate step. Once the row is gone the old `sha256` is no longer in the index, so resending the identical file is not deduped.

اگر نسخهٔ **اصلاح‌شده** است (نه همان فایل)، این مسیر غلط است — قاعدهٔ ۷ج: نام تازه `-v2`، نسخهٔ قبلی در `raw/` می‌ماند، صفحه بازنویسی می‌شود.
If the incoming file is a **corrected** version, this path is wrong — rule 7c: new `-v2` name, old version stays in `raw/`, page rewritten.

## پاک‌سازی آرتیفکت تست

Cleaning up test artifacts

بعد از تست با کتاب/فایل ساختگی، **سه جا** باید برگردد:

After testing with a fake book/file, **three places** must be reverted:

۱. فایل `raw/files/*`.  
۲. صفحهٔ `wiki/sources/*.md`.  
۳. **ردیف‌های `files` و `chunks` در `index.db`** (حذف دستی در SQLite).

1. The `raw/files/*` file.  
2. The `wiki/sources/*.md` page.  
3. The **`files` and `chunks` rows in `index.db`** (manual SQLite delete).

بعد `stats` بزن و با baseline مقایسه کن، و `lint` بزن تا خط یتیم نماند.

Then run `stats` and compare with the baseline, and `lint` so no orphan link remains.
