# منبع در حال مطالعه / Living Source (User-Reading)

> مسیر جدا از ingest عادی: فایل خام کتاب **می‌تواند رشد کند**. در تناقض با `SKILL.md`، **`SKILL.md` برنده است**.
>
> A path separate from normal ingest: the raw book file **may grow**. In conflict with `SKILL.md`, **`SKILL.md` wins.**
>
> **این مسیر فقط برای کتاب است.** اگر منبع، یادداشت خود کاربر است → `references/user-note.md`.
> **This path is for books only.** If the source is the user's own note → `references/user-note.md`.

## تعریف

Definition

کاربر می‌گوید «کتاب X را شروع کردم». این تنها **استثنای** قاعدهٔ «هرگز `raw/` را تغییر نده» است — فایل `raw/files/User-Reading-*.md` فقط **append** می‌شود.

The user says "I started book X". This is the only **exception** to the "never modify `raw/`" rule — the `raw/files/User-Reading-*.md` file is **append-only**.

## جریان اجباری (۶ مرحله)

Mandatory flow (6 steps)

### ۱. جستجو — کتاب از قبل هست؟

Step 1: Search — does the book already exist?

> **پیش‌شرط: کاربر گفته منبع کتاب است.** اگر هنوز نگفته، اول Source Gate را اجرا کن (`SKILL.md` → «منبع‌سنجی پیش از آرشیو»): **یک** سؤال — «منبع این جمله چیست؟». **هرگز نپرس «این کتاب از قبل هست یا نه»** — این مرحله وظیفهٔ توست.
> **Precondition: the user has said the source is a book.** If not, run the Source Gate first (`SKILL.md` → Source Gate): **one** question — "what is this sentence's source?". **Never ask "does this book already exist"** — that step is yours.

> **اگر کاربر لینک صفحهٔ فروش/معرفی کتاب را فرستاد** («مشخصاتش را از اینجا چک کن») → صفحه را با `web_extract` بخوان و عنوان/نویسنده/ویرایش/سال/ناشر/ISBN را از همان‌جا بردار. این مرحلهٔ ۳ (فیلدهای گم‌شده) را حذف نمی‌کند — دوباره پیش‌نمایش بگیر و تأیید بخواه، چون استخراج خودکار می‌تواند ویرایش را از نسخهٔ دیگری بردارد. کتابی که کاربر «در حال خواندن» است اغلب در آرشیو نیست؛ نبودنش یعنی منبع تازه، نه اینکه چیزی را جا انداخته‌ای.
> **If the user sends a product/listing URL for the book** ("check its details here") → read the page with `web_extract` and take title/author/edition/year/publisher/ISBN from it. This does **not** collapse step 3 — still show the preview and get approval, because auto-extraction can pick the wrong edition. A book the user is "currently reading" is usually new to the archive; absence means a fresh source, not that you missed something.

```bash
python3 /opt/data/documents/doclib.py ur-list
python3 /opt/data/documents/doclib.py search "<عنوان>"
```

- **هست** → همان را ادامه بده (`ur-add`)، فایل جدید نساز.
- **نیست** → برو به مرحلهٔ ۲.

- **Exists** → continue it (`ur-add`); do not create a new file.
- **Does not exist** → go to step 2.

### ۲. موضوع → مجموعه

Step 2: Topic → collection

مطابق `references/collection-scope.md` پیشنهاد بده. اگر در **دو مجموعه** جا داشت → **بپرس**.

Propose per `references/collection-scope.md`. If it fits **two** collections → **ask**.

### ۳. فیلدهای گم‌شده

Step 3: Missing fields

فقط چیزهایی که کاربر نداد و برای پیش‌نمایش **لازم** است بپرس:

Ask only for what the user did not give and what the preview **needs**:

| فیلد / Field | الزامی؟ / Required? |
|---|---|
| عنوان / Title | ✅ الزامی / required |
| نویسنده / Author | ✅ الزامی / required |
| زبان / Language | ✅ الزامی / required |
| ناشر / Publisher | اختیاری / optional |
| سال / Year | اختیاری / optional |
| ISBN | اختیاری / optional |

**قاعده:** کاربر ممکن است خودش مشخصات کتاب را بدهد — از آن استفاده کن، و اگر موردی جا افتاد **سؤال بپرس**. هرگز فیلد الزامی را حدس نزن.

**Rule:** the user may supply the book details themselves — use them, and **ask** if something is missing. Never guess a required field.

### ۴. پیش‌نمایش + تأیید

Step 4: Preview + approval

**تا «تأیید» نگرفتی، هیچ فایلی نساز.** این جدول را نشان بده:

**Create no file before you get "approved".** Show this table:

**«الف» پیش‌نمایش نیست.** اگر چند شکل منبع را با حرف پیشنهاد دادی (منبع زنده / صفحهٔ مفهوم / یادداشت کوتاه) و کاربر فقط «الف» زد، او **شکل** را انتخاب کرده، نه مشخصات را. اینجا نه یک گام بلکه دو گام مانده: بپرس عنوان/نویسنده/زبان، بعد جدول بالا را نشان بده، بعد `ur-new`. اگر مستقیم بسازی، `ur-new` سه جا فایل می‌سازد و فیلدهای حدسی در frontmatter **قفل** می‌شوند (تغییر فیلد موجود ❌ — جدول «مجاز و ممنوع»)؛ برگشت فقط با حذف کامل است.

**"A" is not the preview.** If you offered lettered source forms and the user replies with just the letter, they picked the **form**, not the details. Two steps still remain: ask title/author/language, show the table above, then `ur-new`. Build immediately and three places get files while the guessed frontmatter is **locked** (existing field ⛔ — the Allowed/Forbidden table); recovery is a full deletion.

```
📖 پیش‌نمایش منبع جدید / New source preview

عنوان / Title       ...
نویسنده / Author    ...
سال / Year          ...
ناشر / Publisher    ...
زبان / Language     ...
مجموعه / Collection ...
نام فایل / Filename User-Reading-<slug>.md
صفحه ویکی / Wiki    wiki/sources/user-reading-<slug>.md
```

### ۵. ساخت

Step 5: Create

```bash
python3 /opt/data/documents/doclib.py ur-new <slug> --title "<عنوان>" --author "<نویسنده>" --lang <fa|en> -c <collection>
```

این دستور **سه کار** را خودکار انجام می‌دهد:

This command does **three things** automatically:

۱. ساخت `raw/files/User-Reading-<slug>.md` با frontmatter.  
۲. ساخت صفحهٔ ویکی `wiki/sources/user-reading-<slug>.md`.  
۳. ثبت ردیف در `wiki/index.md` مجموعه.

1. Creates `raw/files/User-Reading-<slug>.md` with frontmatter.  
2. Creates the wiki page `wiki/sources/user-reading-<slug>.md`.  
3. Registers a row in the collection's `wiki/index.md`.

### ۶. هر نقل‌قول بعدی

Step 6: Each subsequent quote

**بدون پیش‌نمایش مجدد** — مستقیم `ur-add`:

**No preview again** — straight to `ur-add`:

```bash
python3 /opt/data/documents/doclib.py ur-add <slug> -p 47 -q "متن دقیق جمله" -t "موضوع" -c <collection>
```

## نام‌گذاری

Naming

```
raw/files/User-Reading-<english-slug>.md
wiki/sources/user-reading-<english-slug>.md
```

- slug **انگلیسی** است (کوتاه‌شده، kebab-case).
- عنوان کتاب (فارسی/انگلیسی) در **frontmatter** می‌رود، نه در نام فایل.
- مثال: کتاب «مهندسی نگهداری» → `User-Reading-maintenance-engineering.md`.

- The slug is **English** (short, kebab-case).
- The book title (Persian/English) goes in **frontmatter**, not in the filename.
- Example: the book «مهندسی نگهداری» → `User-Reading-maintenance-engineering.md`.

## نقل‌قول‌ها

Quotes

- `q001`، `q002`، ... خودکار شماره می‌گیرند.
- `q-NNN` **شناسهٔ ثابت است، نه ترتیب** — ترتیب افزودن و ترتیب نمایش در صفحه جدا هستند.
- هر نقل‌قول **یک تکهٔ جدا** در `index.db` است، با شمارهٔ صفحه.
- جستجوی نقطه‌ای مستقیم نقل‌قول را با ارجاع برمی‌گرداند.

- `q001`, `q002`, ... are numbered automatically.
- `q-NNN` is a **stable identifier, not an order** — insertion order and display order on the page are independent.
- Each quote is a **separate chunk** in `index.db`, with its page number.
- A point query returns the quote directly with its citation.

```
[کتاب X · نویسنده · ص 47 · q001] متن جمله | موضوع: ...
```

## مجاز و ممنوع

Allowed and forbidden

| عمل / Action | مجاز / Allowed |
|---|---|
| افزودن نقل‌قول / Add a quote | ✅ `ur-add` |
| اصلاح تایپی / Typo fix | ✅ با ثبت `**اصلاح:** <تاریخ>` / with an `**اصلاح:** <date>` entry |
| افزودن فیلد خالی frontmatter / Add an empty frontmatter field | ✅ |
| حذف نقل‌قول / Delete a quote | ❌ — `**لغو:** دلیل` بنویس؛ اسکریپت از نمای اصلی خارجش می‌کند / write `**لغو:** reason`; the script drops it from the main view |
| تغییر فیلد موجود frontmatter / Change an existing frontmatter field | ❌ |
| شماره‌گذاری مجدد `q-NNN` / Renumber `q-NNN` | ❌ |

## ایندکس‌گذاری

Indexing

- صفحهٔ ویکی **خودکار بازتولید** می‌شود (دو نما + موضوعات + لغو‌شده‌ها). **دستی ویرایشش نکن.**
- **`q-NNN` را دستی نشمار و تولید نکن.** همیشه `ur-add` بزن؛ شمارهٔ بعدی از فایل خام خوانده می‌شود. اگر خودت شماره بگذاری، لغوها و فاصله‌ها باعث برخورد می‌شوند.

- The wiki page is **regenerated automatically** (two views + topics + cancelled). **Do not edit it by hand.**
- **Do not count or generate `q-NNN` yourself.** Always use `ur-add`; the next number is read from the raw file. Manual numbering collides with cancellations and gaps.

## پیت‌فال: حذف منبع زنده‌ای که پیش از تأیید ساخته شد

Pitfall: deleting a living source built before approval

`ur-rm` وجود ندارد؛ `doclib.py rm` **فقط ردیف ایندکس** را می‌برد و فایل را نه. `ur-new` + یک `ur-add` چهار ردیف `files` می‌سازد (خام و صفحهٔ ویکی، هر کدام دو بار) با **دو `file_id` متفاوت**. ترتیب برگشت:

There is no `ur-rm`; `doclib.py rm` drops **only index rows**. `ur-new` plus one `ur-add` leaves **four** `files` rows (raw and wiki page, twice each) under **two distinct `file_id`s**. Revert in this order:

```bash
cd /opt/data/documents
python3 doclib.py rm <id_raw>
python3 doclib.py rm <id_wiki>            # ۱. هر دو id، جدا
rm collections/<c>/raw/files/User-Reading-<slug>.md       # ۲.
rm collections/<c>/wiki/sources/user-reading-<slug>.md    # ۳.
# ۴. ردیف را دستی از collections/<c>/wiki/index.md بردار
python3 doclib.py stats                   # ۵. با baseline مقایسه کن
python3 doclib.py search "<عنوان>"        # باید «نتیجه‌ای پیدا نشد» بدهد
python3 doclib.py ur-list                 # باید خالی باشد
```

**`index.md` را با `write_file` بنویس، نه sed.** برگرداندن به قالب اولیه («هنوز منبعی اضافه نشده») یک بازنویسی است نه ویرایش؛ `write_file` با محتوای کامل امن‌تر است.

**Rewrite `index.md` with `write_file`, not sed.** Restoring the empty-state template is a replacement, not an edit.

**فیلتر روی `rel_path`، نه `path`.** جدول `files` ستون `path` ندارد و جدول `documents` وجود ندارد؛ کوئری با `where path like ...` خطای `no such column` می‌دهد. ستون‌ها: `files(file_id, collection, name, rel_path, source_type, size, sha256, n_chunks, added_at)` و `chunks(file_id, idx, page, text, fts_key)`.

**Filter on `rel_path`.** There is no `path` column and no `documents` table — `where path like ...` raises `no such column`. Also `chunks_fts` has no `text` column; to confirm a deletion, count rows in `files` for that collection instead of querying FTS.

**یتیمی را با مقایسهٔ جدول‌ها بسنج، نه با جستجوی FTS.** یک توکن از متن حذف‌شده ممکن است در `chunks_fts` بماند بدون اینکه یتیم باشد (FTS مستقل نگه‌داری می‌شود). بررسی درست: `select count(*) from chunks where file_id not in (select file_id from files)` — باید صفر بدهد.

**Verify orphaning by comparing tables, not by querying FTS.** A token from the deleted text can linger in `chunks_fts` without being orphaned (FTS is maintained independently). The right check is `select count(*) from chunks where file_id not in (select file_id from files)` — must be zero.

## پیت‌فال: `index.md` هر مجموعه قالب متفاوتی دارد

Pitfall: `index.md` format differs per collection

بعضی `wiki/index.md`ها **جدول**، بعضی **بولت**. `_ur_index_ensure` هر دو را می‌شناسد.

Some `wiki/index.md` files are **tables**, others **bulleted**. `_ur_index_ensure` handles both.

| # | قاعده / Rule |
|---|---|
| 1 | ردیف موجود خودمان **جایگزین** شود، نه تکرار / Replace our own row, never duplicate it |
| 2 | شماره ردیف جدول از ردیف‌های **غیرخودمان** شمرده شود / Count the row number from rows that are **not ours** |

**تست تکرارپذیری:** بعد از تغییر `_ur_index_ensure`، یک `ur-add` دوم بزن و مطمئن شو (a) قالب درست، (b) برچسب ردیف تغییر نکرده، (c) هنوز فقط یک ردیف وجود دارد.

**Repeatability test:** after changing `_ur_index_ensure`, run a second `ur-add` and verify (a) format is correct, (b) row label unchanged, (c) still exactly one row.

## پیت‌فال: سایت و ویکی

Pitfall: site and wiki

هر تغییری در `raw/files/User-Reading-*.md` که frontmatter را عوض کند باید صفحهٔ ویکی را بازتولید کند (`ur-add` یا regenerate)، وگرنه ویکی و منبع ناهمخوان می‌شوند.

Any change to `raw/files/User-Reading-*.md` that alters frontmatter must regenerate the wiki page (`ur-add` or regenerate); otherwise the wiki and the source drift apart.
