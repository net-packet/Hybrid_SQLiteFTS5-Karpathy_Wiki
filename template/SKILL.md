---
name: document-archive
description: Use for the user's document archive - ingest or search.
---

# آرشیو اسناد چندمجموعه‌ای / Multi-Collection Document Archive

کاربر یک آرشیو دائمی دارد در `/opt/data/documents/`.
User has a permanent archive at `/opt/data/documents/`.

**هر بار:** (1) فایل/لینک/ویس/عکس جدید رسید، یا (2) کاربر خواست در اسنادش بگردی، یا (3) سؤال درباره قرارداد/بودجه/نگهداشت/یادداشت‌هایش پرسید → اول این را بخوان:

```bash
cat /opt/data/documents/SCHEMA.md
```

**Every time:** (1) new file/link/voice/image arrives, or (2) user wants to search, or (3) question about contracts/budgets/maintenance/notes → read SCHEMA.md first.

**هر دروازه‌ای که می‌گوید «فقط وقتی X»، گام سنجش X را هم لازم دارد** — بدون آن متن مرده است: کسی نقضش نمی‌کند و کسی هم متوجه نمی‌شود. آن گام الان موجود است: ingest step 9 (ارتقا در همان پاس) و بازرسش `lint` بررسی ۷. ولی بررسی ۷ فقط سلول‌های جدول `sources/` را می‌بیند — متنِ روایی را نه؛ پس این دو مکمل هم‌اند نه جانشین. → `references/wiki-promotion.md`

## ساختار

```
/opt/data/documents/
├── SCHEMA.md          ← قانون اساسی آرشیو (اول بخوان)
├── index.db           ← SQLite + FTS5
├── doclib.py          ← اسکریپت استخراج/ایندکس/جستجو
└── collections/<name>/
    ├── COLLECTION.md  ← موضوع این مجموعه
    ├── raw/{files,web,audio,images}
    └── wiki/{index.md,log.md,sources,entities,concepts}
```

مجموعه‌های موجود: `office-works` (کارهای اداری / Admin Works), `maintenance-learning` (آموزش نگهداشت / Maintenance Learning), `ai-learning` (آموزش هوش مصنوعی / AI Learning).

**قاعده مقیاس‌بندی ویکی:** `entities/` و `concepts/` وقتی ساخته می‌شوند که سند به موضوع **بخشی اختصاصی** داده باشد (یا موضوع در عنوان/تمامیت سند باشد) **و** آزمون سه‌جزئی `SCHEMA.md` را پاس کند: نام مشخص، واقعیت مشخص در سند، توان پر کردن ۴۰ خط. **تعداد منابع شرط ساخت نیست.** آستانه بر حسب نوع صفحه یکسان نیست: **موجودیت** (شرکت/پیمانکار/واحد) فقط با بخش اختصاصی — تکرار نام در جدول‌ها صفحه نمی‌سازد؛ **مفهوم/تجهیز مدل‌دار/استاندارد/فرایند** یا با بخش اختصاصی، یا با **حکم در ≥۲ سند مستقل** (نامش در متن آن دو سند، نه فقط در سلول جدول). موضوعی که صفحه دارد و سند تازه واقعیتی دربارهٔ آن دارد → همان صفحه **به‌روز** می‌شود، صفحهٔ تازه ساخته نمی‌شود. **این دو پوشه بدون تأیید کاربر ساخته می‌شوند**؛ جای دروازه، آزمون + استناد + «گسترش بده، نساز» است. جزئیات: `SCHEMA.md` قاعدهٔ ۴.

**Wiki scaling rule:** `entities/`/`concepts/` are created when the source devotes **a dedicated section** to the topic (or it is in the title / the whole document) **and** it passes the three-part test in `SCHEMA.md`: a specific name, concrete facts in the source, enough substance for 40 lines. **Source count is not a creation condition.** The threshold differs by class: an **entity** (company/contractor/unit) needs a dedicated section — recurrence in tables never creates one; a **concept / model-numbered equipment / standard / named process** qualifies either by a dedicated section or by a **claim in ≥2 independent sources** (its name in their prose, not only in a table cell). A topic that already has a page and gains new facts from this source gets **updated**, not re-created. **These two directories are created without user approval** — the test, citations, and "extend, don't create" replace the gate. Detail: `SCHEMA.md` rule 4.

**Who writes them / how to find candidates:** `references/wiki-promotion.md` — no `doclib.py` subcommand creates these pages (they are authored by hand, linked from `index.md`, English kebab-case slug); that file also carries the `lint` exemptions and the cross-source grep that surfaces promotion candidates.

## قواعد سخت / Hard Rules

1. **هرگز محتوای `raw/` را تغییر نده.** منبع حقیقت است.
   **Never modify `raw/` content.** It is the source of truth.
   > تنها استثناها: `raw/files/User-Reading-*.md` و `raw/files/User-Note-*.md` — این فایل‌ها **فقط append + اصلاح علامت‌دار** هستند (بخش‌های «منبع در حال مطالعه» و «یادداشت شخصی» را ببین).
   > Only exceptions: `raw/files/User-Reading-*.md` and `raw/files/User-Note-*.md` — **append-only + marked corrections** (see "Living Source" and "Personal Note" sections).
   > فایل اصلاح‌شدهٔ کاربر (`-v2`) استثنا نیست: با **نام تازه** کپی می‌شود و نسخهٔ قدیمی هم می‌ماند (قاعدهٔ ۷ج).
   > A user-corrected file (`-v2`) is **not** an exception: it is copied under a **new name** and the old one stays (rule 7c).
1ب. **ابزار یا کتابخانه‌ای را که کار می‌کرد، با فرض «خراب است» عوض نکن.** وقتی فونت یا کتابخانه‌ای قبلاً خروجی درست داده، اولین فرض این است که **لایهٔ خودت** خراب است — نه آن. یک جلسه کامل صرف تعویض فونت شد که علت واقعی دو بار اعمال bidi بود؛ راهنمای مرجع هم با همان فرض غلط بازنویسی شد. تسلسل: علائم را از داده بگیر، از نزدیک‌ترین لایه شروع کن، و تنها وقتی داده ثابت کرد بیرونی خراب است به آن برو.
   **Do not swap out a tool or library that was working, on the assumption that it is broken.** When a font or library has already produced correct output, the first hypothesis is that **your own layer** is wrong, not it. An entire session went into swapping fonts when the real fault was bidi applied twice — and the reference recipe got rewritten carrying the same wrong assumption. Sequence: get the signal from data, start with the innermost layer, and only reach outward once the data proves it.
1ج. **قواعد اعتبارسنجی مجموعه را قبل از نوشتن اعمال کن.** اگر `COLLECTION.md` مجموعه‌ای بخش «قواعد اعتبارسنجی» دارد، آن قواعد **علاوه بر** قواعد این فایل اعمال می‌شوند — نه به‌جای آن‌ها. الان فقط `office-works` چنین بخشی دارد (چک حساب جدول‌های مالی). مجموعه‌های دیگر قاعدهٔ اضافه ندارند؛ آنجا چیزی برای اعمال نیست و نباید ساخته شود.
   **Apply a collection's validation rules before writing.** If a collection's `COLLECTION.md` has a "Validation Rules" section, those rules apply **on top of** this file's rules — never instead of them. Today only `office-works` has one (numeric-table arithmetic checks). Other collections have no extra rules; there is nothing to apply there and nothing should be invented.

2. **هیچ فایلی بدون تأیید کاربر اضافه نمی‌شود.** اول موضوع را تشخیص بده، مجموعه را پیشنهاد بده، تأیید بگیر.
   **No file added without user confirmation.** Detect topic, propose collection, get approval.
2ب. **جمله‌ای که منبعش خود کاربر است، «ingest منبع» نیست — شکل را پیشنهاد بده، حدس نزن.** وقتی کاربر می‌گوید «این جمله/این یادداشت را آرشیو کن» و منبعش سند نیست بلکه خودش است، سه شکل ممکن وجود دارد؛ شکل پیشنهادی خودت را **اول** با یک خط دلیل بگو و **تأیید بگیر** — فایل نساز:
   (الف) **منبع زنده** `raw/files/User-Reading-<slug>.md` + صفحهٔ ویکی — وقتی انتظار می‌رود نقل‌قول‌های بیشتری به همین موضوع اضافه شود (append-only).
   (ب) **صفحهٔ مفهوم** `wiki/concepts/<slug>.md` — فقط وقتی همان اصل در چند منبع تکرار می‌شود (قاعدهٔ ۴ ویکی حداقلی). برای یک جملهٔ یگانه پیشنهاد نده.
   (ج) **یادداشت کوتاه** `wiki/sources/<slug>.md` با منبع = «یادداشت کاربر، <تاریخ>» — برای جملهٔ یگانه بدون انتظار رشد.
   **هرگز فیلدهای الزامی `User-Reading` (عنوان، نویسنده، زبان) را برای جملهٔ شخصی کاربر حدس نزن** — یا صریح بگو frontmatter با «یادداشت شخصی» پر می‌شود، یا بپرس.
   **تأیید انتخاب شکل ≠ تأیید پیش‌نمایش.** وقتی چند شکل را با حرف می‌شماری (الف/ب/ج) و کاربر فقط حرف را می‌زند، او **دسته‌بندی** را تأیید کرده، نه محتوای فایل را. مرحلهٔ بعد این نیست که بسازی؛ این است که فیلدهای الزامی همان شکل را بپرسی و جدول پیش‌نمایش را نشان بدهی. اگر بعد از «الف» مستقیم `ur-new` بزنی، عنوان/نویسندهٔ حدسی در frontmatter **قفل** می‌شود (تغییر فیلد موجود ممنوع، قاعدهٔ living-source) و راه برگشت فقط حذف کامل و ساخت دوباره است — دوباره‌کاری که پیت‌فال حذف را هم به دنبال دارد.
   **A sentence whose source is the user is not source-ingest — ask the source first, then propose, don't guess.** Run the **Source Gate** first (see "منبع‌سنجی پیش از آرشیو"): ask **one** question — «منبع این جمله چیست؟». Never ask whether the source already exists; that is yours to detect with `ur-list`/`note-list`/`search`. When the user answers «یادداشت خودم» → `user-note` path (`references/user-note.md`), one notebook per collection. When the answer is a book → living-source. State **your** collection recommendation with one line of reasoning and **get approval** — create no file. **Never guess required fields** (title/author/language) for a personal sentence — either state plainly that frontmatter gets "personal note"/`user-note`, or ask.
3. **سه بررسی حساب که واقعاً در فایل‌های اکسل پیدا می‌شوند / Three checks that actually fire on spreadsheets:**

1. **جمع اعلامی vs اجزا:** `B17` باید برابر `C17+D17+E17` باشد. اگر فرمول `=SUM(...)` است، راستا و بازهٔ آن را بخوان — `=SUM(C7:C16)` که ردیف ۵ (سال جاری) را جا می‌گذارد، جمع را بی‌سروصدا کم می‌کند.
   Stated total vs components; read the SUM's range — a range that skips the top data row silently undercounts.
2. **فرمول ردیف پایین با ردیف‌های بالا هم‌شکل نیست:** جمع نهایی که از `Y6` شروع می‌شود در حالی که ردیف‌ها از `Y5` شروع می‌شوند، یا ستونی که جمع شده ولی ستون همسایه‌اش جمع نشده. با `data_only=False` فرمول‌ها را بکش و بازه‌های `SUM` را انسانی مقایسه کن — نه با جمع‌زدن مقادیر `data_only=True`.
   A total row whose ranges disagree with the data rows; pull formulas with `data_only=False` and compare the ranges.
3. **ستون مشتق‌شده با نسبت ثابت:** سهم دولت `=B/3`، یارانه `=X*S`، درآمد `=Σ(F*G)`. اگر یک ستون از یک عمل ساده می‌آید، ادعای «محاسبهٔ مستقل» ننویس؛ بنویس ستون از کدام ستون و با چه ضریبی می‌آید و آیا ضریب در همهٔ ردیف‌ها یکی است.
   Derived columns: state the formula and its multiplier and whether it holds in every row — never present a derived column as an independent estimate.

**قاعدهٔ ارجاع به شیت و ستون برای XLSX:** مرجع در صفحهٔ ویکی = نام فایل + نام شیت + بازهٔ ستون/ردیف (`Sheet1`، ستون B، ردیف ۲–۱۳). «صفحه» فقط برای PDF معنا دارد.
**Citation shape for XLSX:** file + sheet name + column/row range. "Page" only applies to PDF.

**PDF جدولی: با `extraction_mode="layout"` استخراج کن، نه حالت پیش‌فرض.** حالت پیش‌فرض متن را خط‌به‌خط می‌دهد و ترتیب ستون‌ها را از دست می‌دهد؛ در جدول راست‌به‌چپ نام فارسی هر ردیف از عددش جدا می‌افتد. `layout` ستون‌ها را حفظ می‌کند (متن RTL معکوس می‌شود، ولی خودِ ستون‌ها سالم می‌مانند). سپس هر عدد را با **توکن‌های عددی همان صفحه** پارس کن، نه با تقسیم سطری — ردیف‌های شکسته و مقادیر تکراری باعث می‌شوند چند ردیف بی‌سروصدا گم شوند (علائم: جمع با اختلاف منفی). `pdfplumber`/`PyMuPDF` نصب نیستند؛ `pypdf` کافی است.
**Tabular PDF: extract with `extraction_mode="layout"`, not the default.** The default returns line-by-line text and drops column order — in an RTL table the Persian row label splits away from its number. `layout` keeps columns (RTL text comes out reversed, columns intact). Then parse numbers from **the numeric tokens of that page**, not from row splitting — wrapped rows and repeated values silently drop rows (symptom: a negative difference on the total). `pdfplumber`/`PyMuPDF` are not installed; `pypdf` suffices.

**بررسی حسابی PDF را سه‌سطحی انجام بده.** علاوه بر پنج ستون در برابر«جمع کل»، **جمع ریزپروژه‌های هر صفحه** را در برابر ردیف مادر همان صفحه هم بگیر — این تنها راه گرفتن ردیف گم‌شده‌ای است که جمع کل را هنوز سر جای خود نگه می‌دارد. هر سه سطح را در بخش `## بررسی حساب` همان صفحه بنویس.
**Run the arithmetic check at three levels for a PDF.** Besides columns vs the stated grand total, also check **the sub-project rows per page** against their parent row — the only way to catch a dropped row that leaves the grand total intact. Write all three levels into the page's `## Arithmetic Checks` section.

**رشد درصدی را با مبنای اعلامی سند گزارش نکن.** وقتی ستون «مصوب سال قبل» در کنار ستون «متمم» هست، رشد نسبت به «مصوب» عدد بزرگ‌تری از رشد خالص می‌دهد. هر دو را بنویس و مبنا را مشخص کن. همین‌طور ردیفی که نسبتش با بقیهٔ ردیف‌ها ناهمخوان است (outlier) را نام ببر و بگو «مبنای نرخ رشد نباشد».
**Do not report a growth rate against the document's own declared base alone.** With both "approved last year" and "supplement" columns present, growth over "approved" overstates net growth — give both and name the base. Also name any row whose ratio is an outlier and say it is not a growth-rate benchmark.

**هر عدد در `wiki/` باید ارجاع داشته باشد** (فایل + صفحه). بدون ارجاع، عدد ننویس.
   **Every number in `wiki/` must have a citation** (file + page). No citation = no number.
4. **Extend, don't create** — قبل از ساخت صفحه جدید، جستجو کن صفحه‌ای هست یا نه.
   **Extend, don't create** — search before making a new page.
5. **`entities/` و `concepts/` فقط وقتی لازم شد** — نه از ابتدا.
   **`entities/` and `concepts/` only when needed** — not upfront.
6. **فایل `.md` همراه در `raw/`:** عکس → `<name>.md` (متنی که مدل خواند)، صدا → `<name>.transcript.md`.
   **Sidecar `.md` in `raw/`:** images → `<name>.md` (model's reading), audio → `<name>.transcript.md`.
7. **پیشنهاد ≠ تصمیم.** وقتی مجموعه‌ای را پیشنهاد می‌دهی و نمی‌پرسی، این «تأیید ضمنی» نیست. هرگز جملاتی مثل «نمی‌پرسَم، تک‌گزینگی روشن است» ننویس — همان لحظه بپرس، یا صریح بنویس «پیش‌فرض: X، اگر اعتراضی داری بگو» و منتظر بمان.
   **Proposing ≠ deciding.** A unilateral proposal is not implicit approval. Never write "I won't ask, the fit is obvious" — ask, or state "default: X, object if wrong" and wait.
7ب. **دستور «آرشیو کن» پاسخ به سؤال مجموعه نیست.** اگر مجموعه‌ای را پیشنهاد دادی و کاربر جواب ندادی، و بعد گفت «اینو آرشیو کن» — این یعنی «این کار را انجام بده»، نه «و آن سؤال را هم با پیش‌فرض خودت جواب بده». **قبل از کپی، دوباره و به‌تنهایی بپرس: «کدام مجموعه؟»** حتی اگر پیشنهاد قبلی‌ات واضح بود، حتی اگر فایل تکراری همان مجموعه به نظر می‌رسید. پیشنهاد بی‌جواب ≠ تأیید.
   **"Archive it" is not an answer to the collection question.** If you proposed a collection, got no answer, and the user then says "archive this" — that means "do it", not "and answer my earlier question with your own default". **Ask again, on its own, before copying: which collection?** Even if your earlier proposal looked obvious, even if the file seemed to belong to the same collection. An unanswered proposal is not approval.

7پ. **«آرشیو کن» خودش جای سؤال مجموعه را نمی‌گیرد و «تأیید پیش‌فرض» نیست — حتی وقتی مجموعه به نظر بدیهی است.** کاربر ممکن است «اینو آرشیو کن» بگوید بدون آنکه قبلاً مجموعه‌ای پیشنهاد شده باشد. آن جمله فقط **اجازهٔ انجام کار** است، نه انتخاب مجموعه. قاعدهٔ ۶ (پیشنهاد + تأیید) سر جایش است: **قبل از هر کپی، یک‌خطی بپرس «در X بگذارم؟»** و منتظر «بله» بمان. این را با «پیش‌فرض: X، اگر اعتراضی داری بگو» عوض نکن؛ در ingest عکس/فایل، تأیید **درخواستی** است نه اطلاعیه‌ای. اگر جواب «مجموعه درستی انتخاب شده» بود، سند سر جایش است و صفحه‌های نوشته‌شده را عوض نکن؛ فقط بعدش برای حوزهٔ آینده (که مجموعه پیشنهاد بشود نه فرض) ثبت شود. مثال واقعی: نامهٔ اداری فارسی، وقتی کاربر گفت «اینو آرشیو کن» و ما مستقیم در `office-works` کپی/ایندکس کردیم — جمعاً درست بود ولی دروازه دور زده شد و کاربر پرسید «چرا مجموعه رو سوال نکردی؟».
   **"Archive it" never stands in for the collection question — not even when the collection looks obvious.** A bare "archive this" (with no earlier proposal) is **permission to do the work**, not the choice of collection. Rule 6 still applies: **before copying anything, ask one line: "into X?"** and wait for a yes. Do not substitute "default: X, object if wrong" — for image/file ingest the confirmation is a request, not a notice. If the user then says the collection was right, leave the page as written and just record the boundary for next time. Real case: a Persian office letter + "اینو آرشیو کن" → it was copied/indexed straight into `office-works`; right in the end, but the gate was skipped and the user asked "چرا مجموعه رو سوال نکردی؟".
7ج. **فایل اصلاح‌شده/نسخهٔ دوم را با نام تازه بگیر، نه با بازنویسی.** کاربر وقتی فایل خودش خطا دارد می‌پرسد «ویرایش کنم و دوباره بفرستم؟» — جواب بله است، ولی مسیر درست: نسخهٔ جدید با نام تازه (`...-v2.xlsx`) کپی شود، نسخهٔ قبلی در `raw/` بماند، و صفحهٔ ویکی **بازنویسی** شود تا ارقام فقط از نسخهٔ جدید بیایند. ایندکس: صفحه را بازنویسی کن و `doclib.py add` بزن (صفحهٔ ویرایش‌شده **درجا بازنویسی می‌شود**، `rm` لازم نیست)، بعد `doclib.py add` نسخهٔ جدید و `doclib.py rm <id-v1>` تا ارقام نسخهٔ قدیم از جستجو بیرون بیایند. `rm` فقط ردیف را حذف می‌کند و فایل خام می‌ماند، پس صفحهٔ ویکی باید صریح بنویسد «نسخهٔ ۱ جایگزین شد، مبنای هیچ عددی نیست» — وگرنه جستجوی آینده هر دو نسخه را برمی‌گرداند و ارقام قدیمی برمی‌گردند.
   **Take a corrected/re-issued file under a new name, never by overwriting.** When the user's own file is wrong and they ask "shall I edit it and resend?" — yes, but the path is: copy the new version under a new name (`...-v2.xlsx`), leave the old one in `raw/`, and **rewrite** the wiki page so every figure comes from the new version only. Indexing: rewrite the page and `add` it — an edited page is **rewritten in place**, no `rm` needed — then `add` the new file and `rm <v1-id>` so version 1's figures stop surfacing. `rm` deletes only the index row; the raw file survives, so the wiki page must say plainly "version 1 superseded, basis of no figure" — otherwise a later search returns both versions and the stale numbers come back.

7د. **قبل از ادعای «اصلاح شد»، فایل نو را با فایل قدیمی diff کن.** نسخهٔ دوم ممکن است فقط بخشی از خطاها را رفع کرده باشد. دو کارِ لازم: (۱) **دیف سلول‌به‌سلول** (`data_only=True` روی هر دو، `A1:AE17`) تا ببینی واقعاً چه چیزی عوض شده و چه چیزی دست‌نخورده مانده؛ (۲) **همان بررسی‌های حسابی** را روی نسخهٔ نو تکرار کن (`B17`=C+D+E، جمع ستون‌ها، `3×AD17` vs `B17`). دیف کوچک و متمرکز نشانهٔ اصلاح هدفمند است؛ دیف بزرگ یعنی فایل ناقص ارسال شده است.
   **Before claiming "it is fixed", diff the new file against the old one.** Version 2 may have repaired only some of the errors. Two required actions: (1) a **cell-by-cell diff** (`data_only=True` on both, `A1:AE17`) so you see what actually changed and what did not; (2) re-run the **same arithmetic checks** on the new version (`B17`=C+D+E, column totals, `3×AD17` vs `B17`). A small, concentrated diff signals a targeted fix; a large one means an incomplete or re-authored file.

7ه. **جمع‌های سند را فقط از ستون‌های تک‌سلولی تکرار کن.** وقتی ستون جمع کل خراب است، جمع واقعی را از `S17`/`T17` (مسافر) یا مجموع ردیف‌های `B5:B16` بگیر — نه از `Y17`/`AC17` که خودشان مشتق همان جمع بودند. دو عدد یارانه که در سند با هم می‌خوانند می‌توانند هر دو از یک ردیف جمع کل غلط آمده باشند.
   **Rebuild document totals only from single-cell columns.** When the grand-total row is corrupt, take the real total from `S17`/`T17` (passenger counts) or from summing `B5:B16` — not from `Y17`/`AC17`, which were themselves derived from that bad row. Two subsidy figures that agree with each other can both be sitting on the same wrong total.

8. **گزارش «انجام شد» فقط با شاهد واقعی.** قبل از گفتن «ویکی ساخته شد / فایل ایندکس شد / lint پاس شد» یا برعکس «ساخته نشده»، همان لحظه وضعیت دیسک را چک کن (فهرست پوشه با `search_files`، جستجوی متن در `index.md`، خروجی `lint`). تست موفق یک مرحله (استخراج PDF یا `add`) به معنی ساخته شدن کل صفحه ویکی نیست.
   **Report "done" only with fresh evidence.** Check the disk (`ls`, `grep` in `index.md`, `lint` output) immediately before claiming a page/file exists — or that it is missing. A passing extraction step is not a built wiki page.
9. **`index.db` دورریختنی است.** اگر شک داری، پاکش کن و از `raw/` دوباره بساز. هرگز با SQLite دستی تعمیرش نکن.
   **`index.db` is disposable.** If in doubt, delete it and rebuild from `raw/`. Never repair it by hand.

## زبان مراجع — دوزبانه با حفظ خوانایی / Reference Language — Bilingual, Readable

مراجع `references/` **دوزبانه**اند، ولی دوزبانگی نباید خوانایی را خراب کند. فارسی و انگلیسی هرگز در یک خط قاطی نمی‌شوند.
References are **bilingual**, but bilingual must not hurt legibility. Persian and English never interleave on one line.

| لایه / Layer | قاعده / Rule |
|---|---|
| عنوان `#` و `##` | یک خط با «فارسی / English» / One line: `فارسی / English` |
| متن توضیحی | **فارسی بالا، انگلیسی پایین، دو خط جدا** / Persian line, then English line |
| فهرست‌ها | دو فهرست جدا: `**In scope:**` (EN) و `**دامنه (فارسی):**` — نه آیتم دوزبانه درون‌خطی / Two lists, never `- Contracts / قراردادها` |
| جدول‌ها | **فقط انگلیسی**، سرستون دوزبانه: `| مورد / Item | مقدار / Value |` / English body, bilingual header |
| بلوک کد و کامنت‌ها | انگلیسی فقط؛ توضیح فارسی بیرون کد / English only; Persian explanation outside the fence |
| گام‌های شماره‌دار | دو بلوک جدا (۱. فارسی، بعد 1. انگلیسی) / Two blocks, not one mixed list |

سنجش پس از ویرایش / Measure after editing:

```python
# خطی که هم فارسی طولانی دارد و هم ۱۰+ کلمهٔ لاتین = مخلوط سنگین
if len(re.findall(r'[\u0600-\u06FF]', line)) > 18 and len(re.findall(r'[A-Za-z]{3,}', line)) > 10:
    report(line)
```

هدف: صفر خط مخلوط سنگین بیرون از جدول و بلوک کد. بعد از تأیید نهایی، حجم می‌تواند دو برابر شود — این مشکل نیست، خوانایی هدف است.
Goal: zero heavy-mixed lines outside tables and code blocks. Doubling file size is expected and fine.

- **منبعسنجی پیش از آرشیو / Source Gate:** هیچ جمله‌ای بدون روشن‌شدن نوع منبعش آرشیو نمی‌شود. **یک** سؤال از کاربر — «منبع این جمله چیست؟» (کتاب / وب / فایل / یادداشت خودت). تشخیص وجود منبع، زبان، مجموعه و عنوان وظیفهٔ دستیار است — **هرگز نپرس «منبع از قبل هست یا نه»**. جدول کامل مسیر در بخش «منبع‌سنجی پیش از آرشیو».
- **یادداشت شخصی (`user-note`):** وقتی کاربر گفت «منبعش یادداشت خودم است». یک دفتر به ازای هر مجموعه (`raw/files/User-Note-<slug>.md`)، append-only، بدون نویسنده/صفحه — تاریخ جای صفحه. دستورها: `note-new` / `note-add` / `note-list`. **هیچ فایل یادداشتی از پیش ساخته نمی‌شود.** جزئیات: `references/user-note.md`.

## نقشهٔ مراجع / Reference Map

`SKILL.md` منبع نهایی است. مراجع فقط دانش تکمیلی دارند. **در تناقض، `SKILL.md` برنده است.**

| موضوع | فایل مرجع | کِی بخوان |
|---|---|---|
| نمودار برای ارائه (ساخت عملی) | `references/persian-charts.md` | کاربر «نمودار» یا «برای ارائه» خواست |
| همگام‌سازی با گیت‌هاب (بازرسی + push) | `references/live-vs-remote-sync.md` | کاربر پرسید فایل‌ها با گیت‌هاب سینک هستند یا گفت سینک کن |
|---|---|---|
| راه‌اندازی آرشیو جدید | `references/bootstrap.md` | ساخت آرشیو برای کاربر جدید |
| دامنهٔ مجموعه‌ها (In/Out scope) | `references/collection-scope.md` | قبل از پیشنهاد مجموعه به کاربر |
| جریان کامل ingest + پیت‌فال‌ها | `references/ingest-procedures.md` | شروع هر ingest |
| Live vs GitHub wiki: read-only sync audit | `references/live-vs-remote-sync.md` |
| Github setup + sync (token, clone target, push cycle) | `references/readme-and-docs.md` |
| قرارداد صفحهٔ ویکی + نمونهٔ کامل | `references/wiki-page-contract.md` | قبل از نوشتن صفحهٔ `sources/` |
| یادداشت شخصی کاربر (User-Note) | `references/user-note.md` | کاربر گفت «منبع این جمله یادداشت خودم است» — جمله‌ای که منبعش خود کاربر است، نه سند. شامل: تشخیص مجموعه، یک دفتر به ازای هر مجموعه، و قاعدهٔ «هیچ فایل یادداشتی از پیش ساخته نمی‌شود» |
| منبع در حال مطالعه (User-Reading) | `references/living-source.md` | **هر** اشاره‌ای به منبعی که کاربر «در حال مطالعه» است — نه فقط جملهٔ «کتاب X را شروع کردم»: «منابع در حال مطالعه»، «کتابی که دارم می‌خوانم»، «یادداشت‌های خواندنم»، یا پرسش درباره اینکه چنین چیزی در آرشیو هست یا نه |
| تصمیم مسیر جستجو (نقطه‌ای vs تحلیلی) | `references/dual-path-query.md` | قبل از پاسخ به سؤال — شامل سه چک حساب قبل از تفسیر «روند» (جمع ستون‌ها vs جمع اعلامی، یکسانی قاعدهٔ محاسبه بین سال‌ها، تعداد نقاط) و ساخت نمودار فارسی با matplotlib: **رشتهٔ خام بده، reshaper/bidi نصب نکن**، سنجش جهت با همبستگی تصویر |
| نرمال‌سازی فارسی + FTS5 | `references/persian-normalization.md` | خطای فولدینگ یا ارقام فارسی در جستجو |
| Lint ساختاری + محتوایی | `references/wiki-lint.md` | قبل از گزارش به کاربر |
| بسته‌بندی آرشیو به‌عنوان قالب قابل انتقال | `references/portability-design.md` | کاربر پرسید «agent کسی دیگر هم بتواند همین سیستم را بسازد؟» یا طراحی repo تازه — شامل تولید `template/SKILL.md`، پیت‌فال `locales`، واگرایی مستندات دست‌نویس، و سنجش دوزبانگی با `diff` |
| بررسی «اسکیل/آرشیو زنده با گیت‌هاب Wiki سینک است؟» | `references/live-vs-remote-sync.md` | کاربر فقط پرسید سینک‌اند یا نه و گفت تغییر نده — clone و push ممنوع، مقایسهٔ hash از طریق API، نقشهٔ نام‌های ناهمسان (Skills-And-Automation ↔ SKILL.md، Ingest-Workflow ↔ ingest-procedures)، گزارش در چهار سبد |
| فایل اصلاح‌شده (نسخهٔ ۲) از طرف کاربر | بخش «قواعد سخت» ۷ج / ۷د / ۷ه | فایل قدیمی خطا داشت و کاربر نسخهٔ اصلاح‌شده فرستاد — دیف سلولی + بازبررسی حساب، جایگزینی با نام تازه |
| نوشتن/بازنویسی README و مستندات ریپو | `references/readme-and-docs.md` | کاربر گفت «README خیلی خلاصه است» یا به README ریپوی دیگری ارجاع داد — شامل ساختار یازده‌بخشی، شمارش هر عدد از دیسک، `curl` روی هر لینک، و ادعاهایی که نباید بی‌چک نقل شوند (مجوز، تعداد صفحه، تعداد دستور) |
| قالب بخش `## تناقض‌های داخلی` در صفحهٔ منبع | `references/wiki-lint.md` | صفحه‌ای رفتار عددی مشکوک دارد (جمع نمی‌خواند، قاعدهٔ ستون پراکنده است) — قالب سه‌بخشی و قاعدهٔ «هر دو عدد + اختلاف دقیق» |

## جریان ingest / Ingest Flow

**قواعد مقدم بر جریان:** موضوع را تشخیص بده → **یک** مجموعه پیشنهاد بده → **تأیید بگیر**؛ بدون تأیید هیچ فایلی کپی نمی‌شود. جزئیات کامل هر مرحله و پیت‌فال‌های نوع منبع در `references/ingest-procedures.md`.

**Preconditions:** detect topic → propose **one** collection → get approval. Nothing is copied before approval. Full per-step detail and source-type pitfalls: `references/ingest-procedures.md`.

1. موضوع را تشخیص بده و مجموعه را پیشنهاد بده — **تأیید بگیر**
   Identify topic, propose collection — **get approval**
2. فایل را به پوشه درست `raw/` کپی کن
   Copy file to correct `raw/` folder
3. ایندکس کن:
   ```bash
   python3 $DOCLIB_ROOT/doclib.py add <path> -c <collection>
   ```
   **نام فایل مقصد را انگلیسی و توصیفی بگذار، نه نام اصلی را کپی کن** — نام فارسی و طولانی در `raw/` و در مسیر لینک‌های ویکی بد می‌نشیند. الگو: `passenger-stats-1393-1404.xlsx`.
   **Name the destination file in short descriptive English instead of copying the original name** — a long Persian filename reads badly in `raw/` and inside wiki link paths.

   **بعد از افزودن هر جدول یا عدد در صفحهٔ ویکی، سری را در پایتون جمع بزن و با عددی که نوشتی مقایسه کن — قبل از اینکه بگویی «آرشیو شد».** یک بار جمع دوازده‌سالهٔ یک ستون در خلاصه غلط نوشته شد و فقط با بازحساب پیدا شد. عدد خلاصه‌ای که در جدول صفحه هم هست، از همان جدول با کد جمع زده می‌شود، نه از حافظه.
   **After writing any total or key figure into a wiki page, sum the series in Python and compare it with the number you wrote — before reporting "archived".** A twelve-year column total was written wrong in the summary once and was only caught by recomputing. Any summary figure that also exists in the page table comes from that table via code, never from memory.
4. تأیید جستجو + خواندن تکه‌ای که ارجاع می‌دهی: `search "<کلیدواژه>"` بعد `show <file_id>`
   Confirm search + read the chunk you will cite: `search` then `show`
5. صفحه ویکی بساز در `wiki/sources/<short-english-name>.md` — با قرارداد کامل (پایین)
   Create wiki page at `wiki/sources/<short-english-name>.md` — full contract (below)
6. **`doclib.py add` روی صفحه ویکی هم بزن** — وگرنه ویکی در `search` پیدا نمی‌شود
   **`doclib.py add` the wiki page too** — or wiki invisible to search
7. به صفحه جدید در `wiki/index.md` لینک بده — وگرنه lint آن را یتیم می‌بیند
   Link in `wiki/index.md` — or lint marks it orphan
8. به `wiki/log.md` یک ورودی append کن: منبع، نوع، بازه، جمع‌ها، نتیجهٔ سه بررسی، نکات تحلیل و شمارهٔ id هر دو ردیف ایندکس. `log.md` تنها جایی است که «چه چیزی کِی و چرا اضافه شد» می‌ماند — بدون آن جلسهٔ بعد فقط فایل‌ها را می‌بیند، نه تصمیم‌ها را.
   Append an entry to `wiki/log.md` — source, type, period, totals, the three checks, analysis notes, and the `id` of both indexed rows. It is the only record of what was added when and why.
9. **ارتقا و به‌روزرسانی / Promote and update:** دو کار، هر دو **بدون پرسیدن**:
   **الف) ساخت:** هر موضوعی که این سند **بخشی اختصاصی** به آن داده (یا در عنوان/تمامیت سند است) و آزمون سه‌جزئی `SCHEMA.md` را پاس می‌کند → صفحهٔ `entities/` یا `concepts/`. برای **`concepts/`** یک راه دوم هم هست: مفهوم/تجهیز مدل‌دار/استاندارد/فرایند نام‌برده‌ای که **≥۲ سند مستقل در متنشان درباره‌اش حکم دارند** (نه فقط نام در سلول جدول) — قاعدهٔ ۴. برای **`entities/`** تکرار نام در جدول‌ها کافی نیست؛ بخش اختصاصی لازم است. هر صفحه: `## منابع` با **≥۱** لینک صفحهٔ منبع (به تعداد سندهایی که واقعاً درباره‌اش حرف زده‌اند)، یک ردیف در `index.md`.
   **ب) به‌روزرسانی:** هر موضوعی که **از قبل صفحه دارد** و این سند واقعیت تازه‌ای درباره‌اش دارد → همان صفحه را گسترش بده: عدد/تاریخ/ردیف تازه را در بخش مربوطه اضافه کن و صفحهٔ منبع تازه را به `## منابع` پیوند بده. **صفحهٔ تازه نساز.** اگر عدد تازه با عدد موجود تناقض داشت، هر دو را با منبع و تاریخ بنویس — بی‌صدا جایگزین نکن.
   بعد `doclib.py add collections/<c>/wiki/` روی پوشه (صفحه‌های ویرایش‌شده درجا بازنویسی می‌شوند؛ `rm` لازم نیست). قبل از ساخت، نام و املاهای دیگرش را جستجو کن (قاعدهٔ ۳). گزارش: `promoted: <slug>, …` و اگر صفحه‌ای به‌روز شد `updated: <slug>, …`.
   **Promote and update** — both **without asking**:
   **(a) Create:** every topic this source devotes **a dedicated section** to (or that is the document's title / whole subject) and that passes the three-part test in `SCHEMA.md` → an `entities/` or `concepts/` page. For **`concepts/`** there is a second route: a concept / model-numbered piece of equipment / standard / named process that **≥2 independent sources claim in their prose** (not merely name in a table cell) — rule 4. For **`entities/`**, recurrence in tables is never enough; a dedicated section is required. Each page: `## منابع` with **≥1** source-page link (as many as the sources that actually discuss it), a row in `index.md`.
   **(b) Update:** every topic that **already has a page** and gains new facts from this source → extend that page: add the number/date/row to the right section and link the new source page in `## منابع`. **Do not create a second page.** If a new figure contradicts an existing one, record both with source and date — never silently overwrite.
   Then `doclib.py add collections/<c>/wiki/` on the directory (edited pages are rewritten in place; no `rm` needed). Search the name and its spelling variants before creating anything (rule 3). Report `promoted: <slug>, …` and, when a page was extended, `updated: <slug>, …`.
10. `python3 $DOCLIB_ROOT/doclib.py lint -c <collection>` بزن و ایرادها را درست کن
   Run `lint`, fix all errors

پس از `lint`، نتیجه را به کاربر گزارش بده — قالب در بخش «گزارش وضعیت به کاربر».
After `lint`, report the result to the user — format in "Status Reporting".

مرجع رسمی همین جریان در `wiki/layer3/Ingest-Workflow.md` است. این فهرست و آن صفحه باید **هم‌شماره** بمانند؛ اگر یکی را تغییر دادی، دیگری را همان جلسه همگام کن.
The canonical version of this flow is `wiki/layer3/Ingest-Workflow.md`. This list and that page must stay **identically numbered**; change one, sync the other the same session.

## پردازش انواع منبع / Source Type Processing

| نوع / Type | روش / Method |
|---|---|
| PDF/DOCX/XLSX/PPTX/TXT/MD/CSV | `doclib.py add` (pypdf, python-docx, openpyxl, python-pptx) |
| عکس/اسکرین‌شات / Image/Screenshot | **خود مدل می‌خواند** — صفر نصب. متن را در `.md` کنار عکس بنویس، بعد ایندکس کن
   **Model reads directly** — zero install. Write text to `.md` beside image, then index |
| صدا/ویس / Voice/Audio | Groq Whisper → رونویسی را در `.transcript.md` بنویس، بعد ایندکس کن
   Groq Whisper → write transcript to `.transcript.md`, then index |
| لینک/بلاگ / Link/Blog | `web_extract` → markdown در `raw/web/YYYY-MM-DD-slug.md` با خط `source: <URL>`
   `web_extract` → markdown in `raw/web/YYYY-MM-DD-slug.md` with `source: <URL>` |

### گام‌های ingest برای لینک/بلاگ / Web Ingest Steps

1. `web_extract` — HTML را بگیر، تبلیغات/منو/فوتر را حذف کن (dev.to: خطوط بعد از `* * *` که ad است)
   `web_extract` — fetch HTML, strip ads/nav/footer (dev.to: lines after `* * *`)
2. فایل ذخیره در `raw/web/YYYY-MM-DD-slug.md` با هدر YAML:
   Save to `raw/web/YYYY-MM-DD-slug.md` with YAML header:
   ```yaml
   source: <URL>
   title: <actual article title>
   author: <actual author>
   published: <actual publish date>
   retrieved: <today>
   lang: <en|fa>
   ```
3. `doclib.py add` روی فایل خام
   `doclib.py add` on raw file
4. صفحه ویکی بساز در `wiki/sources/<short-english-name>.md` — **زبان ویکی = زبان منبع**
   Create wiki page — **wiki language = source language**
5. `doclib.py add` **روی صفحه ویکی هم بزن** — وگرنه صفحه ویکی در جستجو پیدا نمی‌شود (باگ واقعی، در تست پیدا شد)
   `doclib.py add` **on wiki page too** — or wiki invisible to search (real bug found in testing)
6. به `wiki/index.md` لینک بده + `wiki/log.md` آپدیت کن
   Link in `wiki/index.md` + update `wiki/log.md`
7. `lint` بزن
   Run `lint`

### رونویسی صدا با Groq / Groq STT

`whisper-large-v3` با زبان `fa`. **نمونه کد:** `/opt/data/cache/scratch/stt_test.py`.

```bash
KEY=$(grep -E '^GROQ_API_KEY=' /opt/data/.env | head -1 | cut -d= -f2- | tr -d '"')
curl -sS https://api.groq.com/openai/v1/audio/transcriptions \
  -H "Authorization: Bearer $KEY" \
  -A "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36" \
  -F "file=@<audio>" -F "model=whisper-large-v3" -F "language=fa" -F "response_format=json"
```

**پیت‌فال‌ها / Pitfalls:**
- بدون یوزر-ایجنت مرورگر → `HTTP 403 error 1010` (Cloudflare). حتماً `-A` بده.
   No browser UA → `HTTP 403 error 1010`. Must use `-A`.
- سقف حجم ~۲۵ مگابایت. فایل بزرگ‌تر را با `ffmpeg` به تکه‌های ۱۰ دقیقه‌ای بشکن، با ۵ ثانیه همپوشانی، بعد به هم بچسبان.
   ~25 MB limit. Split larger files with `ffmpeg` into 10-min chunks, 5s overlap, concat.
- `whisper-large-v3-turbo` سریع‌تر و ارزان‌تر است؛ برای فارسی ابتدا `large-v3` را امتحان کن.
   `whisper-large-v3-turbo` faster/cheaper; try `large-v3` first for Persian.
- رونویسی ممکن است اصطلاح تخصصی را غلط بنویسد؛ **متن خام را به کاربر نشان بده** تا تصحیح کند.
   Transcript may miswrite technical terms; **show raw to user** for correction.
- `prompt` پارامتر پشتیبانی می‌شود — لیست اصطلاحات تخصصی را آنجا بده.
   `prompt` param supported — put domain terms there.

**Voice command vs question detection:** The model cannot distinguish from audio alone. Use speech markers ("اضافه کن", "ثبت کن" vs "چیه؟", "معلومه؟") + file accompaniment. **Always confirm before ingest** — show transcript, ask "Add to <collection>?". In doubt, show transcript and ask briefly.

## منبع‌سنجی پیش از آرشیو / Source Gate

**هیچ جمله یا نقلی آرشیو نمی‌شود تا وقتی نوع منبعش روشن شود.** نوع منبع را **کاربر** می‌گوید؛ تشخیص اینکه «این منبع از قبل در آرشیو هست یا نه» **وظیفهٔ توست، نه کاربر**.
**No sentence or quote is archived until its source type is stated.** The **user** states the source type; detecting whether the source already exists is **your job, not the user's**.

### تنها سؤالی که می‌پرسی / The single question

«منبع این جمله چیست؟» — کتاب / صفحهٔ وب / فایل / یادداشت خودت

### مسیر بر اساس پاسخ کاربر / Route by the user's answer

| کاربر می‌گوید منبعش… | نوع / kind | مسیر فایل خام | دستور |
|---|---|---|---|
| کتاب (با نویسنده) | `user-reading` | `raw/files/User-Reading-<slug>.md` | `ur-new` + `ur-add` |
| صفحهٔ وب / لینک | `web` | `raw/web/<date>-<slug>.md` | `add` |
| فایل می‌فرستد (PDF/DOCX/XLSX/…) | `pdf`/`docx`/… | `raw/files/<نام اصلی>` | `add` |
| فایل از قبل در آرشیو است | — | append به صفحهٔ ویکی همان فایل | — |
| ویس / سخنرانی | `audio` | `raw/audio/<slug>.transcript.md` | `add` |
| عکس | `image` | `raw/images/<slug>.md` | `add` |
| یادداشت خود کاربر | `user-note` | `raw/files/User-Note-<slug>.md` | `note-new` + `note-add` |

### کارهایی که خودت انجام می‌دهی، بدون پرسیدن / Yours to do, unasked

1. `ur-list` + `note-list` + `search` → **منبع از قبل هست؟** هست → همان را ادامه بده؛ نیست → منبع تازه → پیش‌نمایش.
2. تشخیص زبان از متن.
3. تعیین مجموعه از `COLLECTION.md` — و **اعلام دلیل**.
4. پیشنهاد عنوان — نه پرسیدن عنوان.

**هرگز از کاربر نپرس «این منبع از قبل هست یا نه» — این کار توست.**
**Never ask the user whether the source already exists — that is your job.**

### تنها سؤال دوم، و فقط وقتی لازم است / The only second question

اگر یادداشت شخصی است و از خود جمله معلوم نیست به کدام مجموعه تعلق دارد: «این یادداشت دربارهٔ کدام موضوع است؟»
**هیچ فایل یادداشتی از پیش ساخته نمی‌شود.** `User-Note-*.md` فقط بعد از آنکه کاربر گفت «منبعش یادداشت خودم است» **و** پیش‌نمایش را تأیید کرد ساخته می‌شود.
**No note file is ever pre-created.** A `User-Note-*.md` appears only after the user says the source is their own note **and** approves the preview.

## منبع در حال مطالعه / Living Source

**این مسیر فقط برای کتاب است.** اگر منبع، یادداشت خود کاربر است → بخش «یادداشت شخصی» و `references/user-note.md`.
**This path is for books only.** If the source is the user's own note → see the Personal Note section and `references/user-note.md`.

**کاربر می‌گوید «کتاب X را شروع کردم».** این یک مسیر جدا از ingest عادی است: فایل خام می‌تواند رشد کند.
**User says "I started book X".** Separate path from normal ingest: the raw file may grow.

### جریان اجباری / Mandatory Flow

1. **جستجو** — `ur-list` و `search "<عنوان>"` بزن. کتاب از قبل هست؟
   **Search** — run `ur-list` and `search`. Does the book already exist?
   - هست → همان را ادامه بده (`ur-add`)، فایل جدید نساز
   - Exists → continue it (`ur-add`), do not create a new file
2. **موضوع → مجموعه** — پیشنهاد بده. اگر در دو مجموعه جا داشت، **بپرس**.
   **Topic → collection** — propose. If it fits two, **ask**.
3. **فیلدهای گم‌شده** — فقط چیزهایی که کاربر نداد و برای پیش‌نمایش لازم است بپرس (عنوان، نویسنده، زبان حتماً؛ ناشر/سال/ISBN اختیاری).
   **Missing fields** — ask only what's needed (title, author, lang required; publisher/year/ISBN optional).
4. **پیش‌نمایش + تأیید** — جدول زیر را نشان بده. **تا «تأیید» نگرفتی، هیچ فایلی نساز.**
   **Preview + confirm** — show the table below. **Create nothing before "approved".**

   **«الف» تأیید نیست.** وقتی چند شکل را با حرف پیشنهاد دادی و کاربر فقط حرف را زد، مرحلهٔ ۳ و ۴ هنوز انجام نشده‌اند: اول فیلدهای الزامی را بپرس، بعد جدول را نشان بده، بعد `ur-new`. رد کردن این دو مرحله، frontmatter حدسی را قفل می‌کند و کار را به حذف کامل می‌کشاند.

   **"A" is not approval.** When you offered lettered forms and the user replied with just the letter, steps 3 and 4 have not yet happened: ask the required fields, show the table, then `ur-new`. Skipping them locks guessed frontmatter and forces a full deletion.

   **تأیید انتخاب نوع ≠ تأیید پیش‌نمایش.** وقتی پیشنهاد چندگزینه‌ای می‌دهی (الف/ب/ج — کدام نوع منبع؟) و کاربر فقط حرفِ گزینه را می‌زند، او **دسته‌بندی** را تأیید کرده، نه جدول پیش‌نمایش را. مرحلهٔ ۳ و ۴ سر جایشان می‌مانند: اول فیلدهای الزامی را بپرس، بعد جدول را نشان بده، بعد بساز. اگر بعد از «الف» مستقیم `ur-new` بزنی، عنوان/نویسندهٔ حدسی در frontmatter **قفل** می‌شود (تغییر فیلد موجود ممنوع) و راه برگشت فقط حذف کامل و ساخت دوباره است.

   **Picking an option is not approving the preview.** When you offer a lettered choice (which source type?) and the user replies with just the letter, they approved the **category**, not the preview table. Steps 3 and 4 still stand: ask the required fields, show the table, then create. Skipping to `ur-new` locks guessed title/author into frontmatter permanently — the only recovery is full deletion and recreation.

```
📖 پیش‌نمایش منبع جدید / New source preview

عنوان / Title      ...
نویسنده / Author   ...
سال / Year         ...
ناشر / Publisher   ...
زبان / Language    ...
مجموعه / Collection ...
نام فایل / Filename User-Reading-<slug>.md
صفحه ویکی / Wiki    wiki/sources/user-reading-<slug>.md
```

## یادداشت شخصی / Personal Note (user-note)

**کاربر می‌گوید «منبع این جمله یادداشت خودم است».** مسیر جدا از کتاب: بدون نویسنده، بدون صفحه — تاریخ جایش را می‌گیرد.
**User says the source is their own note.** Separate from books: no author, no page — a date takes the page's place.

- **جایگاه:** `user-note` یک **نوع منبع** است، نه یک مجموعه. در هر مجموعه‌ای می‌نشیند (یادداشت نگهداشت در `maintenance-learning`، یادداشت اداری در `office-works`).
- **یک دفتر به ازای هر مجموعه:** `raw/files/User-Note-<collection-slug>.md` — همهٔ یادداشت‌های شخصی آن مجموعه در یک فایل، با `q-NNN` و تاریخ.
- **هیچ فایل یادداشتی از پیش ساخته نمی‌شود.** فقط بعد از اعلام کاربر + تأیید پیش‌نمایش.
- **مجموعه را خودت تشخیص بده و اعلام کن.** فقط اگر از جمله معلوم نبود، بپرس: «این یادداشت دربارهٔ کدام موضوع است؟»
- **مجموعهٔ جدید با تأیید صریح** — اگر هیچ‌کدام جا نگرفت، پیشنهاد بده و منتظر تأیید بمان.

```bash
python3 $DOCLIB_ROOT/doclib.py note-new <slug> --title "<عنوان دفتر>" --lang fa -c <collection>
python3 $DOCLIB_ROOT/doclib.py note-add <slug> -q "<متن یادداشت>" -t "<موضوع>" -c <collection>
python3 $DOCLIB_ROOT/doclib.py note-list
```

جزئیات کامل: `references/user-note.md`.

5. **ساخت** — `ur-new` (فایل خام + صفحه ویکی + ثبت در `index.md` خودکار)
   **Create** — `ur-new` (raw + wiki page + `index.md` entry, all automatic)
6. **هر نقل‌قول بعدی** — `ur-add`، بدون پیش‌نمایش مجدد
   **Each later quote** — `ur-add`, no re-preview

### نام‌گذاری / Naming

```
raw/files/User-Reading-<english-slug>.md
wiki/sources/user-reading-<english-slug>.md
```

slug **انگلیسی** است. عنوان کتاب (فارسی/انگلیسی) در frontmatter می‌رود، نه در نام فایل.
slug is **English**. Book title goes in frontmatter, never in filename.

### نقل‌قول‌ها / Quotes

```bash
python3 $DOCLIB_ROOT/doclib.py ur-add <slug> -p 47 -q "متن دقیق جمله" -t "موضوع" -c <collection>
```

- `q001`, `q002`... خودکار شماره می‌گیرند
- `q-NNN` **شناسه ثبات است، نه ترتیب** — ترتیب افزودن و ترتیب صفحه جدا نمایش داده می‌شوند
- `q-NNN` is a **stability ID, not ordering**

### مجاز و ممنوع / Allowed vs Forbidden

| عمل / Action | مجاز / Allowed |
|---|---|
| افزودن نقل‌قول / Add quote | ✅ |
| اصلاح تایپی / Fix typo | ✅ با `**اصلاح:** <تاریخ>` |
| افزودن فیلد خالی frontmatter | ✅ |
| حذف نقل‌قول / Delete quote | ❌ — `**لغو:** دلیل` بنویس، اسکریپت از نمای اصلی خارجش می‌کند |
| تغییر فیلد موجود frontmatter | ❌ |
| شماره‌گذاری مجدد / Renumber | ❌ |

### ایندکس / Indexing

هر نقل‌قول **یک تکه جدا** در `index.db` است، با شماره صفحه. جستجوی نقطه‌ای مستقیم نقل‌قول را با ارجاع برمی‌گرداند:
```
[کتاب X · نویسنده · ص 47 · q001] متن جمله | موضوع: ...
```

صفحه ویکی خودکار بازتولید می‌شود (دو نما + موضوعات + لغو‌شده‌ها). دستی ویرایشش نکن.
Wiki page auto-regenerated (two views + topics + cancelled). Do not hand-edit.

**`q-NNN` را دستی نشمار و تولید نکن.** همیشه `ur-add` بزن؛ شماره بعدی از فایل خام خوانده می‌شود. اگر خودت شماره بگذاری، لغوها و فاصله‌ها باعث برخورد می‌شود.
**Never hand-pick `q-NNN`.** Always go through `ur-add`; it derives the next number from the raw file.

### پیت‌فال: حذف یک منبع user-reading که اشتباه ساخته شد / Pitfall: removing a wrongly-created user-reading source

هیچ دستور `ur-rm` وجود ندارد. `doclib.py rm` فقط از **ایندکس** حذف می‌کند، نه فایل. پس چهار جا باید برگردد — و ترتیبش مهم است:

There is no `ur-rm`. `doclib.py rm` only drops index rows, not files. Four places must be reverted, in this order:

```bash
cd $DOCLIB_ROOT
python3 doclib.py rm <file_id>          # 1. rows from files + chunks + chunks_fts
rm collections/<c>/raw/files/User-Reading-<slug>.md      # 2. raw
rm collections/<c>/wiki/sources/user-reading-<slug>.md   # 3. wiki page
# 4. hand-edit the row out of collections/<c>/wiki/index.md
python3 doclib.py stats && python3 doclib.py lint        # verify against baseline
```

**چرا یک نقل‌قول = دو ردیف ایندکس:** `ur-new`/`ur-add` هم فایل خام را ایندکس می‌کنند و هم صفحهٔ ویکی را. پس برای یک منبع با یک نقل‌قول، **چهار** ردیف `files` دیده می‌شود (۲ بار × دو فایل) و دو تا `file_id` متفاوت دارد. هر دو باید جدا حذف شوند — حذف یکی، تکه‌های ویکی را یتیم می‌گذارد.

**One quote = two index rows.** `ur-new`/`ur-add` index both the raw file and the regenerated wiki page, so a single-quote source leaves two distinct `file_id`s. Remove both or the wiki-page chunks stay orphaned.

**اسکیمای `index.db` برای بازرسی:** جدول `files` ستون‌های `file_id, collection, name, rel_path, source_type, size, sha256, n_chunks, added_at` دارد؛ جدول `chunks` ستون‌های `file_id, idx, page, text, fts_key`. **ستونی به نام `path` یا جدولی به نام `documents` وجود ندارد** — کوئری با `where path like ...` خطای `no such column` می‌دهد. با `rel_path` فیلتر کن.

**Schema:** `files` uses `rel_path` (there is no `path` column, and no `documents` table) — filter on `rel_path`.

### پیت‌فال: `index.md` هر مجموعه قالب متفاوتی دارد / Pitfall: index.md formats differ per collection

بعضی `wiki/index.md`ها **جدول** دارند و بعضی **فهرست بولت**. `_ur_index_ensure` هر دو را می‌شناسد، ولی اگر قالب جدیدی اضافه کردی دو قاعده را رعایت کن: (1) ردیف موجود خودمان **جایگزین** شود نه تکرار، (2) شماره ردیف جدول از ردیف‌های **غیرخودمان** شمرده شود.

Some `wiki/index.md` files are **tables**, others **bulleted lists**. Both are handled — but when adding a format: (1) replace our own row instead of appending a second one, (2) compute the table row number from rows that are **not ours**, or every `ur-add` bumps the number.

**تست تکرارپذیری بعد از تغییر `_ur_index_ensure`:** یک `ur-add` دوم بزن و مطمئن شو (a) قالب درست است، (b) برچسب ردیف تغییر نکرده، (c) هنوز فقط یک ردیف وجود دارد.
After editing `_ur_index_ensure`, run a second `ur-add` and verify one row, correct format, stable row label.

### پیت‌فال: آرتیفکت تست را پاک کن / Pitfall: clean test artifacts

بعد از تست کتاب ساختگی، سه جا باید برگردد: فایل `raw/files/User-Reading-*.md`، صفحه `wiki/sources/user-reading-*.md`، و **ردیف‌های `files`/`chunks` در `index.db`** (حذف دستی در SQLite). بعد `stats` بزن و با baseline مقایسه کن، و `lint` بزن تا خط یتیم نماند.
Test books leave DB rows behind, not just files — delete from both tables, re-check `stats` against baseline, then `lint`.

**پیت‌فال: هرگز محتوای واقعی کاربر را «تست» نکن.** وقتی قابلیت تازه‌ای (مثل `note-*` یا `ur-*`) را می‌آزمایی، متن ساختگی خودت را بگذار (`tst-...`, `دفتر آزمون`, جملهٔ بی‌معنی) و بعد پاک کن. استفاده از جملهٔ واقعی کاربر به‌عنوان نمونهٔ آزمایشی، و بعد گفتن «این فقط تست بود» بعد از ساخت، **درست نیست**: کاربر یک جمله داده بود که آرشیو شود، و جمله در `maintenance-learning` با شماره‌های ایندکس واقعی نشست. حتی وقتی پیام قبلی «انجامش بده» بود، آن دستور برای **تغییر ابزار** بود نه اجازهٔ نوشتن داده‌های واقعی در آرشیو. اگر جمله‌ای از کاربر رسیده و شکل/مجموعه‌اش تأیید نشده، اول Source Gate — و اگر برای تست لازم است، **متن خودت را بساز، نه متن او را**. اگر اشتباهی محتوای واقعی را با برچسب «تست» نوشتی، همان لحظه خودت اعلام کن که این آرشیو واقعی بود و بپرس بماند یا پاک شود — صبر نکن تا کاربر بفهمد.
**Pitfall: never use the user's real content as a "test".** When exercising a new capability (`note-*`, `ur-*`), seed it with your own synthetic text (`tst-...`, dummy sentences) and clean up. Archiving a real user quote as a test sample, then calling it "just a test" after the fact, is wrong: the user gave that sentence to be archived, and it landed in `maintenance-learning` with real index IDs. Even when the earlier instruction was a blanket "do it", that authorises the **tooling change**, not writing real data into the archive. If a sentence arrived and its shape/collection is unapproved, run the Source Gate first — and if you need a test object, **write your own text, never theirs**. If you do archive real content under a "test" label, say so immediately and ask keep-or-delete; don't wait for the user to notice.

## جستجو — دو مسیر، نه یکی / Query — Two Paths, Not One

**قاعده صفر — انتخاب مجموعه / Rule zero — collection choice:** پیش‌فرض `search` را **بدون `-c`** بزن (همه مجموعه‌ها). فقط وقتی کاربر خودش مجموعه را نام برد محدود کن. هرگز از نام مجموعه حدس نزن — کلمهٔ «نگهداری/تعمیرات» در «پیمانکار نگهداری» یعنی `office-works` (قرارداد/پرداخت)، نه `maintenance-learning` (که فقط آموزش است). در شک → همه.

**Default:** run `search` **without `-c`** (all collections). Narrow only when the user names a collection. Never infer the collection from the collection's own name.

**`search` فایل را پیدا می‌کند؛ `show` جواب می‌دهد.** snippet فقط یک تکه (~۲۰۰ کاراکتر) است؛ جدول یا لیست تقریباً همیشه در تکه‌های دیگر است. برای هر سؤال «لیست/چند تا/همه»: `list -c` → `show <file_id>` → همهٔ تکه‌ها را بخوان، بعد جواب بده. جواب از snippet = ردیف‌های گم‌شده.

**`search` finds the file; `show` answers the question.** A snippet is one chunk (~200 chars) — a list or table almost always lives in other chunks. For any "list / how many / all" question: `list -c` → `show <file_id>` → read every chunk before answering.

**`search` خالی بود ≠ داده نیست.** اول `list -c <collection>` بزن تا «واژهٔ اشتباه» از «دادهٔ نبودن» تفکیک شود.

**مسیر ۱ — سؤال نقطه‌ای / Point Query** («بودجه چقدر بود؟»، «جریمه چند درصد؟» / "What was the budget?", "Penalty %?"):

```bash
python3 $DOCLIB_ROOT/doclib.py search "کوئری"              # همه مجموعه‌ها / all collections
python3 $DOCLIB_ROOT/doclib.py search "کوئری" -c office-works
python3 $DOCLIB_ROOT/doclib.py search "کوئری" -f contract
python3 $DOCLIB_ROOT/doclib.py list [-c <collection>]
python3 $DOCLIB_ROOT/doclib.py stats
python3 $DOCLIB_ROOT/doclib.py show <file_id>
```

**مسیر ۲ — سؤال ترکیبی/تحلیلی / Analytical Query** («روند سه ساله»، «مقایسه کن»، «تناقضی هست؟" / "3-year trend", "compare", "any contradiction?"). ویکی نقطه شروع است، **نه آخرین راه‌حل** / Wiki is the starting point, **not the last resort**:

1. `wiki/index.md` را بخوان / Read `wiki/index.md`
2. صفحه(های) مرتبط را پیدا کن و بخوان / Find & read relevant pages
3. `doclib.py links sources/X -c <coll>` بزن → صفحات مرتبط بعدی / Run → next linked pages
4. ترکیب کن / Combine

**سؤال نقطه‌ای جواب نداد → مسیر ۲. سؤال تحلیلی جواب نداد → جستجوی هدفمند (مسیر ۱).**
Point query fails → Path 2. **Analytical query fails → targeted search (Path 1).**
**سؤال تحلیلی هرگز مستقیم به SQLite نمی‌رود. **بگو از کدام مسیر جواب دادی**.
Analytical query never goes direct to SQLite. **State which path you used.**

**قبل از تفسیر «روند»، حساب سند را چک کن.** جمع ستون‌ها باید با جمع کل اعلامی بخواند؛ اگر نمی‌خواند، اختلاف را بنویس و رشد درصدی را روی عدد مشکوک نساز. و اگر آرشیو فقط دو سال دارد، «مقایسه» است نه «روند» — همان را بگو. جزئیات و ساخت نمودار فارسی در `references/dual-path-query.md`.
**Check the document's arithmetic before interpreting a "trend".** Column totals must match the stated grand total; if they do not, state the gap and do not build a growth percentage on the suspect figure. And with only two years in the archive it is a comparison, not a trend — say so. Detail and Persian chart recipe in `references/dual-path-query.md`.

**پالت نمودار: پس‌زمینهٔ خیلی روشن + رنگ میلهٔ نزدیک به سفید = نمودار «خالی».** رنگ‌های `#FAFBFC`/`#C3DDDE` روی هم کنتراست ندارند و پیکسل‌ها به سفید گرد می‌شوند؛ کاربر «داده نداره» می‌بیند. پس‌زمینهٔ `#FFFFFF` بردار و مقیاس رنگ را روی شدت داده بگذار (کم‌رنگ برای سال کم، پررنگ برای پرترافیک) با حداقل سه پلهٔ متفاوت؛ فقط قله و کمینه را با یک لهجهٔ گرم (کهربایی/مسی) جدا کن.
**Chart palette: a near-white background plus near-white bar colours = an "empty" chart.** `#FAFBFC`/`#C3DDDE` do not contrast and the pixels round to white; the user reads it as "no data". Use a `#FFFFFF` background, map the colour scale to data intensity (pale for a small year, deep for the busiest) with at least three distinct steps, and separate only the peak and the trough with one warm accent.

**بعد از ساخت نمودار سه سنجهٔ پیکسلی بگیر، نه یک نگاه.** «میله‌ها هست؟» با چشم جواب داده نمی‌شود. (۱) ارتفاع هر میله: از `bar.get_window_extent()` ردیف پیکسلی هر باند را بگیر (محور y تصویر برعکس است: `H - bb.y1` تا `H - bb.y0`)؛ هر باند باید ارتفاع >۰ داشته و ترتیب ارتفاع‌ها با ترتیب داده یکی باشد. (۲) پوشش رنگ: ستون مرکزی هر باند باید >۹۰٪ پیکسل رنگی باشد، وگرنه آن میله رندر نشده. (۳) مرز: هیچ برچسبی بیرون بوم و هیچ برچسبی داخل نوار پانویس نباشد.
**After building a chart take three pixel measurements, not one glance.** "Are the bars there?" cannot be answered by eye. (1) Per-bar height: derive each band's pixel rows from `bar.get_window_extent()` (image y is inverted: `H - bb.y1` to `H - bb.y0`); every band needs height >0 and the height order must match the data order. (2) Colour coverage: each band's centre column must be >90% coloured pixels, or that bar did not render. (3) Bounds: no label outside the canvas and none inside the footer strip.

**میله‌ای که ارتفاعش ۱–۳ پیکسل شد نشانگر جدا بگیرد، مقیاس عوض نشود.** یک مقدار کوچک در برابر قلهٔ بزرگ روی محور خطی همیشه خط مویی است؛ تغییر مقیاس یا بریدن محور داده را دروغ نشان می‌دهد. همان را در پاسخ بگو.
**A bar that lands at 1–3 px gets its own marker; do not change the scale.** A tiny value against a large peak is always a hairline on a linear axis; rescaling or truncating the axis misrepresents the data. Say so in the reply.

**همپوشانی را با `get_window_extent` بسنج، ولی باکس `Annotation` را با `matplotlib.text.Text.get_window_extent(obj, renderer=r)` بگیر.** روی بعضی بیلدهای matplotlib فراخوانی مستقیم `Annotation.get_window_extent` باکس `(0,0,1,1)` می‌دهد؛ سپس هر `annotate` با بقیه «همپوشان» گزارش می‌شود، آدیت همیشه قرمز است و تصویر سالم. هر برچسب را با همهٔ میله‌ها جز میلهٔ خودش بسنج و `fig.text` (عنوان/زیرعنوان) را هم در همان آدیت بیاور. باکس یکسان `y0=0,y1=1` که در چند برچسب تکرار شود یعنی سنجه خراب است، نه همپوشانی واقعی.
**Measure overlap with `get_window_extent`, but read the `Annotation` box via `matplotlib.text.Text.get_window_extent(obj, renderer=r)`.** On some matplotlib builds calling `Annotation.get_window_extent` directly returns the `(0,0,1,1)` box; every `annotate` then "overlaps" the others, the audit is permanently red, and the image is fine. Check each label against every bar except its own, and include `fig.text` titles/subtitles in the audit. An identical `y0=0,y1=1` box repeated across labels means a broken measure, not a real overlap.

**در نمودار matplotlib رشتهٔ فارسی خام بده — `arabic-reshaper` و `python-bidi` نصب نکن.** matplotlib خودش با `raqm` می‌چیند؛ آن دو پکیج متن را دو بار پردازش می‌کنند و نتیجه **آینه** می‌شود. نشانه: حروف چسبیده ولی کلمه برعکس. سنجش جهت با مقایسهٔ همبستگی تصویر در برابر نسخهٔ آینه‌شده، نه با چشم — دستور در `references/dual-path-query.md`.
**Feed matplotlib the raw Persian string — do not install `arabic-reshaper` or `python-bidi`.** matplotlib shapes via `raqm` itself; those two packages process the text twice and the result comes out **mirrored**. Tell-tale: letters joined but the word reads backwards. Verify direction by comparing image correlation against the mirrored version, never by eye — recipe in `references/dual-path-query.md`.

**زبان پاسخ = زبان سؤال / Response language = question language**
- سؤال فارسی → جواب فارسی
- English question → English answer
- Mixed → follow the dominant language

## لایه ویکی — ابزارها / Wiki Layer — Tools

```bash
python3 $DOCLIB_ROOT/doclib.py links sources/name -c <coll>   # لینک ورودی/خروجی + تشخیص شکستگی
python3 $DOCLIB_ROOT/doclib.py lint [-c <coll>]               # بازبینی سلامت / health check
python3 $DOCLIB_ROOT/doclib.py graph [-c <coll>]              # نقشه لینک‌ها / link map
```

`lint` شش چیز را می‌گیرد / `lint` catches six things: لینک شکسته (broken links)، منبع گم‌شده (missing source)، صفحه یتیم (orphan page)، صفحه‌ای که در `index.md` نیست (not in index)، صفحه بی‌منبع (no sources)، عنوان تکراری (duplicate title).

**بعد از هر ingest، `lint` بزن.** اگر ایراد داد، قبل از گزارش به کاربر درست کن.
**After every ingest, run `lint`.** Fix all errors before reporting to user.

### Lint محتوایی — کار من است، نه اسکریپت / Content Lint — My Job, Not Script

قبل از نوشتن یا آپدیت یک صفحه که منبع جدیدی برایش آمده: **عددهای صفحه موجود را با منبع جدید مقایسه کن.** اختلاف؟ → گزارش به کاربر، با هر دو عدد و منبعشان. تصمیم با کاربر است. هیچ‌وقت ساکت از روی عدد قدیمی رد نشو.
Before writing/updating a page with new source: **compare existing page numbers with new source.** Discrepancy? → report to user with both numbers + sources. User decides. Never silently overwrite.

### SKILL.md دو نسخه دارد / SKILL.md has two versions

| نسخه / Version | مسیر / Path | مسیر ریشه / Root |
|---|---|---|
| زنده / live | `skills/productivity/document-archive/SKILL.md` | `/opt/data/documents` (این ماشین) |
| قابل حمل / portable | `template/SKILL.md` + `template/SCHEMA.md` + `template/references/*.md` | `$DOCLIB_ROOT`، پیش‌فرض ریشهٔ نصب |

**فقط یک ریپو وجود دارد:** `Hybrid_SQLiteFTS5-Karpathy_Wiki` (قالب قابل نصب). هر اشاره به ریپوی قدیمی حذف شده و نباید برگردد — نه در این فایل، نه در `references/`، نه در `template/`.
**Only one repo exists:** `Hybrid_SQLiteFTS5-Karpathy_Wiki` (the installable template). Every reference to the retired repo was removed and must not return — not here, not in `references/`, not in `template/`.

```bash
# هیچ اشاره‌ای نباید بماند / no reference should remain
grep -rn "Hybrid_SQLite-Karpathy" /opt/data/skills/productivity/document-archive/ \
  /tmp/Hybrid_SQLiteFTS5-Karpathy_Wiki/ --exclude-dir=.git --exclude-dir=node_modules || echo "clean"
```

**قاعدهٔ همگام‌سازی — دوطرفه / Sync rule — bidirectional:** هر تغییری در **قواعد سخت**، **قرارداد صفحه ویکی**، **مسیر دوگانهٔ جستجو**، **living-source**، **فهرست مراحل ingest**، **پیت‌فال‌های Groq**، یا **دستور نمودار فارسی** → همان جلسه در `template/SKILL.md` هم اعمال شود. **و برعکس:** هر تغییری که در `template/SKILL.md` یا در ریپو انجام دادی → همان جلسه در این فایل زنده هم بیاید. یک‌طرفه چک کردن یعنی اسکیل زنده جلو می‌افتد و قالب عقب می‌ماند — و `setup.py` همان قالب عقب‌مانده را نصب می‌کند.
**Sync rule — bidirectional:** any change to the **hard rules**, **wiki page contract**, **dual query path**, **living-source**, **ingest step list**, **Groq pitfalls**, or the **Persian chart recipe** must be applied to `template/SKILL.md` in the same session. **And the reverse:** any change made in `template/SKILL.md` or elsewhere in the repo comes back to this live file the same session. One-directional checking lets the live skill run ahead while the template falls behind — and `setup.py` installs the one that fell behind.

**محتوا از نسخهٔ بهتر، اقتدار در ریپو / Content from the better copy, authority in the repo.** وقتی دو نسخه واگرا شدند، سؤال «کدام ملاک است؟» جواب ساده ندارد — دو سؤال جداست. **محتوا** را از نسخه‌ای بردار که در عمل استفاده می‌شود (معمولاً اسکیل زنده، چون هر روز اجرا می‌شود و اصلاح‌های واقعی را دارد)؛ **اقتدار** را در `template/SKILL.md` نگه دار، چون `setup.py` همان را نصب می‌کند و نسخهٔ زنده بیرون از ریپو و بی‌نسخه است. اگر اسکیل زنده را ملاک اعلام کنی، هر نصب تازه همچنان نسخهٔ ناقص را می‌گیرد — ملاکی که پخش نمی‌شود ملاک نیست. پس جهت درست: محتوا از زنده → قالب، و قالب مرجعِ اعلام‌شده بماند.
**Content from the better copy, authority in the repo.** When the two diverge, "which one is the criterion?" splits into two questions. Take the **content** from the copy actually in use (usually the live skill — it runs daily and carries the real fixes); keep **authority** in `template/SKILL.md`, because `setup.py` installs that one and the live skill sits outside the repo, unversioned. Declaring the live skill the criterion leaves every fresh install shipping the truncated version — a criterion that is not distributed is not a criterion. Correct direction: content live → template, and the template stays the declared reference.

**وقتی کاربر دامنه را به «فقط محتوا» محدود کرد، همان را بده و صریح بگو چه تضمینی از دست می‌رود.** گزینهٔ حداقلی (هم‌تراز کردن محتوا) را اجرا کن، اسکریپت نگهبان/CI را نساز، و در پایان یک خط بنویس که بدون بررسی مکانیکی این واگرایی می‌تواند برگردد. سکوت دربارهٔ ریسک یعنی کاربر فکر می‌کند تضمین دارد.
**When the user scopes it to "content only", deliver that and say plainly what guarantee is lost.** Run the minimal alignment, skip the guard script/CI, and close with one line noting the drift can return without a mechanical check. Silence about the risk reads as a guarantee.

**وقتی چیزی را از یک کپی حذف می‌کنی، استثنا را همان جلسه در هر دو نسخه بنویس — وگرنه گذر بعدی آن را برمی‌گرداند.** حذف عمدی بدون ثبت، از واگرایی تصادفی قابل تشخیص نیست؛ هر دو «ناهمگام» دیده می‌شوند. جملهٔ استثنا باید بگوید چه چیزی، چرا، و «حذفش نکن» — چون خوانندهٔ بعدی (یا خودت) با نیت خوب برمی‌گرداندش.
**When you drop something from one copy, write the exception into BOTH copies in the same session — or the next pass reinstates it.** A deliberate omission that is not recorded is indistinguishable from accidental drift; both read as "out of sync". The note must say what, why, and "do not delete this" — otherwise the next reader (or you) restores it with good intentions.

**نسخهٔ قابل حمل را با اسکریپت از فایل زنده تولید کن، نه با بازنویسی دستی** — دست‌نویسی ۴۶۵ خط، قواعد سخت را بی‌صدا تغییر می‌دهد. تبدیل مکانیکی: مسیر → `$DOCLIB_ROOT`، کلید → `$GROQ_API_KEY`. دستور کامل در `references/portability-design.md`.
**Generate the portable version from the live file with a script, never by hand** — hand-writing 465 lines silently alters the hard rules. Mechanical transform: paths → `$DOCLIB_ROOT`, key → `$GROQ_API_KEY`. Full recipe in `references/portability-design.md`.

آنچه **همگام نمی‌شود**: فهرست ثابت مجموعه‌ها و مسیرهای مخصوص همین میزبان که در **متن** می‌مانند (`/opt/data/work`, `/opt/hermes`). خودِ `/opt/data/documents` در قالب با `$DOCLIB_ROOT` جایگزین می‌شود، پس در دستورهای منتشرشده هیچ مسیر مطلقی نمی‌ماند.
What does **not** sync: the fixed collection list, and host-specific paths that stay in **prose** (`/opt/data/work`, `/opt/hermes`). `/opt/data/documents` itself is replaced by `$DOCLIB_ROOT` in the template, so no published command keeps an absolute path.

**بررسی واگرایی / Drift check:** بلوک قواعد سخت را در دو فایل با هم diff کن — باید یکی باشند. و همان فهرست را با خلاصهٔ `AGENTS.md` بسنج: `AGENTS.md` فقط ۴ قاعده دارد و باید صریح بگوید «فهرست کامل در `SKILL.md` است» — وگرنه agent بقیهٔ قواعد را هرگز نمی‌خواند.
**Drift check:** diff the hard-rules block across both files — they must match. Then check it against the `AGENTS.md` summary: `AGENTS.md` carries only 4 rules and must say explicitly that the full list is in `SKILL.md`, or the agent never learns the rest.

**قبل از diff، توکن‌های عمداً متفاوت را نرمال کن.** مسیر ریشه تنها تفاوت مجاز است؛ اگر نرمال نکنی، diff پر از نویز مسیر می‌شود و تفاوت محتوایی واقعی را نمی‌بینی. همان نرمال‌سازی را **دوطرفه** بزن: `sed 's|/opt/data/documents|$DOCLIB_ROOT|g'` روی **هر دو** نسخه، بعد `cmp` — خروجی خالی یعنی یکی‌اند.
**Normalize the deliberately-different tokens before diffing.** The root path is the only allowed difference; without normalizing, the diff is all path noise and you cannot see a real content difference. Normalize **both** copies the same way — `sed 's|/opt/data/documents|$DOCLIB_ROOT|g'` — then `cmp`; empty output means they match.

```bash
sed -n '/^## جریان ingest/,/^## پردازش انواع/p' template/SKILL.md \
  | sed 's|\$DOCLIB_ROOT|/opt/data/documents|g' > /tmp/tpl
sed -n '/^## جریان ingest/,/^## پردازش انواع/p' \
  /opt/data/skills/productivity/document-archive/SKILL.md > /tmp/live
diff /tmp/tpl /tmp/live && echo "ingest blocks identical"
```

**همگام‌سازی را در سطح بلوک انجام بده، نه فایل کامل.** استخراج بلوک از منبع، جایگزینی همان بلوک در مقصد، و حفظ تفاوت‌های محلی (مسیر، کلید) — کم‌ریسک‌تر از بازنویسی کل فایل است و بقیهٔ بخش‌ها را دست‌نخورده می‌گذارد.
**Sync at block level, not whole-file.** Extract the block from the source, replace the same block in the destination, preserve local differences (path, key) — lower risk than rewriting the file and it leaves every other section untouched.

**مرز بلوک را با پارسر آگاه‌به‌fence پیدا کن، نه با regex روی `^#`.** علامت `^#{1,3} ` داخل بلوک کد هم هست (کامنت bash مثل `# و شمارش قاعده‌ها`، یا عنوان مارک‌داون داخل نمونهٔ کد). اگر با regex ببری، بلوک را وسط کد می‌شکنی و fence باز می‌ماند — نتیجه: بقیهٔ فایل تا انتها داخل بلوک کد رندر می‌شود و هر تیتر بعدی ناپدید می‌شود. سنجهٔ فوری: تعداد ` ``` ` باید زوج بماند.
**Find block boundaries with a fence-aware parser, not a regex over `^#`.** Heading-shaped lines live inside code blocks (bash comments like `# and count the rules`, or markdown headings in an example). Slice on regex and you cut mid-fence; the closing fence is lost, everything after it renders as code, and every later heading disappears. Immediate check: the ` ``` ` count must stay even.

```python
# مرزها را با آگاهی از fence بشمار / count boundaries fence-aware
def split_blocks(text):
    chunks, cur, in_fence = [], [], False
    for line in text.split('\n'):
        if line.strip().startswith('```'): in_fence = not in_fence
        if not in_fence and re.match(r'^#{1,3} ', line):
            if cur: chunks.append('\n'.join(cur))
            cur = [line]
        else:
            cur.append(line)
    if cur: chunks.append('\n'.join(cur))
    return chunks
```

**بعد از هر همگام‌سازی، سه سنجه را با هم بگیر — تعداد تیتر، تعادل fence، و یکسانی بلوک قواعد سخت.** اگر تیترها برابر شدند ولی fence فرد بود، فایل شکسته است حتی وقتی diff تمیز به نظر می‌رسد. مقایسهٔ مجموعهٔ تیترهای دو نسخه بهترین تشخیص واگرایی است: تفاوت باید دقیقاً برابر استثناهای عمدی باشد، نه یکی بیشتر نه یکی کمتر.
**After every sync, take three measurements together: heading count, fence parity, and hard-rules block equality.** Equal headings with an odd fence count means the file is broken even though the diff looks clean. Comparing the two heading SETS is the sharpest drift detector: the difference must be exactly the intentional exceptions — no more, no fewer.

**`raw.githubusercontent.com` می‌تواند نسخهٔ کهنه را سرو کند؛ `git ls-remote` مرجع است.** بعد از push، اگر raw خطوط کمتری داد، push را خراب فرض نکن — `git ls-remote origin main` بزن و با `git rev-parse HEAD` مقایسه کن. برای دیدن محتوای واقعی یک کامیت از API استفاده کن: `curl -H "Accept: application/vnd.github.raw" "https://api.github.com/repos/<owner>/<repo>/contents/<path>?ref=<sha>"`.
**`raw.githubusercontent.com` may serve a stale edge; `git ls-remote` is authoritative.** After a push, if raw returns fewer lines, do not assume the push failed — run `git ls-remote origin main` and compare with `git rev-parse HEAD`. To read a commit's real content, go through the API: `curl -H "Accept: application/vnd.github.raw" "https://api.github.com/repos/<owner>/<repo>/contents/<path>?ref=<sha>"`.

```python
import pathlib
def block(text, start="## جریان ingest", end="## پردازش انواع"):
    i = text.index(start); j = text.index(end, i)
    return text[i:j]
src = pathlib.Path('template/SKILL.md').read_text(encoding='utf-8')
dst_p = pathlib.Path('/opt/data/skills/productivity/document-archive/SKILL.md')
dst = dst_p.read_text(encoding='utf-8')
dst_p.write_text(dst.replace(block(dst), block(src).replace('$DOCLIB_ROOT', '/opt/data/documents'), 1), encoding='utf-8')
```
```bash
awk '/^## قواعد سخت/,/^## زبان مراجع/' SKILL.md > /tmp/a
awk '/^## قواعد سخت/,/^## زبان مراجع/' /tmp/Hybrid_SQLiteFTS5-Karpathy_Wiki/template/SKILL.md > /tmp/b
diff /tmp/a /tmp/b && echo "hard rules in sync"
# و شمارش قاعده‌ها / and count the rules on each side
grep -cE '^[0-9]+\. \*\*' /tmp/a; grep -cE '^[0-9]+\. \*\*' /tmp/Hybrid_SQLiteFTS5-Karpathy_Wiki/AGENTS.md
```

### قاعدهٔ آینه — `template/` باید با آرشیو زنده یکی باشد / Mirror rule

ریپوی `Hybrid_SQLiteFTS5-Karpathy_Wiki` قالب قابل نصب است. `template/` در آن **آینهٔ** فایل‌های زندهٔ آرشیو است، نه نسخهٔ مستقل.
The `Hybrid_SQLiteFTS5-Karpathy_Wiki` repo is an installable template. Its `template/` is a **mirror** of the live archive files, not an independent copy.

| فایل زنده / Live file | آینه / Mirror |
|---|---|
| `$DOCLIB_ROOT/doclib.py` | `src/doclib.py` |
| `$DOCLIB_ROOT/SCHEMA.md` | `template/SCHEMA.md` |
| `$DOCLIB_ROOT/collections/*/COLLECTION.md` | `template/collections/*/COLLECTION.md` |
| `skills/.../document-archive/references/*.md` | `template/references/*.md` |
| `skills/.../document-archive/SKILL.md` | `template/SKILL.md` (تبدیل‌شده / transformed) |

**قاعده / Rule:** هر تغییر در یک فایل زنده → همان جلسه در آینه‌اش هم اعمال شود، بعد commit و push.
**Any change to a live file syncs to its mirror in the same session, then commit and push.**

**آینهٔ `COLLECTION.md` را فراموش نکن.** `template/collections/<name>/COLLECTION.md` تنها فایلی است که `setup.py` از مجموعه کپی می‌کند؛ اگر قاعدهٔ اعتبارسنجی را فقط در آرشیو زنده نوشتی، هر نصب تازه بدونش می‌آید. صفحات `wiki/sources/` در ریپو آینه **نمی‌شوند** — آن‌ها داده‌اند، نه قالب؛ تغییری در آن‌ها هیچ کامیتی نمی‌خواهد.
**Do not forget the `COLLECTION.md` mirror.** `template/collections/<name>/COLLECTION.md` is the only per-collection file `setup.py` copies; write a validation rule only in the live archive and every fresh install ships without it. `wiki/sources/` pages are **not** mirrored — they are data, not template, so editing one needs no commit.

**قبل از ادعای «آینه همگام است»، diff کن — از حافظه یا commit message نگو:**
**Before claiming the mirror is in sync, diff it — never report from memory or a commit message:**

```bash
cd /tmp/Hybrid_SQLiteFTS5-Karpathy_Wiki
diff -q src/doclib.py $DOCLIB_ROOT/doclib.py
diff -q template/SCHEMA.md $DOCLIB_ROOT/SCHEMA.md
for f in template/references/*.md; do
  diff -q "$f" /opt/data/skills/productivity/document-archive/references/$(basename "$f")
done
```

`git log` دروغ می‌گوید — یک commit می‌تواند فقط مستندات را بیاورد و کد را نه.
`git log` lies — a commit can carry docs and not the code.

**دو استثنای عمدی — اینها «ناهمگامی» نیستند / Two intentional exceptions — not drift:**

1. **بخش‌های نصب فقط در `template/`:** «اگر آرشیو هنوز نصب نشده» و «این آرشیو از کجا آمده» دستور `git clone` و `setup.py` دارند. برای آرشیو نصب‌شده بی‌معنی‌اند، برای کاربر جدید ضروری. **حذفشان نکن.**
2. **قواعد VitePress فقط در نسخهٔ زنده:** سه خطای بیلد و پیت‌فال `base` مخصوص تولید `docs/` است و به کار آرشیو مربوط نیست. **به `template/` منتقلشان نکن.**

**Install sections live only in `template/`:** they carry `git clone` and `setup.py` — meaningless for an installed archive, essential for a new user. **Do not delete them.**
**VitePress rules live only in the live copy:** the build errors and the `base` pitfall belong to `docs/` generation, not to archiving. **Do not copy them into `template/`.**

### سه خطای بیلد VitePress که همیشه برمی‌گردند / Three VitePress build errors that always recur

`npm run docs:build` قبل از push، و اگر شکست خورد این سه را به ترتیب چک کن — هر سه از محتوای markdown می‌آیند، نه از config:

1. **`<collection>` / `<table>` / `<token>` بیرون از بک‌تیک** → VitePress آن را کامپوننت Vue می‌بیند: `Element is missing end tag`. هر `<...>` که تگ HTML نیست را به `&lt;...&gt;` تبدیل کن یا داخل بک‌تیک بگذار.
2. **`**bold**` داخل بک-تیک** → پارس emphasis می‌شکند و صفحه ناقص رندر می‌شود. بولد را بیرون بک-تیک ببر.
3. **لینک به فایل بیرون از `docs/`** → VitePress فقط محتوای `docs/` را سرو می‌کند، پس ۴۰۴ می‌دهد. لینک را به URL گیت‌هاب بده، یا فایل را داخل `docs/` کپی کن.

1. **`<collection>` / `<table>` / `<token>` outside backticks** → parsed as a Vue component: `Element is missing end tag`. Escape to `&lt;...&gt;` or wrap in backticks.
2. **`**bold**` inside inline code** → breaks emphasis parsing and truncates the rendered page. Move the bold outside the backticks.
3. **Links to files outside `docs/`** → VitePress serves only `docs/`, so they 404. Point at a GitHub URL, or copy the file into `docs/`.

**بعد از بیلد موفق، `docs/.vitepress/dist/` را چک کن** که صفحات واقعاً ساخته شده‌اند — بیلد سبز با خروجی ناقص ممکن است.
**After a green build, check `docs/.vitepress/dist/`** that the pages actually exist — a green build with incomplete output is possible.

### پیت‌فال انتشار: `base` غایب در GitHub Pages / Deploy pitfall: missing `base`

بیلد سبز می‌شود، HTML بار می‌آید، ولی **هیچ CSS و هیچ لینک داخلی کار نمی‌کند**. GitHub Pages ریپوی پروژه را از زیرمسیر `/<repo>/` سرو می‌کند؛ بدون `base`، VitePress همه‌چیز را از ریشهٔ دامنه می‌سازد و همه ۴۰۴ می‌دهد. این خطای **بیلد** نیست، خطای **انتشار** است — پس هیچ‌کدام از سه مورد بالا نمی‌گیردش.
The build is green, the HTML loads, but **no CSS and no internal link works**. GitHub Pages serves a project repo from `/<repo>/`; without `base`, VitePress emits everything from the domain root and it all 404s. This is a **deploy** error, not a build error, so none of the three above catches it.

```js
// docs/.vitepress/config.mts — must match the repo name exactly
const base = '/<repo-name>/'
export default defineConfig({ base, cleanUrls: true })
```

**تشخیص در ۱۰ ثانیه:** یک دارایی از HTML زنده بگیر و کد وضعیتش را ببین. اگر `/assets/...` بدون پیشوند ریپو بود، همین است.
**Ten-second diagnosis:** pull one asset URL out of the live HTML and check its status. If it is `/assets/...` with no repo prefix, this is it.

```bash
curl -s https://<user>.github.io/<repo>/ | grep -o '/<repo>/assets/[^"]*' | head -1   # خالی = base غایب
```

**بعد از اصلاح، تا دیپلوی واقعی صبر کن** — ۳۰ تا ۹۰ ثانیه طول می‌کشد و تا آن موقع همان HTML قدیمی سرو می‌شود. حلقهٔ تأیید: هر ۲۰ ثانیه HTML زنده را بگیر و دنبال پیشوند ریپو بگرد؛ بعد کد وضعیت ۸ تا ۱۰ صفحهٔ داخلی + یک دارایی را چک کن. `200` روی صفحهٔ اصلی کافی نیست — صفحهٔ خالی هم `200` می‌دهد.
**After the fix, wait for the real deploy** — 30–90 seconds, during which the old HTML is still served. Verify in a loop: poll the live HTML for the repo prefix, then check status codes for 8–10 internal pages plus one asset. A `200` on the root is not enough — a blank page also returns `200`.

### بازبینی یکپارچگی جریان ingest در کل ریپو / Auditing ingest-flow consistency

وقتی کاربر می‌گوید «مراحل ingest را در همهٔ فایل‌ها چک کن»، این نه بررسی را به ترتیب بزن. هیچ‌کدام از حافظه یا از commit message — همه از دیسک.
When the user asks to check ingest steps across every file, run these nine checks in order. None from memory or a commit message — all from disk.

**اگر کاربر گفت «یک بار دیگر چک کن»، یعنی گذر قبلی ناقص بوده — دامنه را باز کن، نه همان grepها را تکرار.** گذر اول معمولاً محتوا را چک می‌کند (آیا `add` دوم هست؟) و شمارش واقعی هر فایل را نمی‌شمارد؛ گذر دوم است که واگرایی نسخه‌ها را پیدا می‌کند. پس در گذر دوم فایل‌هایی را باز کن که عنوانشان «ingest» نیست ولی دنبالهٔ دستور نشان می‌دهند، و **نسخهٔ نصب‌شده** را هم بسنج — نه فقط فایل‌های ریپو.
**If the user says "check again", the previous pass was incomplete — widen the net, do not re-run the same greps.** A first pass usually checks content (is the second `add` there?) and never counts the actual steps per file; the second pass is what finds the version divergence. So on the second pass, open files not titled "ingest" that still show a command sequence, and test the **installed** copy too — not just the repo files.

**۱. محتوا، نه شمارش.** اول ببین `add` دوم (ایندکس کردن صفحهٔ ویکی) در همهٔ روایت‌ها هست:
```bash
grep -rln "add.*wiki\|add.*صفحه" --include="*.md" . --exclude-dir=.git --exclude-dir=dist
```

**۲. شمارش سرفصل‌ها در هر فایل جدا.** عددی که فایل دربارهٔ خودش می‌گوید را با تعداد واقعی مقایسه کن. مرجع رسمی جریان `wiki/layer3/Ingest-Workflow.md` است (۱۰ مرحله) — اگر فایل دیگری فهرست مراحل کامل دارد، آن یک نسخهٔ موازی است و باید حذف شود، نه همگام:
```bash
for f in wiki/layer3/Ingest-Workflow.md template/SKILL.md \
         template/references/ingest-procedures.md docs/guide/ingest.md docs/fa/guide/ingest.md; do
  echo "$f: $(grep -c '^## Step\|^### Step\|^| [0-9]\|^[0-9]\.' "$f")"
done
```

**۳. ادعاهای عددی را جمع کن.** «eight-step»، «۸ مرحله»، «39 pages» — این‌ها بی‌صدا کهنه می‌شوند:
```bash
grep -rn "eight-step\|8 مرحله\|۸ مرحله\|nine-step\|9 مرحله\|ten-step\|10 مرحله\|39 pages\|30 pages" \
  --include="*.md" . --exclude-dir=.git --exclude-dir=dist --exclude-dir=node_modules
find wiki -name '*.md' | wc -l   # عدد واقعی
```

**۴. فایل تولیدشده را از دست‌نویس جدا کن.** `docs/reference/` با `tools/build_docs.py` از `wiki/` ساخته می‌شود؛ `docs/guide/` و `docs/fa/guide/` **دست‌نویس**‌اند و هیچ‌چیز آن‌ها را همگام نمی‌کند. پس هر اصلاح در `wiki/` باید **جداگانه** در ده فایل دست‌نویس (`guide/{ingest,cli,install,architecture}.md` × EN/FA) هم اعمال شود. تأیید:
```bash
python3 tools/build_docs.py && git status --porcelain docs/reference   # خالی = تولیدشده همگام است
```

**۴ب. ولی قبل از همگام‌کردن دستی، بپرس آیا آن صفحهٔ دست‌نویس اصلاً باید وجود داشته باشد.** همگام‌کردن دستی یک نسخهٔ تکراری، همان مشکلی را که تازه حل کردی یک لایه بالاتر بازمی‌سازد: صفحه‌ای که شش مرحله از نُه مرحله را با شمارش متفاوت تکرار می‌کند. اگر دلیل حذف یک صفحه «تکرار باعث واگرایی می‌شود» بود، تکرارِ باقی‌مانده را با ویرایش دستی زنده نگه ندار — یا حذفش کن، یا صریح بنویس «این خلاصه است، مرجع X است و در اختلاف آن برنده است» و فهرست مراحلش را بردار.
**4b. But before hand-syncing, ask whether that hand-written page should exist at all.** Hand-syncing a duplicate recreates, one layer up, the exact problem you just solved: a page carrying six of ten steps with different numbering. If the reason for deleting a page was "duplication causes drift", do not keep the surviving duplicate alive by hand-editing it — either delete it, or label it "this is a summary; X is the reference and wins on conflict" and strip its step list.

**۴ج. علت ساختاری وجود مسیر دست‌نویس را چک کن.** اگر `wiki/` هیچ صفحهٔ فارسی ندارد، `build_docs.py` هرگز نمی‌تواند `docs/fa/` را بسازد — پس آن مسیر مجبوراً دست‌نویس است و تا وقتی `wiki/fa/` ساخته نشود، هیچ‌وقت تولیدی نمی‌شود. این را در گزارش بگو، نه اینکه فقط «دست‌نویس است» را به‌عنوان واقعیت تحویل بدهی.
**4c. Check the structural reason the hand-written path exists.** If `wiki/` has no Persian pages, `build_docs.py` can never generate `docs/fa/` — so that path is necessarily hand-written and will stay that way until `wiki/fa/` exists. Say that in the report instead of delivering "it is hand-written" as a bare fact.

**۴د. حذف صفحه از `wiki/` صفحهٔ دست‌نویسِ هم‌نام را حذف نمی‌کند.** اگر `wiki/layer3/First-Ingest.md` را پاک کردی، `docs/guide/ingest.md` با عنوان `# First ingest` سر جایش می‌ماند و روی سایت منتشر می‌شود — کاربر همان را می‌بیند و می‌گوید «هنوز هست». قبل از گزارش «حذف شد»، فایل‌های دست‌نویس را هم با **عنوان** grep کن، نه فقط با نام فایل:
**4d. Deleting from `wiki/` does not delete the same-named hand-written page.** Delete `wiki/layer3/First-Ingest.md` and `docs/guide/ingest.md` keeps its `# First ingest` title and keeps shipping. The user sees it and says "it is still there". Before reporting "deleted", grep the hand-written files by **title**, not just filename:

```bash
grep -rn "^# First ingest\|First-Ingest" docs --include="*.md" --include=".mts" | grep -v docs/reference
```

**۵. ادعای فنی را با اجرا بسنج، نه با خواندن.** اگر فایلی می‌گوید «lint این را می‌گیرد»، همان سناریو را در یک آرشیو تازه بساز و ببین واقعاً می‌گیرد یا نه. در این ریپو دو ادعای غلط این‌طور پیدا شد: «`add` فقط `raw/` را قبول می‌کند» و «ترتیب معکوس را lint می‌بیند» — هر دو با تست رد شدند.

**Check the claim by running it, not by reading it.** If a file says "lint catches this", build that exact scenario in a fresh archive and see. Two false claims in this repo were found that way, both disproved by test.

**بعد از رد کردن یک ادعا، آن را بر اساس «مفهوم» grep کن، نه بر اساس جمله‌ای که اصلاح کردی.** ادعای غلط در فایل‌های دیگر با عبارت دیگری تکرار شده و همان‌جا می‌ماند. «`add` فقط `raw/` را قبول می‌کند» سه بار برگشت: یک بار در `AGENTS.md`، یک بار در `CLI-Reference.md` («must be inside `collections/<name>/raw/`»)، یک بار در `Err-Outside-Raw.md` («a directory … must also be inside `raw/`»). اصلاح فقط در فایلی که دیده بودی، دو نسخهٔ دیگر را زنده نگه می‌دارد.
**After disproving a claim, grep for it by CONCEPT, not by the sentence you fixed.** The same false claim restates itself in other files with different wording and survives. "`add` only accepts `raw/`" came back three times — `AGENTS.md`, `CLI-Reference.md` ("must be inside `collections/<name>/raw/`"), `Err-Outside-Raw.md` ("a directory … must also be inside `raw/`"). Fixing only the file you happened to see leaves the other copies alive.

```bash
grep -rn "inside .*raw/\|داخل .*raw/" --include="*.md" . --exclude-dir=.git --exclude-dir=dist
```

**۶. یک رویه = یک صفحه.** اگر دو صفحهٔ ویکی همان جریان را با شمارش متفاوت دارند، آن تکرار است — نه تقسیم کار. هر دو نسخه را نگه‌داشتن تضمین می‌کند که یک روز واگرا شوند (همین اتفاق باعث شد «هشت مرحله» در چهار فایل بماند و دو فایل در ترتیب `index.md` و `add` مخالف هم شوند). راه‌حل: مرجع را یکی کن، محتوای انحصاری صفحهٔ دیگر را به آن منتقل کن، صفحهٔ دوم را **حذف** کن، و هر صفحهٔ باقی‌مانده را وادار کن صریح بگوید «مرجع آن صفحه است و در اختلاف آن برنده است».

**One procedure = one page.** Two wiki pages carrying the same flow with different numbering is duplication, not division of labour — keeping both guarantees they diverge (that is how "eight steps" survived in four files and two files ended up disagreeing on whether `index.md` or `add` comes first). Collapse to one reference, move the other page's exclusive content into it, **delete** the second, and make every remaining page say explicitly that the reference wins.

**وقتی کاربر می‌پرسد «چرا هم X داریم هم Y؟» — ادعای تقسیم کار را از خود فایل‌ها بخوان، بعد تست کن که واقعاً برقرار است یا نه.** هر دو صفحه معمولاً در خط سومشان تقسیم کار را توضیح می‌دهند («این یکی آموزش است، آن یکی مرجع»). آن جمله را نقل کن، بعد نشان بده که در عمل نقض می‌شود: هر دو فهرست مراحل کامل دارند، با شمارش متفاوت. جواب درست دو بخش دارد — «دلیل طراحیشان این بود» و «ولی در واقعیت کار نمی‌کند، چون…». فقط بخش اول = توجیه وضع موجود، نه جواب.
**When the user asks "why do we have both X and Y?" — read the claimed division of labour from the files themselves, then test whether it actually holds.** Both pages usually state it in their third line ("this one is the tutorial, that one is the reference"). Quote it, then show where it breaks: both carry the full step list, with different numbering. A correct answer has two parts — "this was the design intent" and "but it does not hold, because…". Only the first part is a justification of the status quo, not an answer.

**۷. نسخهٔ ناقص از نسخهٔ تکراری خطرناک‌تر است.** بعد از یکی‌کردن مرجع، صفحاتی می‌مانند که «روایت» هستند و فقط چند مرحله را نشان می‌دهند. خطرناک‌ترین حالت: روایت مراحل ۱ تا ۴ را دارد و بعد مستقیم می‌پرد به `lint` — یعنی **دقیقاً مرحله‌ای را حذف کرده که بقیهٔ ریپو با هشدار پوشش می‌دهد** (`add` دوم). خواننده‌ای که فقط آن صفحه را دنبال کند، صفحه‌ای می‌سازد که `search` پیدایش نمی‌کند. پس در بازبینی، هر صفحه‌ای را که **دنبالهٔ دستور** نشان می‌دهد چک کن، نه فقط صفحاتی که عنوانشان «workflow» یا «ingest» است. روایت ناقص دو راه دارد: مرحلهٔ گم‌شده را اضافه کن، یا همان‌جا که می‌برد صریح بنویس «بقیهٔ مراحل در <مرجع>». سکوت ممنوع.
**A truncated copy is more dangerous than a duplicate.** After collapsing to one reference, narrative pages remain that show only a few steps. Worst case: the narrative covers steps 1–4 then jumps straight to `lint` — deleting exactly the step the rest of the repo warns about (the second `add`). A reader following only that page builds a page `search` cannot find. So audit **every page that shows a command sequence**, not just ones titled "workflow" or "ingest". A truncated narrative has two legal fixes: add the missing step, or say explicitly at the point where it stops "the rest is in <reference>". Silence is not one of them.

**۸. placeholderهای کهنه در بلوک دستور را grep کن.** `add <path-inside-raw/>` از همهٔ grepهای متنی رد می‌شود چون نه جمله است نه دستور واقعی — یک placeholder با کروشه. همین‌طور ادعاهای «چهار دستور» / «four commands» که مثل «هشت مرحله» بی‌صدا کهنه می‌شوند. هر دو را در همان گذر شمارش بگیر:
**Grep for stale placeholders in command blocks.** `add <path-inside-raw/>` slips past every prose grep — it is neither a sentence nor a real command, just an angle-bracket placeholder. Same for "four commands" style claims, which go stale exactly like "eight steps". Catch both in the same count pass:

```bash
grep -rn "inside-raw\|raw/>\|<path" --include="*.md" . --exclude-dir=.git --exclude-dir=dist
grep -rn "four commands\|چهار دستور\|N commands" --include="*.md" . --exclude-dir=.git --exclude-dir=dist
```

**۹. دو نسخهٔ `SKILL.md` را مرحله‌به‌مرحله با هم بسنج — و نسخهٔ نصب‌شده را هم.** بعد از یکی‌کردن مرجع، بزرگ‌ترین خطر این است که `template/SKILL.md` (که `setup.py` کپی می‌کند) از اسکیل زنده عقب بماند و **نصب تازه همان نسخهٔ ناقص را پخش کند**. `git status` تمیز این را نشان نمی‌دهد، چون اسکیل زنده بیرون از ریپو است.
**Diff the two `SKILL.md` copies step by step — and the installed one too.** After collapsing to one reference, the biggest risk is `template/SKILL.md` (which `setup.py` copies) falling behind the live skill, so **every fresh install ships the truncated version**. A clean `git status` does not reveal this — the live skill sits outside the repo.

```bash
# شمارش مرحله در هر سه نسخه — باید یکی باشند
for f in /opt/data/skills/productivity/document-archive/SKILL.md \
         /tmp/Hybrid_SQLiteFTS5-Karpathy_Wiki/template/SKILL.md; do
  echo "$f: $(sed -n '/^## جریان ingest/,/^## پردازش انواع/p' "$f" | grep -c '^[0-9]\.')"
done
# و نسخه‌ای که کاربر واقعاً می‌گیرد
rm -rf /tmp/probe && python3 src/setup.py --root /tmp/probe --skip-install >/dev/null 2>&1
echo "installed: $(sed -n '/^## جریان ingest/,/^## پردازش انواع/p' /tmp/probe/SKILL.md | grep -c '^[0-9]\.')"
grep -c 'show <file_id>' /tmp/probe/SKILL.md   # مرحلهٔ حیاتی که بی‌صدا حذف می‌شود
```

**هم‌شماره بودن کافی نیست — محتوا را هم بسنج.** دو فهرست می‌توانند هر دو ۱۰ مرحله باشند و یکی `search`+`show` داشته باشد و دیگری «گزارش به کاربر» اضافه کرده باشد. مرحله‌ها را کنار هم بچین (`grep '^[0-9]\.'` روی هر دو) و تفاوت را نام ببر. مرحله‌ای که در مرجع هست و در قالب نیست، **حذف بی‌صدا** است؛ مرحله‌ای که در قالب هست و در مرجع نیست، **افزودهٔ محلی** است — دومی را از فهرست بیرون ببر (مثلاً «گزارش به کاربر» جای آن زیر فهرست است، نه مرحلهٔ ۸).
**Matching counts is not enough — compare content.** Two lists can both have ten steps while one carries `search`+`show` and the other added "report to user". Lay them side by side and name the difference. A step in the reference but missing from the template is a **silent deletion**; a step in the template but not the reference is a **local addition** — move it out of the list (e.g. "report to user" belongs below the list, not as step 8).

**قاعدهٔ همگام‌سازی دوطرفه است.** «هر تغییر در قالب → در زنده هم اعمال شود» نیمی از کار است؛ نیمهٔ دیگر: هر تغییر در زنده → همان جلسه در قالب. اگر فقط یک جهت را چک کنی، اسکیل زنده جلو می‌افتد و قالب عقب می‌ماند — و همان نسخهٔ عقب‌مانده است که نصب می‌شود.
**The sync rule is bidirectional.** "Any change to the template → apply to live" is half of it; the other half: any change to live → the template in the same session. Check one direction only and the live skill runs ahead while the template falls behind — and the one that falls behind is the one that gets installed.

### حذف یک صفحه — سه جا باید پاک شود / Deleting a page — three places to clean

`tools/build_docs.py` فقط **کپی می‌کند**، حذف نمی‌کند. فایل تولیدشده در `docs/reference/` بعد از حذف منبعش باقی می‌ماند و سایت همچنان صفحهٔ مرده را سرو می‌کند. بعد از هر حذف، به ترتیب:
`tools/build_docs.py` only **copies** — it never deletes. The generated file in `docs/reference/` survives its source and the site keeps serving a dead page. After any deletion, in order:

```bash
rm wiki/<path>.md docs/reference/<path>.md   # ۱. منبع + کپی تولیدشده
python3 tools/build_docs.py                  # ۲. بازگشت به حالت همگام
grep -rn "<Page-Name>" --include="*.md" . --exclude-dir=.git --exclude-dir=dist --exclude-dir=node_modules
```

سپس هر ارجاع باقی‌مانده را در `Home.md`، `_Sidebar.md`، و صفحه‌هایی که به آن لینک می‌دادند اصلاح کن — و **شمارش صفحه‌ها را در `Home.md` و `README.md` هم به‌روز کن** (این دو عدد را از خودشان می‌گویند و کهنه می‌مانند). تأیید نهایی:
Then fix every remaining reference in `Home.md`, `_Sidebar.md`, and the pages that linked to it — and **update the page counts in `Home.md` and `README.md`**, which state their own totals and go stale. Final check:

```bash
python3 - <<'EOF'
import pathlib, re
src = {p.stem for p in pathlib.Path('wiki').rglob('*.md')}
ref = {p.stem for p in pathlib.Path('docs/reference').rglob('*.md')}
print("stale in docs/reference:", sorted(ref - src))
EOF
for p in $(find wiki -name '*.md'); do
  python3 -c "import re,sys,pathlib; ..." "$p"   # یا از اسکریپت لینک‌شکن بالا استفاده کن
done
```

گزارش «صفحه حذف شد» بدون این سه بررسی، ادعای بی‌شاهد است (قاعدهٔ ۸).
Reporting "the page is deleted" without these three checks is an unsupported claim (rule 8).

### قاعده: هیچ مسیر مطلقی در دستورهای قالب / Rule: no absolute path in a template command

قالب سه لایه دارد — `template/SKILL.md`، `template/SCHEMA.md`، `template/references/*.md` — و در هر سه `/opt/data/documents` با `$DOCLIB_ROOT` جایگزین می‌شود؛ یعنی هر دستور منتشرشده `python3 $DOCLIB_ROOT/doclib.py …` است. تولید مکانیکی، نه دستی: `sed 's|/opt/data/documents|$DOCLIB_ROOT|g'` روی نسخهٔ زنده، بعد بازبینی دستورها.
**سنجه / Test:** `bash tools/check_portability.sh` (در ریپو) — باید «0 absolute command paths» بدهد؛ هر بازمانده یعنی فایل از زنده بازتولید نشده یا دستی ویرایش شده. الگو عمداً داخل اسکریپت است، نه در متن، وگرنه grep خودش را پیدا می‌کند.
**نصب‌کننده / Installer:** `setup.py` در پایان `export DOCLIB_ROOT=<root>` را چاپ می‌کند. بدون آن `$DOCLIB_ROOT` خالی است و دستور به `python3 /doclib.py` تبدیل می‌شود — همان شکست، با ظاهر تازه. راه دوم: `doclib.py` وقتی `DOCLIB_ROOT` نباشد ریشه را از پوشهٔ خودش می‌گیرد، پس `cd <root> && python3 doclib.py …` بی‌export هم کار می‌کند.

## قرارداد صفحه ویکی / Wiki Page Contract

**قاعده برتری منابع / Source precedence:** `SKILL.md` تنها منبع حقیقت است. `references/*.md` فقط دانش تکمیلی‌اند؛ در تناقض، `SKILL.md` برنده است. اگر تناقض واقعی و مهم بود، از کاربر بپرس — حدس نزن و آخرین فایل خوانده‌شده را مبنا نگیر.
**Source precedence:** `SKILL.md` is the single source of truth. `references/*.md` are supplementary; on conflict `SKILL.md` wins. On a real conflict, ask the user — never let "last file read" silently win.

**هشدار کهنگی مراجع / Reference staleness:** بعد از هر تغییر در `SKILL.md`، مراجع مرتبط را همان جلسه همگام کن. نشانهٔ کهنگی: یک بلوک در `SKILL.md` کامل است ولی معادلش در `references/` ناقص یا با ترتیب متفاوت — مثلاً فهرست مراحل ingest یا قاعدهٔ `index.md`. قبل از اتکا، مرجع را با بخش مربوط مقایسه کن و در اختلاف `SKILL.md` را اجرا کن.
**Staleness:** whenever `SKILL.md` changes, sync the related `references/` file in the same session. Symptom of drift: a block is complete in `SKILL.md` but thin or differently ordered in `references/` (ingest step order, simplified `index.md` rules). Compare before relying; on disagreement follow `SKILL.md`.

**دو قرارداد، نه یکی / Two contracts, not one:** قرارداد شش‌بخشی بالا برای `sources/` است. صفحات `entities/` و `concepts/` قرارداد جدا دارند — چارچوب پنج‌بخشی (عنوان کانونیک، یک خط، `## خلاصه`، `## منابع` با ≥۱ لینک **صفحهٔ منبع**، `## مرتبط`) + بدنهٔ آزاد ۲ تا ۵ بخش + `## نام‌ها و املای دیگر` اجباری در entity چندنام + بدون frontmatter. متن کامل: `SCHEMA.md` → «قرارداد صفحهٔ موضوعی». هر بار که صفحهٔ موضوعی می‌سازی، همان قرارداد را اجرا کن، نه قرارداد `sources/` را.
**Two contracts:** the six-section contract above governs `sources/`. `entities/` and `concepts/` follow a different one — a five-part frame plus a free body, `## Variants` mandatory on a multi-name entity, and no frontmatter. Canonical text: `SCHEMA.md` → "Topic Page Contract". Apply that one when writing a topic page, not the `sources/` one.

### قاعده ویرایش مراجع / Reference Editing Rule

فایل مرجع جدید نساز و فایل موجود را **بدون درخواست کاربر** تغییر نده. اگر دیدی جزئیاتی در مرجع جا افتاده: اول به کاربر بگو (چه فایل، چه محتوا، چرا)، تأیید بگیر، بعد بنویس. `SKILL.md` تنها مرجعی است که خودت نگه می‌داری؛ `references/` با اجازهٔ کاربر رشد می‌کند.
Do not create reference files or restructure `references/` unprompted — propose the exact change (file, content, reason), get approval, then write.

**بازنویسی کامل مرجع موجود را با `write_file` انجام بده، نه `patch`.** ابزار `write_file` روی فایل مرجعی که در همین نوبت کامل خوانده نشده رد می‌شود (`stale_write_blocked`)؛ حتی خواندن صفحه‌ای (`offset`/`limit`) هم کافی نیست. الگوی کارآمد: `read_file` بدون `limit` (کل فایل) → `write_file` یک‌جا. اگر باز هم رد شد، نوشتن با پایتون در `browser_exec` کار می‌کند. قبل از هر بازنویسیِ دسته‌ای، `cp -r references /tmp/refs_backup_$(date +%s)` بگیر — برگشت‌پذیر بمان.
**Rewrite an existing reference with `write_file`, not many `patch` calls.** `write_file` refuses a file not fully read in the same turn (`stale_write_blocked`); a paginated read does not satisfy it. Read the whole file (no `limit`) then write once. If it is still refused, writing from Python in `browser_exec` works. Snapshot with `cp -r` before a batch rewrite so you can roll back.

**ترتیب امن / Safe order:** اول مرجع را **کامل** کن (تکرار با `SKILL.md` این مرحله مجاز است)، بعد اگر خواستی بلوک تکراری را از `SKILL.md` به لینک خلاصه کن — و آن خلاصه‌سازی تأیید جداگانه لازم دارد. برعکسش (حذف از `SKILL.md` قبل از کامل‌شدن مرجع) دانش را از دست می‌دهد.
**Safe order:** fill the reference in completely first (duplication with `SKILL.md` is fine at that stage), then — with separate approval — collapse the now-duplicated block in `SKILL.md` to a pointer. Never delete from `SKILL.md` before the reference is complete.

**هر فایل در `references/` باید در Reference Map درج شود.** فایلی که در نقشه نیست عملاً مرده است (هیچ‌وقت خوانده نمی‌شود). بعد از افزودن/حذف مرجع، نقشه را همان جلسه آپدیت کن و با `grep -c "<filename>" SKILL.md` بررسی کن که هر فایل حداقل یک ارجاع دارد.
**Every file in `references/` must appear in the Reference Map.** An unlisted file is dead — never read. Update the map in the same session; verify with `grep -c "<filename>" SKILL.md` that each file has at least one hit.

هر صفحه در `wiki/sources/` باید داشته باشد / Every page in `wiki/sources/` must have:
`# عنوان` / `# Title` · `> یک‌خط` / `> One-line` · `## خلاصه` / `## Summary` · `## محتوا` / `## Content` · `## منابع` / `## Sources` · `## مرتبط` / `## Related`.

- مسیر نسبی از محل فایل: `../entities/x.md` و `../../raw/files/y.pdf`
   Relative paths from file location
- `## منابع` اجباری است — نبودش = «صفحه بی‌منبع» در lint
   `## Sources` mandatory — missing = "no sources" in lint
- `index.md` **باید** به همه صفحات `sources/` لینک بدهد — تنها نجات‌دهنده از یتیمی
   `index.md` **must** link all `sources/` pages — only escape from orphan status
- بخش `مرتبط` همان چیزی است که ویکی را ویکی می‌کند؛ بدون آن هر صفحه یک جزیره است
   `## Related` is what makes wiki a wiki; without it every page is an island

ساختار کامل در `SCHEMA.md` → «قرارداد صفحه ویکی».
Full structure in `SCHEMA.md` → "Wiki Page Contract".

## نکات فنی مهم / Technical Notes

**قاعدهٔ تک‌منبعی برای فهرست‌ها و رویه‌ها / one source per list and per procedure:** فهرست قواعد سخت فقط در `SKILL.md` کامل است. هر فایل دیگر (`AGENTS.md`، صفحات ویکی) باید یا به آن ارجاع بدهد یا صریح بگوید «فهرست کامل آنجاست». دو فهرست ناقص که هر کدام چند مورد دارند، دیر یا زود واگرا می‌شوند — یک قاعده (`index.db` دوریختنی) فقط در `AGENTS.md` بود و در اسکیل نبود. همین برای **رویه** هم صادق است: یک صفحهٔ مرجع برای جریان ingest، بقیه فقط ارجاع.
**One source per list and per procedure:** the complete hard-rules list lives only in `SKILL.md`. Every other file must point at it or say so explicitly. Two partial lists drift apart — one rule existed only in `AGENTS.md` and never reached the skill. The same holds for a **procedure**: one reference page for the ingest flow, everything else points at it.

- **`rel_path_of()` دو شاخه دارد:** مسیر داخل `raw/` نسبت به `raw/` ذخیره می‌شود (`files/x.pdf`)، و مسیر دیگر داخل مجموعه نسبت به ریشهٔ مجموعه (`wiki/sources/x.md`). پس `add` روی صفحهٔ ویکی کار می‌کند و **باید** بزنی — وگرنه صفحه در `search` پیدا نمی‌شود.
   **`rel_path_of()` has two branches:** inside `raw/` it stores relative to `raw/`, elsewhere inside the collection relative to the collection root. So `add` works on a wiki page and **must** be run on it, or `search` cannot find the page.
- **`add` روی پوشه هم کار می‌کند و محدود به `raw/` نیست.** تست شده: `add` روی `collections/<c>/wiki/concepts/` هم می‌پذیرد و فایل‌ها را ایندکس می‌کند. هر مستندی که می‌گوید «پوشه هم باید داخل `raw/` باشد» غلط است.
   **`add` accepts a directory too, and directories are not limited to `raw/`.** Tested: `add` on `collections/<c>/wiki/concepts/` indexes the files inside it. Any doc claiming a directory must also sit under `raw/` is wrong.
- **مسیر ریشه / Root path:** `DOCLIB_ROOT`، وگرنه پوشهٔ خود `doclib.py` (`Path(__file__).parent`) — هر نصب هر جا بدون export کار می‌کند. روی این ماشین همان `/opt/data/documents` است و پوشهٔ اسناد کنار `HOME` نیست (`HOME=/opt/data/home`).
   Not beside `HOME` (`HOME=/opt/data/home`).
   > `/opt/data/documents` در این فایل ریشهٔ همین ماشین است. برای نصب جای دیگر `DOCLIB_ROOT` را ست کن؛ `doclib.py` وقتی آن را نبیند ریشه را پوشهٔ خودش می‌گیرد، پس `python3 doclib.py` از ریشهٔ آرشیو هیچ متغیری لازم ندارد. نسخه‌های قابل حمل (ریشه = `$DOCLIB_ROOT`) در `template/SKILL.md`، `template/SCHEMA.md` و `template/references/*.md` هستند.
   > `/opt/data/documents` in this file is this machine's root. For an archive installed elsewhere set `DOCLIB_ROOT`; `doclib.py` also defaults to its own directory, so `python3 doclib.py` from the archive root needs no variable at all. The portable copies (root replaced by `$DOCLIB_ROOT`) are `template/SKILL.md`, `template/SCHEMA.md` and `template/references/*.md`.
- **نرمال‌سازی فارسی / Persian Normalization:** ذخیره با `normalize()`، ایندکس با `match_fold()`. دومی تهاجمی‌تر است تا «تأخیر» == «تاخیر» و «مسئول» == «مسیول».
   Storage via `normalize()`, indexing via `match_fold()`. Latter aggressive: "تأخیر" == "تاخیر", "مسئول" == "مسیول".
- **`fts_key`** ستون جداگانه در `chunks` است که فرم fold‌شده را نگه می‌دارد — FTS روی آن ایندکس می‌شود، ولی نمایش از `text` اصلی می‌آید.
   Separate `fts_key` column in `chunks` holds folded form — FTS indexes it, display uses original `text`.
- **ابزار تأییدشده را برای بار دوم با فرض «خراب است» عوض نکن.** وقتی یک کتابخانه قبلاً جواب داده (مثلاً فونت فارسی روی نمودار)، اولین فرض عوض‌کردنش نیست؛ فرض درست این است که لایهٔ *خودت* خراب است. یک جلسه صرف تعویض فونت شد که مشکل واقعی دو بار bidi بود — و بدتر: راهنمای مرجع هم با همان فرض غلط بازنویسی شد. علائم را از داده بگیر (همبستگی، پوشش گلیف، شمارش)، نه از احساس «حالا باید درست باشد».
   **Do not replace a tool that already worked on the assumption it is broken.** When a library has produced output before (e.g. a Persian font on a chart), the first hypothesis is not "replace it" — it is "my own layer is wrong". One session went to swapping fonts when the real fault was double-bidi, and worse, the reference recipe was rewritten carrying the same wrong assumption. Get the signal from data (correlation, glyph coverage, counts), not from the feeling that it must be right now.
- ارقام فارسی/عربی در ذخیره به لاتین تبدیل می‌شوند؛ جستجوی «۹۲۲۰» و «9220» هر دو کار می‌کند.
   Persian/Arabic digits → Latin in storage; search works with "۹۲۲۰" and "9220" alike.
- **ارقام فارسی در ویکی:** هر دو صورت عددی را بنویس — `۱۰ (10)` — چون `match_fold` ارقام را تبدیل می‌کند ولی **کلمات عددی را نه** (`ده` جدای از `۱۰` است). تکیه بر `۱۰ ابزار (ده ابزار)` اشتباه است: تست نشان داد `۱۰ ابزار` پیدا نشد.
   **Persian digits in wiki pages:** write both numeral forms — `۱۰ (10)`. `match_fold` converts digits but not number words, so the word form (`ده`) is not a substitute.
- DOCX خراب → fallback به استخراج خام XML (تابع `_docx_raw_xml`).
   Corrupt DOCX → fallback to raw XML extraction (`_docx_raw_xml`).
- **هنگام توضیح مکانیزم دیتابیس، ساختار را از خود دیتابیس بخوان، نه از حافظه.** نام جدول، ستون‌ها، و ترتیب اتصال‌ها سه بار پشت سر هم غلط گفته شد. `PRAGMA table_info(<table>)` + `SELECT sql FROM sqlite_master` + `PRAGMA index_list` بزن و بعد توضیح بده. اگر کاربر گفت «دوباره چک کن»، یعنی توضیح قبلی غلط بوده — همان لحظه دیتابیس را بخوان، نه اینکه همان روایت را بازگو کنی.
   **To explain the DB mechanism, read the schema from the database, not from memory.** Table names, columns, and JOIN keys were each stated wrong in successive turns. Run `PRAGMA table_info(<table>)`, `SELECT sql FROM sqlite_master`, `PRAGMA index_list` first. If the user says "check again", assume the previous explanation was wrong and read the DB.
- **یک تشخیص را بدون شاهد قابل‌اندازه‌گیری به کاربر تحویل نده.** «حالا باید درست شود» تشخیص نیست. قبل از ادعای «مشکل حل شد»، یک سنجه روی خروجی واقعی بگیر (همبستگی دو تصویر، شمارش ردیف، پوشش گلیف) و همان را نشان بده. در این جلسه دو بار «درست شد» گفته شد و هر دو غلط بود، چون شاهد فقط چشمی بود.
   **Never hand the user a diagnosis without a measurable signal.** "It should work now" is not a diagnosis. Before claiming "fixed", take a measurement on the real output (two-image correlation, row counts, glyph coverage) and show it. Twice in one session "fixed" was reported and both were wrong, because the only evidence was eyeballing.

## گزارش وضعیت به کاربر — بدون تغییر / Status Reporting — Read-Only

**اول تشخیص بده کدام حالت است / Decide which mode first:**

| کاربر گفت / User said | جواب / Answer |
|---|---|
| «فقط جواب» / «فقط سؤال جواب بده» / «کاری انجام نده» | **کوتاه: یک تا سه خط.** بدون جدول چندبخشی، بدون بخش‌بندی، بدون سؤال تصمیم پایانی. اگر جواب ادعای فنی است، اول چک کن، بعد کوتاه بگو. |
| «گزارش بده» / «بررسی کن و گزارش بده» | گزارش کامل طبق شش قاعدهٔ زیر، با سؤال تصمیم شماره‌دار در پایان. |
| «پیشنهاد بده» / «راهکارت چیه؟» | ارزیابی صریح پیشنهاد کاربر (کجا درست است، کجا مسدودکننده دارد) + جدول تصمیم + سؤال شماره‌دار. |

**شکل پیشنهاد اصلاح / Shape of a fix proposal.** وقتی کاربر می‌گوید «پیشنهاد اصلاح بده ولی بدون تأیید کاری نکن»، این پنج بخش را به ترتیب بده — نه کمتر، نه با ترتیب دیگر:
When the user says "propose a fix but do nothing without approval", deliver these five parts in this order:

1. **یک تغییر = یک بلوک.** متن دقیق قبل/بعد، آمادهٔ اعمال. اگر متن از نسخهٔ دیگری در همان ریپو می‌آید، بگو «این را از خودم نساختم، نسخهٔ اثبات‌شدهٔ X است».
   **One change = one block.** Exact before/after text, ready to apply. If the text comes from another file in the repo, say so — "not invented, it is the proven version from X".
2. **«چرا لازم است»** زیر هر تغییر، با اشاره به قاعده‌ای که نقض می‌شود (قاعدهٔ سخت ۳، قاعدهٔ ۸…)، نه با «بهتر است».
   **Why it is needed**, tied to the rule it violates — not "it would be nicer".
3. **جدول نتیجهٔ مورد انتظار** — قبل/بعد برای هر فایل، شامل نسخهٔ نصب‌شده.
   **Expected-result table** — before/after per file, including the installed copy.
4. **«چیزی که پیشنهاد نمی‌کنم»** — صریح بگو چه کاری عمداً انجام نمی‌دهی و چرا (مثلاً «مرحلهٔ گزارش را به مرجع اضافه نمی‌کنم چون شمارش را به ۱۰ می‌برد و همه‌جا باید عوض شود»). این بخش بیشتر از بقیه اعتماد می‌سازد.
   **"What I am not proposing"** — state explicitly what you deliberately leave alone and why. This section builds more trust than the rest.
5. **هزینه** — چند ویرایش، چه تأییدی بعدش می‌زنی، و جملهٔ پایانی «منتظر تأییدت می‌مانم».
   **Cost** — how many edits, what verification follows, and end with "waiting for your approval".

**هرگز پیشنهاد را با اجرا قاطی نکن.** حتی وقتی مطمئنی تغییر درست است و کاربر قبلاً موارد مشابه را تأیید کرده، تا «انجام بده» نگیری دست نزن. تأیید قبلی برای مورد قبلی است، نه برای این یکی.
**Never mix proposal with execution.** Even when the change is obviously right and the user approved similar ones before, touch nothing until they say go. Prior approval covers the prior item, not this one.

**«فقط جواب» یعنی کوتاه، نه یعنی حدس بزن.** ادعای فنی را همان لحظه از دیسک/دیتابیس/تاریخچه تأیید کن، بعد در یک پاراگراف جواب بده.
**"Just answer" means short, not guessed.** Verify the technical claim first, then answer in one paragraph.

**وقتی کاربر پیشنهاد تو را با یک سؤال به چالش می‌کشد («اگر X ملاک باشد بهتر نیست؟»)، نه تأیید کن نه رد — دو سؤال را از هم جدا کن.** این سؤال‌ها معمولاً یک مفهوم را در دو نقش قاطی می‌کنند. جواب درست: «به‌عنوان A نه، به‌عنوان B بله» و بعد یک جملهٔ مکانیسم برای هر کدام. اگر فقط تأیید کنی، پیشنهاد غلط را پذیرفته‌ای؛ اگر فقط رد کنی، بخش درستِ حرف کاربر را از دست داده‌ای — و کاربر همان را می‌خواسته.
**When the user challenges your proposal with a question ("wouldn't X be better?"), neither agree nor refuse — split the two questions.** These questions usually conflate one concept in two roles. The right answer is "not as A, but yes as B", then one mechanism sentence for each. Agreeing wholesale accepts a wrong proposal; refusing wholesale discards the correct half of what the user said — which is the half they wanted.

کاربر غالباً می‌گوید «فقط گزارش بده، منتظر تأیید من بمون». در این حالت:
The user often says "just report, wait for my approval". In that case:

1. **اول ساختار را از دیسک بخوان، بعد گزارش بده.** فهرست فایل‌ها، `git ls-files`، `diff`، `wc -l` — نه از حافظه.
   **Read the structure from disk first** — `git ls-files`, `diff`, `wc -l` — not from memory.
2. **فهرست کامل بده، نه نمونه.** اگر ۶ فایل کهنه است، هر ۶ را نام ببر. جا انداختن یک فایل در گزارش بدتر از گزارش ندادن است.
   **Give the complete list.** Missing one file is worse than no report.
3. **بعد از هر گزارش، سؤال تصمیم صریح بپرس** — گزینه‌ها را شماره‌گذاری کن (الف/ب/ج) و مشخص کن کدام را توصیه می‌کنی و چرا.
   **End every report with explicit numbered decision questions** and say which you recommend.
4. **حتی وقتی «فقط جواب» می‌خواهد، اگر جواب یک ادعای فنی است، اول چک کن.** جملهٔ «فقط جواب» مجوز حدس زدن نیست.
   **Even when the user says "just answer", verify first if the answer is a technical claim.** "Just answer" is not permission to guess.
5. **سؤال «این را از کجا می‌دانی / چطور ساختی» → از تاریخچه بخوان، نه از حافظه.** `git log --reverse --format='%h %ad %s' --date=iso` و `git ls-tree -r --name-only <first-commit>` بزن و دقیق بگو کدام فایل **کپی** شد و کدام را **نوشتی**.
   **"How do you know / how did you build this" → read the history, not memory.** Run `git log --reverse` + `git ls-tree -r <first-commit>` and state exactly which files were **copied** from a live source and which you **authored**.
6. **پیش از ادعای «این را می‌توان دوباره ساخت»، منبع را نام ببر.** فایل‌های زنده در `/opt/data/documents/` و `skills/` هستند؛ `/tmp` و GitHub فقط کپی‌اند. صفحات ویکی/سایت (`Home.md`، `Architecture.md`، `CLI-Reference.md`، `docs/`) در هیچ منبع زنده‌ای نیستند و باید از روی همان منابع بازنویسی شوند — این را صریح بگو، نه اینکه القا کنی «همه‌چیز در repo است».
   **Before claiming "this can be regenerated", name the source.** Live files are in `/opt/data/documents/` and `skills/`; `/tmp` and GitHub are copies. The wiki/site pages exist in no live source and must be re-authored from those sources — say so explicitly instead of implying the repo holds everything.
7. **ادعایی که نمی‌توانی تأیید کنی را حذف کن، نه تکرار.** وقتی در حال بازنویسی یک سند هستی و به ادعایی می‌رسی که شاهدش را نداری («مجوز MIT» بدون فایل `LICENSE`، «۳۹ صفحه»، «۱۱ دستور»)، آن را از سند بردار و در گزارش صریح بگو چرا. تکرار یک ادعای تأییدنشده بدتر از حذف آن است — خواننده به آن اعتماد می‌کند و بعد کسی باید کشفش کند. همین برای عدد: هر عدد را همان جلسه از دیسک بشمار، نه از نسخهٔ قبلی سند.
   **Delete a claim you cannot verify; do not repeat it.** When rewriting a document and hitting a claim with no evidence ("MIT license" with no `LICENSE` file, "39 pages", "11 commands"), remove it and say why in the report. Repeating an unverified claim is worse than deleting it — the reader trusts it and someone has to discover it later. Same for numbers: count every one from disk in the same session, never from the previous version of the document.

## افزودن مجموعه جدید / Adding New Collection

با کاربر تأیید بگیر، بعد:
Confirm with user, then:

```bash
mkdir -p /opt/data/documents/collections/<new-name>/{raw/{files,web,audio,images},wiki/{sources,entities,concepts}}
```

و `COLLECTION.md`، `wiki/index.md`، `wiki/log.md` بساز (از مجموعه‌های موجود الگو بگیر).
Create `COLLECTION.md`, `wiki/index.md`, `wiki/log.md` (copy from existing collections).
