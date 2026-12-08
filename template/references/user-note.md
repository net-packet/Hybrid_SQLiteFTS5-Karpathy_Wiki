# یادداشت شخصی / Personal Note (user-note)

> مسیر جدا برای جمله‌هایی که **منبعشان خود کاربر** است — نه کتاب، نه سند.
> Separate path for sentences whose **source is the user** — not a book, not a document.
>
> در تناقض با `SKILL.md`، **`SKILL.md` برنده است**. / In conflict with `SKILL.md`, **`SKILL.md` wins.**
>
> اگر منبع کتاب است → `references/living-source.md`. / If the source is a book → `living-source.md`.

## تعریف / Definition

کاربر می‌گوید «منبع این جمله یادداشت خودم است». این **دومین استثنای** قاعدهٔ «هرگز `raw/` را تغییر نده» است — فایل `raw/files/User-Note-*.md` فقط **append** می‌شود.
The user says the sentence's source is their own note. This is the **second exception** to "never modify `raw/`" — the `raw/files/User-Note-*.md` file is **append-only**.

**تفاوت با `user-reading`:** آن یکی نقل‌قول از کتاب با ارجاع صفحه است؛ این یکی جملهٔ خود کاربر — بدون نویسنده، بدون صفحه، با تاریخ.
**Difference from `user-reading`:** that one is a book quote with a page reference; this one is the user's own sentence — no author, no page, dated.

## جایگاه / Placement

**`user-note` یک نوع منبع است، نه یک مجموعه.** در هر مجموعه‌ای می‌نشیند:
**`user-note` is a source type, not a collection.** It lives in any collection:

| جمله دربارهٔ… | مجموعه | فایل |
|---|---|---|
| نگهداشت، PM، MTBF | `maintenance-learning` | `User-Note-maintenance-notes.md` |
| کار اداری، بودجه، قرارداد | `office-works` | `User-Note-office-notes.md` |
| AI، مدل، پرامپت | `ai-learning` | `User-Note-ai-notes.md` |

**یک دفتر به ازای هر مجموعه** — همهٔ یادداشت‌های شخصی آن مجموعه در یک فایل، با `q-NNN` و تاریخ.
**One notebook per collection** — all that collection's personal notes in one file, with `q-NNN` and a date.

## جریان اجباری (۵ مرحله) / Mandatory Flow

### ۱. تشخیص مجموعه / Collection

از موضوع جمله تشخیص بده و **اعلام کن**، با یک خط دلیل. مثال: «می‌گذارم در `maintenance-learning` — دربارهٔ PM است.»
Decide from the sentence's topic and **state it**, with one line of reasoning.

**فقط اگر از جمله معلوم نبود بپرس:** «این یادداشت دربارهٔ کدام موضوع است؟»
**Ask only if the sentence does not decide it.**

**مجموعهٔ جدید فقط با تأیید صریح کاربر ساخته می‌شود.** اگر در هیچ‌کدام جا نگرفت، پیشنهاد بده و منتظر تأیید بمان.
**A new collection is created only with the user's explicit approval.**

### ۲. دفتر موجود؟ / Notebook exists?

```bash
python3 /opt/data/documents/doclib.py note-list
python3 /opt/data/documents/doclib.py search "<کلیدواژه>"
```

- **هست** → `note-add` به همان دفتر. **بدون پیش‌نمایش مجدد.**
- **نیست** → برو به مرحلهٔ ۳.
- **Exists** → `note-add` to that notebook. **No re-preview.**
- **Does not exist** → go to step 3.

**هرگز از کاربر نپرس «این دفتر از قبل هست یا نه».** این کار توست.
**Never ask the user whether the notebook already exists.** That is your job.

### ۳. پیش‌نمایش / Preview

```
📝 پیش‌نمایش یادداشت شخصی / Personal Note Preview

منبع / Source       یادداشت شخصی (<نام کاربر>)
مجموعه / Collection <تشخیص تو + دلیل>
زبان / Language     <تشخیص>
نام فایل / Filename User-Note-<slug>.md
صفحه ویکی / Wiki    wiki/sources/user-note-<slug>.md

جمله:
«<متن یادداشت>»
```

### ۴. تأیید / Confirm

**تا «تأیید» نگرفتی، هیچ فایلی نساز.** / **Create nothing before "approved".**

> **تأیید انتخاب نوع ≠ تأیید پیش‌نمایش.** اگر گزینه‌ها را با حرف شمردی و کاربر فقط حرف را زد، او **نوع** را تأیید کرده، نه این جدول را.

### ۵. ساخت / Create

**بدون تأیید صریح اجرا نکن.** / **Do not run without explicit approval.**

```bash
python3 /opt/data/documents/doclib.py note-new <slug> --title "<عنوان دفتر>" --lang fa -c <collection>
python3 /opt/data/documents/doclib.py note-add <slug> -q "<متن یادداشت>" -t "<موضوع>" -c <collection>
```

`note-new` → فایل خام + صفحهٔ ویکی + ردیف `index.md`. `note-add` → نقل‌قول بعدی + ایندکس مجدد خودکار.
`note-new` → raw file + wiki page + `index.md` row. `note-add` → next quote + automatic reindex.

### نقل‌قول بعدی / Subsequent quotes

`note-add` مستقیم، بدون پیش‌نمایش مجدد (مرحلهٔ ۲ را اجرا کن؛ اگر دفتر نبود، اول `note-new`).
Run `note-add` directly, no re-preview (run step 2; if no notebook, `note-new` first).

## «هیچ فایل یادداشتی از پیش ساخته نمی‌شود» / No Note File Is Ever Pre-Created

**هیچ `User-Note-*.md` ساخته نمی‌شود** تا وقتی:
**No `User-Note-*.md` is created** until:

1. کاربر گفته باشد منبع این جمله یادداشت خودش است، **و**
2. پیش‌نمایش را تأیید کرده باشد.

داشتن قاعده در اسکیل ≠ ساختن فایل. ردیف جدول Source Gate فقط **دانش** است، نه ساخت.
Having the rule in the skill ≠ creating the file. The Source Gate table row is **knowledge**, not creation.
مثل `User-Reading-*` که تا کاربر نگوید «کتاب X را شروع کردم» ساخته نمی‌شود.
Just like `User-Reading-*`, which is not created until the user says "I started book X".

## مجاز و ممنوع / Allowed vs Forbidden

| عمل / Action | مجاز / Allowed |
|---|---|
| افزودن `q-NNN` جدید / Add new `q-NNN` | ✅ |
| اصلاح غلط تایپی در `q-NNN` / Fix typo | ✅ با `**اصلاح:** <تاریخ>` |
| افزودن فیلد خالی frontmatter / Add empty field | ✅ |
| حذف یادداشت / Delete note | ❌ — `**لغو:** دلیل` بنویس |
| تغییر فیلد موجود frontmatter / Modify existing field | ❌ |
| شماره‌گذاری مجدد `q-NNN` / Renumber | ❌ — شناسه ثابت است |

## صفحه ویکی / Wiki Page

یک صفحه per دفتر، خودکار بازتولید می‌شود. **دو بخش:**
One page per notebook, auto-regenerated. **Two sections:**

1. **نمای ۱ — به ترتیب افزودن** / In order added
2. **موضوعات پوشش‌داده‌شده** / Topics covered

**نمای «به ترتیب صفحه» وجود ندارد** — یادداشت صفحه ندارد، تاریخ دارد.
**No "by page" view** — notes have no pages, they have dates.

## پیت‌فال‌ها / Pitfalls

- **پیش‌فرض نساز.** «یادداشت شخصی» یعنی کاربر یادداشت دارد — اگر چیزی نگفت، فایلی وجود ندارد.
  **Never pre-create.** "Personal note" means the user has a note — if they said nothing, no file exists.
- **مجموعه را حدس نزن و ساکت نمان.** یا اعلام کن (با دلیل)، یا بپرس. سکوت = انتخاب پنهان.
  **Don't silently guess the collection.** Either state it (with a reason) or ask.
- **`user-note` را با `user-reading` قاطی نکن.** کتاب صفحه دارد، یادداشت تاریخ.
  **Don't mix `user-note` with `user-reading`.** Books have pages, notes have dates.
- **یک دفتر، نه یک فایل به ازای هر جمله.** بعد از ۵۰ جمله نباید ۵۰ فایل بی‌ارتباط داشته باشیم.
  **One notebook, not one file per sentence.** 50 sentences must not become 50 unrelated files.
