# SCHEMA — قواعد آرشیو اسناد / Archive Constitution

این فایل «قانون اساسی» آرشیو است. هر سشن جدیدی که با آرشیو کار می‌کند باید اول این را بخواند.
This file is the archive constitution. Every new session working with the archive must read this first.

## ساختار / Structure

```
documents/
├── SCHEMA.md                       همین فایل / This file
├── index.db                        SQLite — index جستجو (خودکار ساخته می‌شود) / Search index (auto-created)
├── doclib.py                       اسکریپت استخراج/ایندکس/جستجو / Extract/index/search script
├── doclib.single-collection.py.bak نسخه قدیمی (استفاده نمی‌شود) / Old version (unused)
└── collections/<name>/
    ├── COLLECTION.md               موضوع این مجموعه، چه چیزی داخلش می‌شود / Collection scope
    ├── raw/                        منبع حقیقت — هرگز تغییر نمی‌کند / Source of truth — never modified
    │   ├── files/                  PDF, DOCX, XLSX, PPTX, TXT, MD, CSV
    │   ├── web/                    نسخه markdown بلاگ‌پست‌ها / Blog posts as markdown
    │   ├── audio/                  فایل صوتی اصلی + رونویسی / Original audio + transcript
    │   └── images/                 عکس اصلی + متنی که مدل خوانده / Original image + model reading
    └── wiki/
        ├── index.md                فهرست همه منابع این مجموعه / All sources index
        ├── log.md                  تاریخچه عملیات (چه چیزی کِی اضافه شد) / Operation history
        ├── sources/                یک صفحه per منبع / One page per source
        ├── entities/               افراد، سازمان‌ها، تجهیزات (فقط وقتی لازم شد) / People, orgs, equipment (only when needed)
        └── concepts/               مفاهیم، اصطلاحات (فقط وقتی لازم شد) / Concepts, terms (only when needed)
```

## سه لایه / Three Layers

1. **`raw/`** — فایل اصلی، دست‌نخورده. مرجع نهایی. **هرگز ویرایش یا حذف نمی‌شود.**
   **Original files, untouched. Source of truth. Never edited or deleted.**
2. **`index.db`** — متن استخراج‌شده، تکه‌تکه‌شده، برای جستجوی سریع نقطه‌ای.
   **Extracted, chunked text for fast point queries.**
3. **`wiki/`** — صفحات markdown که *من* نوشتم. نقشه و تحلیل، نه کپی خام.
   **Markdown pages I write. Map & analysis, not raw copy.**

## قواعد سخت / Hard Rules

### ۱. اصل فایل تغییر نمی‌کند / Raw Immutable
هرگز محتوای `raw/` را ویرایش نکن. اگر منبع جدیدی نسخه بهتری داشت، فایل جدید با نام جدید اضافه می‌شود.
Never edit `raw/` content. If a new source has a better version, add as new file with new name.

**تنها استثنا / Only exception:** فایل‌های `raw/files/User-Reading-*.md` — منبع زنده، فقط append. جزئیات در بخش «منبع در حال مطالعه».
**Only exception:** `raw/files/User-Reading-*.md` — living source, append-only. See "Living Source" section.

### ۲. هر عدد و ادعای عددی باید ارجاع داشته باشد / Every Number Must Be Cited
در صفحات `wiki/`، هر عدد باید به منبع و جای مشخصش اشاره کند:
In `wiki/` pages, every number must cite source + location:
`بودجه ۴۵ میلیارد ریال (`raw/files/contract.pdf`، ص ۳)`

بدون ارجاع، عدد نوشته نمی‌شود.
No citation = no number written.

### ۳. Extend, don't create
قبل از ساختن صفحه جدید در `wiki/`، جستجو کن آیا صفحه‌ای درباره همان موضوع هست. اگر هست، **همان را گسترش بده**، نه اینکه صفحه دوم بسازی.
Before creating a new `wiki/` page, search if one exists for that topic. If yes, **extend it**, don't create a second page.

### ۴. ویکی حداقلی / Minimal Wiki
`sources/` همیشه ساخته می‌شود (یک صفحه per منبع).
`sources/` always created (one page per source).

`entities/` و `concepts/` وقتی ساخته می‌شوند که سند به موضوع **بخشی اختصاصی** داده باشد — بخش، جدول یا ردیفی با عدد، تاریخ، تعهد یا شرط — **یا** موضوع در **عنوان** سند باشد، **یا** سند تمام‌وکمال دربارهٔ آن باشد. **تعداد منابع، شرط ساخت نیست.**
A topic page is created when the source devotes **a dedicated section** to the topic — a block, table or row carrying numbers, dates, terms or conditions — **or** the topic is in the **title**, **or** the document is **wholly about** it. **The number of sources is not a creation condition.**

**آزمون سه‌جزئی / Three-part test — هر سه لازم:**
۱. **نام مشخص** دارد: اسم خاص، سازمان، تجهیز مدل‌دار، فرایند نام‌برده، شاخص. «تأخیرات» نه؛ «جریمهٔ تأخیر موضوع ۲۳ الحاقیه» آره.
۲. **سند درباره‌اش واقعیت مشخص دارد** — عدد، تاریخ، تعهد، طرف قرارداد، شرط — نه فقط نام در یک ردیف خالی.
۳. **۴۰ خط با ۲ تا ۵ بخش واقعی می‌شود.** اگر نمی‌شود، یک خط در صفحهٔ منبع می‌ماند و صفحه نمی‌گیرد. این تنها ترمز تورم است و بیشترین کار را می‌کند.
1. **A specific name** — proper noun, organisation, model number, named process or index. "Delays" no; "late-penalty clause 23" yes.
2. **The source holds concrete facts about it** — numbers, dates, commitments, counterparties — not just a name in a cell.
3. **It filled 40 lines in 2–5 real sections.** If not, it stays a line in the source page. This is the anti-sprawl brake and it does most of the work.

**آستانه بر حسب نوع صفحه / Threshold by page type:**
- **موجودیت** (شرکت، سازمان، پیمانکار، واحد، شخص): فقط بخش اختصاصی/عنوان/تمامیت سند. **تکرار نام، صفحه نمی‌سازد** — نامی که در جدول صورت‌پرداخت هر ماه تکرار شود، به‌ازای هر ماه یک صفحه نمی‌گیرد.
- **مفهوم، تجهیز مدل‌دار، استاندارد، فرایند نام‌برده:** دو راه دارد — (الف) بخش اختصاصی (مانند بالا)، **یا** (ب) **≥۲ سند مستقل درباره‌اش حکم دارند**: نامش در متن آن دو سند آمده باشد، نه فقط در سلول جدول، پانویس یا فهرست. راه (ب) فقط برای این دسته هست، چون هیچ‌وقت تیتر نمی‌گیرند و تکرار تنها شاهد اهمیتشان است.
- آزمون سه‌جزئی در هر دو حالت برجاست؛ بخش اختصاصی چیزی از آن کم نمی‌کند.

An **entity** (company, organisation, contractor, unit, person) needs a dedicated section / title / whole-document treatment — **recurrence alone never creates one**: a name repeated in every monthly payment table does not earn a page a month. A **concept, model-numbered piece of equipment, standard or named process** has two routes: (a) a dedicated section, or (b) **≥2 independent sources make a claim about it** — the name appears in their prose, not merely in a table cell, footnote or list. Route (b) exists only for this class, because they never take a heading and recurrence is the only evidence of importance. The three-part test still applies to both.

**بدون تأیید قبلی / No prior approval:** ساخت و به‌روزرسانی این دو پوشه **بدون تأیید کاربر** انجام می‌شود؛ محتوا را مدل تعیین می‌کند. جای دروازهٔ تأیید را سه چیز می‌گیرد: (۱) آزمون سه‌جزئی بالا، (۲) بلوک `## منابع` با ≥۱ لینک صفحهٔ منبع و استناد هر ادعا، (۳) قاعدهٔ ۳ — گسترش بده، نساز. بازبینی **پس‌ازواقع** است: خود صفحه و بلوک `## منابع`اش را بخوان؛ غلط بود، پاکش کن یا بازنویسی کن — `raw/` تغییرناپذیر و صفحه فقط نمای مشتق‌شده از `sources/` است، پس چیزی از دست نمی‌رود. «قابل برگشت» یعنی همین، نه وجود git.
Creating and updating these two directories happens **without user approval**; the model decides the content. Three things replace the approval gate: (1) the three-part test above, (2) a `## منابع` block with ≥1 source-page link and a citation per claim, (3) rule 3 — extend, don't create. Review is **post-hoc**: read the page and its `## منابع` block; if it is wrong, delete or rewrite it. `raw/` is immutable and the page is only a derived view of `sources/`, so nothing is lost — that is what reversible means here, and it does not depend on version control.

**زمان ارتقا / When it happens:** ارتقا در گام ۹ همین ingest رخ می‌دهد. کاندیدهای قدیمی در ingest بعدی همان مجموعه ارتقا می‌یابند — sweep جداگانه و backfill خودکار وجود ندارد؛ `lint` فقط فهرستشان را نشان می‌دهد.

### ۵. زبان / Language Rules
- زبان محتوای `wiki/` = زبان منبع اصلی (فارسی→فارسی، انگلیسی→انگلیسی) / Wiki content language = source language (fa→fa, en→en)
- متن دوزبانه → فارسی با اصطلاحات فنی به انگلیسی در پرانتز / Mixed → Persian with English terms in parentheses
- **نام فایل‌های ویکی همیشه انگلیسی و کوتاه** (مثلاً `steel-plant-contract.md`) / Wiki filenames always English short
- **زبان پاسخ = زبان سؤال** / **Response language = question language**: سؤال فارسی → جواب فارسی، English question → English answer
- پرسش ترکیبی دوزبانه → زبان غالب / Mixed query → dominant language

### ۶. آپلود بدون تأیید ممنوع / No Upload Without Confirmation
هیچ فایلی بدون اینکه اول موضوعش تشخیص داده شود، مجموعه‌اش پیشنهاد شود و کاربر تأیید کند، اضافه نمی‌شود.
No file added without: detect topic → propose collection → get user confirmation.

### ۷. منبع پیش از آرشیو / Source Before Archive

هیچ جمله یا نقلی آرشیو نمی‌شود تا وقتی **نوع منبعش** روشن شود. نوع منبع را کاربر می‌گوید.
**تشخیص «منبع از قبل هست یا نه» وظیفهٔ دستیار است، نه کاربر.**
No text is archived before its **source type** is stated. The user states the source type.
**Detecting whether the source already exists is the assistant's job, not the user's.**

| کاربر می‌گوید منبعش… | نوع | مسیر |
|---|---|---|
| کتاب | `user-reading` | `raw/files/User-Reading-<slug>.md` |
| صفحهٔ وب | `web` | `raw/web/<date>-<slug>.md` |
| فایل (PDF/DOCX/XLSX/…) | `pdf`/`docx`/… | `raw/files/<نام اصلی>` |
| ویس | `audio` | `raw/audio/<slug>.transcript.md` |
| عکس | `image` | `raw/images/<slug>.md` |
| یادداشت خود کاربر | `user-note` | `raw/files/User-Note-<slug>.md` |

**هیچ فایل یادداشتی از پیش ساخته نمی‌شود.** / **No note file is ever pre-created.**

## قرارداد صفحه ویکی / Wiki Page Contract

هر صفحه در `wiki/sources/` **باید** این ساختار را داشته باشد. `lint` نبودش را گزارش می‌دهد.
Every page in `wiki/sources/` **must** have this structure. `lint` reports missing sections.

```markdown
# عنوان فارسی / Persian Title

> یک خط توضیح — این خط در `index.md` و `collections` استفاده می‌شود.
> One-line description — used in `index.md` and `collections`.

## خلاصه / Summary
دو تا پنج خط: این سند چیست، طرفین/موضوع، بازه زمانی، مهم‌ترین عددها.
2–5 lines: what is this doc, parties/topic, date range, key numbers.

## محتوا / Content
جزئیات ساختاریافته. جدول برای اعداد. هر عدد با ارجاع.
Structured details. Tables for numbers. Every number cited.

## منابع / Sources
- [نام فایل](../../raw/files/contract.pdf) — ص ۳، ۷
- [عکس بودجه](../../raw/images/2026-11-20-budget.md)

## مرتبط / Related
- [پارس فولاد](../entities/pars-steel.md)
- [تأخیر و جریمه](../concepts/delay-penalty.md)
```

### قواعد لینک‌دهی / Linking Rules

- **مسیر نسبی از محل فایل.** صفحه در `wiki/sources/` است → `../entities/x.md` و `../../raw/files/y.pdf`.
  **Relative paths from file location.** Page in `wiki/sources/` → `../entities/x.md` and `../../raw/files/y.pdf`.
- **بخش `مرتبط` اجباری نیست** اگر واقعاً چیزی مرتبط نیست — ولی اگر هست و ننویسی، صفحه یتیم می‌شود و `lint` می‌گیردش.
  **`## Related` not mandatory** if truly nothing related — but if related pages exist and you don't list them, page becomes orphan and `lint` catches it.
- **صفحه بدون `## منابع` = صفحه بی‌منبع.** `lint` علامت می‌زند. فقط `index.md`، `log.md`، `entities/` و `concepts/` معاف‌اند.
  **Page without `## Sources` = no-sources page.** `lint` flags it. Only `index.md`, `log.md`, `entities/`, `concepts/` exempt.

### قرارداد صفحهٔ موضوعی — `entities/` و `concepts/` / Topic Page Contract

قرارداد بالا برای `sources/` است. این دو پوشه **چارچوب ثابت، بدنهٔ آزاد** دارند: پنج بخش اجباری، بقیه به موضوع بستگی دارد.
The contract above governs `sources/`. These two directories use **a fixed frame and a free body**: five mandatory parts, the rest depends on the topic.

**چارچوب اجباری / Mandatory frame (both types):**

```markdown
# نام کانونیک یا عنوان مفهوم        ← برای entity: رسمی‌ترین شکل نام، نه شکل کوتاه
> یک خط توضیح                        ← همین خط در index.md می‌آید

## خلاصه / Summary                   ← ۳ تا ۶ خط: چیست/کیست، چرا مهم است، مهم‌ترین عددها

(بدنه — ۲ تا ۵ بخش با نام موضوعی)

## منابع / Sources                   ← ≥۱ لینک صفحهٔ منبع
## مرتبط / Related                   ← ≥۱ لینک
```

**۱. `## منابع` باید به صفحهٔ منبع لینک بدهد، نه فقط به فایل خام.** مسیر از محل فایل: `../sources/<slug>.md`. لینک به `../../raw/...` مجاز است ولی **جای صفحهٔ منبع را نمی‌گیرد** — صفحهٔ موضوعی از صفحات منبع ساخته می‌شود، نه از خام؛ زنجیرهٔ استناد باید نشکند. تعداد لینک از تعداد منبع پیروی می‌کند، نه از یک آستانه: یک سند → یک لینک، دو سند → دو لینک.
**`## Sources` must link source pages, not only raw files.** A raw link is allowed but does not substitute: a topic page is built from source pages, so the citation chain stays unbroken. The link count follows the source count, not a threshold: one source → one link, two sources → two links.

**۲. بدنه آزاد است، ولی نه بی‌شکل.** ۲ تا ۵ بخش با نام موضوعی (نه `## محتوا`). برای entity معمولاً: جدول واقعیت‌های تاریخ‌دار، روابط، سابقه. برای concept معمولاً: تعریف، ساختار/اجزا، قواعد.
**The body is free but not shapeless.** 2–5 topic-named sections (never `## محتوا`). Entity: a dated facts table, relationships, history. Concept: definition, structure, rules.

**۳. `## وضعیت دانش / State of Knowledge` — در صفحات مفهومی توصیه می‌شود.** سه چیز: چه می‌دانیم، چه نمی‌دانیم، کجا محل اختلاف است. بدون این بخش، صفحه خودش را کامل‌تر از واقع نشان می‌دهد.
**Recommended on concept pages.** What we know, what we do not, and where the sources disagree. Without it a page reads as more complete than it is.

**۴. `## نام‌ها و املای دیگر / Variants` — در entity اجباری اگر بیش از یک شکل نام دارد.** شکل کوتاه، نام رسمی کامل، املای غلط رایج، نام قدیمی شرکت، و یک جمله که بگوید تطبیق از کجا آمده (تطابق تعداد ناوگان؟ تصریح سند؟). دلیل: شناسهٔ یکتا وجود ندارد و جستجو شکل‌ها را merge نمی‌کند؛ هر شکل باید جدا جستجو شود.
**Mandatory on an entity page with more than one surface form** — short form, full legal name, common misspelling, former name — plus one sentence saying what the match rests on. There is no entity ID and search does not merge variants: each form must be searched separately.

**۵. بدون frontmatter.** فراداده در `index.db` (فایل، صفحه، تکه) و `log.md` (چه کِی، چرا) است. YAML روی صفحه مصرف‌کننده ندارد — نوشتنش تزئین است، نه سنجه.
**No frontmatter.** Metadata lives in `index.db` and `log.md`; YAML on the page has no consumer here and would be decoration, not a check.

**قواعد ساخت / Creation rules**

- **slug انگلیسی kebab-case؛ عنوان فارسی در H1.** نام فایل هرگز فارسی نیست (`entities/asatec.md`، `concepts/elevator-escalator-overhaul.md`).
  **English kebab-case slug; the Persian title lives in the H1.** Never a Persian filename.
- **یک صفحه per موضوع.** صفحهٔ دوم برای همان موضوع ممنوع — قاعدهٔ ۳.
  **One page per topic.** A second page for the same topic is forbidden — rule 3.
- **بدون صفحهٔ منبع ساخته نمی‌شود.** اگر صفحه‌ای هست که هیچ صفحهٔ منبعی پشتش نیست، حداقل یکی از دو صفحه کم است.
  **No topic page without source pages** — if one exists with no source page behind it, a source page is missing.
- **`index.md`:** ردیف زیر `## موضوعات` با لینک نسبی (`entities/x.md` یا `concepts/x.md`)، بعد از ساخت — وگرنه یتیم است و `lint` می‌گیردش.
  **`index.md`:** a row under `## موضوعات` with a relative link, added at creation — otherwise it is an orphan and `lint` flags it.
- **ایندکس:** `doclib.py add collections/<c>/wiki/entities/` — `add` پوشه را می‌پذیرد.
  **Index it:** `add` accepts a directory.
- **طول:** ۴۰ تا ۱۲۰ خط. بیش از ۲۰۰ خط → بشکن به صفحهٔ تخصصی و لینک بده.
  **Length:** 40–120 lines; over 200 → split into a dedicated page with a link.
- **بازبینی پس‌ازواقع = خواندن خود صفحه و بلوک `## منابع`اش.** نه `git show` — آرشیو ریپو نیست.
  **Post-hoc review = reading the page and its `## منابع` block.** Not `git show` — the archive is not a repo.

### ساختار `index.md` / `index.md` Structure

`index.md` **باید** به همه صفحات `sources/` لینک بدهد. این تنها راهی است که یک صفحه از «یتیم» بودن نجات پیدا می‌کند:
`index.md` **must** link all `sources/` pages. This is the only way a page escapes orphan status:

```markdown
# فهرست منابع — <نام مجموعه> / Sources Index — <Collection Name>

> توضیح مجموعه / Collection description

## منابع / Sources
- [عنوان فارسی](sources/short-english-name.md) — نوع، تاریخ / Type, Date

## موضوعات / Topics
- [پارس فولاد](entities/pars-steel.md)
```

## سه عملیات ویکی / Three Wiki Operations

| عملیات / Op | چه کسی / Who | ابزار / Tools |
|---|---|---|
| **Ingest** | من + `add` / Me + `add` | تشخیص موضوع → تأیید → کپی به `raw/` → `doclib.py add` (فایل خام) → نوشتن صفحه ویکی → **`doclib.py add` (صفحه ویکی)** → آپدیت `index.md` و `log.md` |
| **Query** | من + `search`/`links` / Me + `search`/`links` | زیر را ببین / See below |
| **Lint** | `doclib.py lint` + من / `doclib.py lint` + Me | ساختاری با اسکریپت، محتوایی با خواندن / Structural via script, content via reading |

### Query — دو مسیر / Query — Two Paths

1. **نقطه‌ای / Point Query** («بودجه چقدر بود؟»، «جریمه چند درصد؟») → `doclib.py search` → جواب + نام فایل + صفحه.
2. **ترکیبی/تحلیلی / Analytical Query** («روند سه ساله»، «مقایسه کن»، «تناقضی هست؟») → این مسیر / This path:
   1. `wiki/index.md` را بخوان / Read `wiki/index.md`
   2. صفحه(های) مرتبط را پیدا کن / Find relevant page(s)
   3. `doclib.py links <page> -c <coll>` بزن تا صفحات مرتبط بعدی را ببینی / Run to see next linked pages
   4. آن صفحات را بخوان و ترکیب کن / Read & combine those pages
3. **مسیر ۱ جواب نداد** → برو مسیر ۲. **مسیر ۲ کافی نبود** → `search` بزن.
   **Path 1 fails** → go Path 2. **Path 2 insufficient** → `search`.
4. **در پاسخ بگو از کدام مسیر جواب دادی** و همه منابع را ذکر کن.
   **In answer, state which path you used** and cite all sources.

**قاعده:** سؤال تحلیلی هرگز مستقیم به SQLite نمی‌رود. ویکی نقطه شروع است، نه آخرین راه‌حل.
**Rule:** Analytical query never goes direct to SQLite. Wiki is the starting point, not the last resort.

**زبان پاسخ = زبان سؤال / Response language = question language**

### Lint — دو لایه / Lint — Two Layers

**لایه ساختاری (اسکریپت) / Structural (Script):** لینک شکسته (broken links)، صفحه یتیم (orphan page)، منبع گم‌شده (missing source)، صفحه بی‌منبع (no sources)، عنوان تکراری (duplicate title)، صفحه‌ای که در `index.md` نیست (not in index).

**لایه محتوایی (من، نه اسکریپت) / Content Layer (Me, Not Script):**

> هر بار که منبع جدیدی مربوط به صفحه‌ای موجود است، **قبل از نوشتن**، عددهای صفحه موجود را با منبع جدید مقایسه کن. اگر اختلاف بود، **به کاربر گزارش بده** — هیچ‌وقت ساکت از روی عدد قدیمی رد نشو. تصمیم با کاربر است، نه من.
> Every time a new source relates to an existing page, **before writing**, compare existing page numbers with new source. If discrepancy, **report to user** — never silently overwrite old numbers. User decides, not me.

کهنگی هم همین‌طور: اگر منبعی که صفحه بر آن بنا شده عوض شد، صفحه باید بازخوانی شود.
Staleness same: if source a page was built on changed, page must be re-read.

## نوع منبع (`source_type`) / Source Types

| نوع / Type | مسیر / Path | نحوه پردازش / Processing |
|---|---|---|
| `pdf` | `raw/files/` | pypdf، صفحه‌به‌صفحه / Page by page |
| `docx` | `raw/files/` | python-docx، پاراگراف + جدول / Paragraphs + tables |
| `xlsx` | `raw/files/` | openpyxl، شیت‌به‌شیت با `\|` / Sheet by sheet with `\|` |
| `pptx` | `raw/files/` | python-pptx، اسلاید‌به‌اسلاید / Slide by slide |
| `text` | `raw/files/` یا `raw/web/` | مستقیم / Direct |
| `image` | `raw/images/` | **مدل خودش می‌خواند** — صفر نصب / **Model reads directly** — zero install |
| `audio` | `raw/audio/` | Groq Whisper large-v3 (STT) |
| `user-reading` | `raw/files/User-Reading-<slug>.md` | **منبع زنده** — append-only، هر نقل‌قول یک تکه / **Living source** — append-only, one chunk per quote |
| `user-note` | `raw/files/User-Note-<slug>.md` | **یادداشت شخصی** — append-only، یک دفتر به ازای هر مجموعه، بدون نویسنده/صفحه، با تاریخ / **Personal note** — append-only, one notebook per collection, no author/page, dated |

## منبع در حال مطالعه (`user-reading`) / Living Source

**یکی از دو استثنای قاعده «raw تغییرناپذیر»** (دیگری `user-note`). / **One of the two exceptions to raw immutability** (the other is `user-note`).

فایلی که نامش با `User-Reading-` شروع می‌شود، بعد از ساخت فقط با **افزودن** تغییر می‌کند.
A file whose name starts with `User-Reading-` changes after creation only by **appending**.

### چه زمانی / When

کاربر می‌گوید «کتاب X را شروع کردم» و مشخصات می‌دهد. **هیچ فایلی بدون تأیید صریح ساخته نمی‌شود.**
User says "I started book X" and gives details. **No file is created without explicit confirmation.**

### جریان / Flow

1. تشخیص موضوع → پیشنهاد مجموعه / Detect topic → propose collection
2. `doclib.py ur-list` و `search` → کتاب قبلاً هست؟ / Check if book already exists
3. پر کردن جاهای خالی با سؤال از کاربر (فقط فیلدهای لازم) / Fill gaps by asking (only needed fields)
4. **پیش‌نمایش** (عنوان، نویسنده، سال، ناشر، زبان، مجموعه، نام فایل، مسیرها) → تأیید / **Preview** → confirmation
5. `doclib.py ur-new` → ساخت فایل خام + صفحه ویکی + ثبت در `index.md`
6. هر نقل‌قول بعدی: `doclib.py ur-add` (بدون پیش‌نمایش مجدد) / Each later quote: `ur-add` (no re-preview)

### نام‌گذاری / Naming

```
raw/files/User-Reading-<english-slug>.md
wiki/sources/user-reading-<english-slug>.md
```

- **slug انگلیسی** — عنوان کتاب (فارسی یا انگلیسی) در frontmatter می‌آید، نه در نام فایل
- **slug انگلیسی** — book title goes in frontmatter, never in filename

### frontmatter اجباری / Required Frontmatter

```yaml
source_type: user-reading
mutable: append-only
book_title: <عنوان اصلی>
author: <نویسنده>
year: <سال چاپ>
publisher: <ناشر>
edition: <چاپ>
isbn: <ISBN>
lang: fa | en
page_ref_basis: <مبنای شماره صفحه>
collection: <نام مجموعه>
started: <YYYY-MM-DD>
```

`source_type: user-reading` منبع حقیقت است، نه نام فایل. اگر فایل تغییر نام دهد، رفتار append-only حفظ می‌شود.
`source_type: user-reading` is the source of truth, not the filename. Renaming preserves append-only behavior.

### ساختار بدنه / Body Structure

```markdown
## q001 — ص ۴۷
> متن دقیق جمله

**موضوع:** نگهداشت پیشگیرانه
**یادداشت:** (اختیاری)
**افزوده:** 2026-11-22
```

### مجاز و ممنوع / Allowed vs Forbidden

| عمل / Action | مجاز / Allowed |
|---|---|
| افزودن `q-NNN` جدید / Add new `q-NNN` | ✅ |
| اصلاح غلط تایپی در `q-NNN` / Fix typo in existing | ✅ با `**اصلاح:** <تاریخ>` |
| افزودن فیلد خالی frontmatter / Add empty field | ✅ |
| حذف نقل‌قول / Delete quote | ❌ — `**لغو:** دلیل` بنویس |
| تغییر فیلد موجود frontmatter / Modify existing field | ❌ |
| شماره‌گذاری مجدد `q-NNN` / Renumber | ❌ — شناسه ثابت است |

`q-NNN` **شناسه ثبات است، نه ترتیب**. ترتیب افزودن و ترتیب صفحه جدا نگه داشته می‌شوند.
`q-NNN` is a **stability ID, not ordering**. Insertion order and page order tracked separately.

### صفحه ویکی / Wiki Page

یک صفحه per کتاب، خودکار بازتولید می‌شود. سه بخش:
One page per book, auto-regenerated. Three sections:

1. **نمای ۱ — به ترتیب افزودن** / In reading order
2. **نمای ۲ — به ترتیب صفحه** / By page
3. **موضوعات پوشش‌داده‌شده** / Topics covered

هیچ `entities/` یا `concepts/` برای کتاب ساخته نمی‌شود مگر موضوعی در چند منبع تکرار شود.
No `entities/` or `concepts/` for a book unless a topic repeats across sources.

### ایندکس / Indexing

هر نقل‌قول **یک تکه جدا** در `index.db` است، با شماره صفحه. جستجوی نقطه‌ای مستقیماً نقل‌قول را با ارجاع برمی‌گرداند:
Each quote is **one separate chunk** in `index.db`, with its page number. Point query returns the quote with citation:

```
[کتاب X · نویسنده · ص ۴۷ · q001] متن جمله | موضوع: نگهداشت پیشگیرانه
```

### دستورها / Commands

```bash
python3 doclib.py ur-new <slug> --title "<عنوان>" -a "<نویسنده>" -y <سال> -c <collection>
python3 doclib.py ur-add <slug> -p <صفحه> -q "<متن>" [-t "<موضوع>"] [-n "<یادداشت>"] -c <collection>
python3 doclib.py ur-list
```

## یادداشت شخصی (`user-note`) / Personal Note

**دومین استثنا بر قاعدهٔ «raw تغییرناپذیر».** / **The second exception to raw immutability.**

**فرق با `user-reading`:** آن یکی نقل‌قول از کتاب با ارجاع صفحه است؛ این یکی جملهٔ خود کاربر — بدون نویسنده، بدون صفحه، با تاریخ.
**Difference from `user-reading`:** that one is a book quote with a page reference; this one is the user's own sentence — no author, no page, dated.

### چه زمانی / When

کاربر می‌گوید «منبع این جمله یادداشت خودم است». **هیچ فایلی بدون تأیید صریح ساخته نمی‌شود.**
User says the sentence's source is their own note. **No file is created without explicit confirmation.**

### جایگاه / Placement

**`user-note` یک نوع منبع است، نه یک مجموعه.** در هر سه مجموعه می‌نشیند — یادداشت نگهداشت در `maintenance-learning`، اداری در `office-works`، AI در `ai-learning`. تشخیص مجموعه با دستیار است؛ فقط اگر از جمله معلوم نبود می‌پرسد.
**`user-note` is a source type, not a collection.** It lives in any collection — maintenance notes in `maintenance-learning`, office notes in `office-works`, AI notes in `ai-learning`. The assistant picks the collection; it asks only when the sentence does not decide it.

**یک دفتر به ازای هر مجموعه** — همهٔ یادداشت‌های شخصی یک مجموعه در یک فایل.
**One notebook per collection** — all of a collection's personal notes in one file.

### نام‌گذاری / Naming

```
raw/files/User-Note-<english-slug>.md
wiki/sources/user-note-<english-slug>.md
```

### frontmatter اجباری / Required Frontmatter

```yaml
source_type: user-note
mutable: append-only
title: <عنوان دفتر>
lang: fa | en
collection: <نام مجموعه>
started: <YYYY-MM-DD>
```

بدون `author`، بدون `page_ref_basis`. / No `author`, no `page_ref_basis`.

### ساختار بدنه / Body Structure

```markdown
## q001 — 2026-12-07
> متن یادداشت

**موضوع:** (اختیاری)
**یادداشت:** (اختیاری)
**افزوده:** 2026-12-07
```

**صفحه ندارد — تاریخ جایش را می‌گیرد.** `q-NNN` همچنان شناسهٔ ثبات است.
**No page — a date takes its place.** `q-NNN` remains the stability ID.

### مجاز و ممنوع / Allowed vs Forbidden

| عمل / Action | مجاز / Allowed |
|---|---|
| افزودن `q-NNN` جدید / Add new `q-NNN` | ✅ |
| اصلاح غلط تایپی / Fix typo | ✅ با `**اصلاح:** <تاریخ>` |
| حذف یادداشت / Delete note | ❌ — `**لغو:** دلیل` بنویس |
| تغییر فیلد موجود frontmatter / Modify existing field | ❌ |
| شماره‌گذاری مجدد / Renumber | ❌ |

### صفحه ویکی / Wiki Page

یک صفحه per دفتر، خودکار بازتولید می‌شود. دو بخش: **نمای ۱ — به ترتیب افزودن**، **موضوعات پوشش‌داده‌شده**. (نمای «به ترتیب صفحه» وجود ندارد — یادداشت صفحه ندارد.)
One page per notebook, auto-regenerated. Two sections: **in order added**, **topics covered**. (No "by page" view — notes have no pages.)

### دستورها / Commands

```bash
python3 doclib.py note-new <slug> --title "<عنوان دفتر>" [--lang fa] -c <collection>
python3 doclib.py note-add <slug> -q "<متن یادداشت>" [-t "<موضوع>"] [-n "<یادداشت>"] -c <collection>
python3 doclib.py note-list
```

## فایل‌های مرتبط در `raw/` / Sidecar Files in `raw/`

هر فایل غیرمتنی یک فایل `.md` همراه دارد:
Every non-text file has a companion `.md`:

- `raw/images/2026-11-20-budget-table.jpg` ← عکس اصلی / Original image
- `raw/images/2026-11-20-budget-table.md` ← متن استخراج‌شده توسط مدل / Model-extracted text

- `raw/audio/2026-11-20-meeting.ogg` ← صدا / Audio
- `raw/audio/2026-11-20-meeting.transcript.md` ← رونویسی Groq / Groq transcript

فایل `.md` همراه هم در `index.db` ایندکس می‌شود (چون `.md` یعنی `text`).
Sidecar `.md` also indexed in `index.db` (since `.md` = `text`).

**صفحات `wiki/` هم باید ایندکس شوند.** پس از نوشتن صفحه در `wiki/sources/`، اجرا کن:
**`wiki/` pages must also be indexed.** After writing page in `wiki/sources/`, run:

```bash
python3 $DOCLIB_ROOT/doclib.py add "wiki/sources/name.md" -c <collection>
```

بدون این، صفحه ویکی نوشته شده در جستجو پیدا نمی‌شود (فایل خام می‌شود، تحلیل نمی‌شود).
Without this, written wiki page invisible to search (raw file indexed, analysis not).

## دستورهای اسکریپت / Script Commands

در نسخهٔ قابل حمل دستورها `$DOCLIB_ROOT/doclib.py` هستند: یک‌بار `export DOCLIB_ROOT=~/archive` (یا ریشهٔ خودت) بزن و همان دستورها کار می‌کنند؛ `setup.py` این خط را پایان نصب چاپ می‌کند.
In the portable copy these commands read `$DOCLIB_ROOT/doclib.py`: `export DOCLIB_ROOT=~/archive` once per shell (or your own root) and they work as written; `setup.py` prints that line when an install finishes.

```bash
python3 $DOCLIB_ROOT/doclib.py collections
python3 $DOCLIB_ROOT/doclib.py add <file> -c <collection>
python3 $DOCLIB_ROOT/doclib.py search "کوئری" -c <collection>
python3 $DOCLIB_ROOT/doclib.py search "کوئری"          # همه مجموعه‌ها / All collections
python3 $DOCLIB_ROOT/doclib.py list [-c <collection>]
python3 $DOCLIB_ROOT/doclib.py stats
python3 $DOCLIB_ROOT/doclib.py show <file_id>
python3 $DOCLIB_ROOT/doclib.py rm <file_id>
python3 $DOCLIB_ROOT/doclib.py reindex [-c <collection>]

# لایه ویکی / Wiki Layer
python3 $DOCLIB_ROOT/doclib.py links sources/name -c <collection>   # لینک ورودی/خروجی / In/out links
python3 $DOCLIB_ROOT/doclib.py lint [-c <collection>]               # بازبینی سلامت / Health check
python3 $DOCLIB_ROOT/doclib.py graph [-c <collection>]              # نقشه لینک‌ها / Link map

# منبع در حال مطالعه / Living Source
python3 $DOCLIB_ROOT/doclib.py ur-new <slug> --title "<عنوان>" -a "<نویسنده>" -y <سال> -c <collection>
python3 $DOCLIB_ROOT/doclib.py ur-add <slug> -p <صفحه> -q "<متن>" [-t "<موضوع>"] [-n "<یادداشت>"] -c <collection>
python3 $DOCLIB_ROOT/doclib.py ur-list
```

`add` فایل را کپی نمی‌کند، فقط درجا ایندکس می‌کند؛ پس مسیر باید داخل خود مجموعه باشد (`collections/<c>/raw/…`). مسیر بیرونی با `ValueError: … is not in the subpath` رد می‌شود — اول کپی کن، بعد `add`.
`add` indexes in place and copies nothing, so the path must sit inside the collection (`collections/<c>/raw/…`). An outside path is rejected with `ValueError: … is not in the subpath` — copy first, then `add`.

## افزودن مجموعه جدید / Adding New Collection

```bash
mkdir -p /opt/data/documents/collections/<new-name>/{raw/{files,web,audio,images},wiki/{sources,entities,concepts}}
# سپس COLLECTION.md و wiki/index.md و wiki/log.md بساز / Then create COLLECTION.md, wiki/index.md, wiki/log.md
```

قبل از ساخت، با کاربر تأیید بگیر.
Confirm with user before creating.