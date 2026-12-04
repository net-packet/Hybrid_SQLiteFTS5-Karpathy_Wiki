# بسته‌بندی آرشیو به‌عنوان ریپوی قابل نصب / Packaging the Archive as an Installable Repo

هدف: یک agent ناشناس، با خواندن فقط `AGENTS.md`، همان سیستم را روی ماشین خودش راه بیندازد و به `VERIFY: PASS` برسد.
Goal: an unknown agent, reading only `AGENTS.md`, installs the same system on its own machine and reaches `VERIFY: PASS`.

## ساختار تأییدشدهٔ ریپو / Verified repo shape

```
AGENTS.md          ← تنها فایل ورودی agent (نه README)
CONTRACT.md        ← شرایط قابل‌آزمون قابل‌حمل بودن
README.md          ← برای انسان
setup.toml         ← نقشهٔ نصب؛ تنها جایی که چیدمان تعریف می‌شود
src/doclib.py      ← تنها فایل اجرایی (کپی بایت‌به‌بایت از منبع زنده)
src/setup.py       ← TOML را می‌خواند، هیچ دانشی از چیدمان ندارد
src/schema.sql     ← آینهٔ رشتهٔ SCHEMA در doclib.py
template/          ← SCHEMA.md + SKILL.md (portable) + collections/*/COLLECTION.md + references/
demo/seed/         ← ۳ سند جعلی فارسی برای smoke test
demo/expected/     ← خروجی واقعی ضبط‌شده روی نصب تمیز
wiki/              ← ویکی چندلایه (why / how / use / repair)
docs/              ← VitePress
```

## قاعدهٔ طلایی: `setup.py` نباید چیدمان بداند / Golden rule

هر چیزی که کپی می‌شود در `setup.toml` اعلام می‌شود (`[[copy]]`، `[[dir]]`، `[[file]]`). تغییر چیدمان = ویرایش TOML، نه اسکریپت. اگر روزی مجبور شدی برای افزودن یک فایل `setup.py` را دست بزنی، طراحی را شکسته‌ای.
Every copied path is declared in `setup.toml`. Changing the layout means editing the TOML, never the script.

## `--verify` باید داده را بسنجد، نه stdout را / Verify the data, not the message

پیت‌فال واقعی: نسخهٔ اول `"file_id" in output` را چک می‌کرد و با پیام خوش‌بینانه ولی بدون ردیف، PASS می‌داد.
Real pitfall: the first version asserted `"file_id" in output` and passed on a cheerful message with no row.

```python
# غلط / wrong
ok = code == 0 and "file_id" in out.lower()
# درست / right
rows = con.execute("select count(*) from files").fetchone()[0]
ok = code == 0 and rows >= 1
```

پنج بررسی حداقلی / Five minimum checks: `collections`، `schema` (جدول‌ها + `PRAGMA user_version`)، `add` (ردیف در `files`)، `search` (هیت واقعی)، `lint` (کد خروج ۰).

## `rel_path_of()` دو شاخه دارد، نه یکی / rel_path_of has two branches

`rel_path_of()` اول نسبت به `raw/` امتحان می‌کند، و اگر مسیر بیرون `raw/` بود نسبت به ریشهٔ مجموعه ذخیره می‌کند:

```python
raw = COLLECTIONS / collection / "raw"
try:
    return str(path.resolve().relative_to(raw.resolve()))          # files/x.pdf
except ValueError:
    return str(path.resolve().relative_to((COLLECTIONS / collection).resolve()))  # wiki/sources/x.md
```

یعنی `add` **هر مسیری داخل `collections/<name>/`** را قبول می‌کند — از جمله صفحهٔ ویکی. فقط مسیر بیرون مجموعه `ValueError: ... is not in the subpath of ...` می‌دهد.

**این را در مستندات «فقط `raw/`» ننویس** — یک ادعای غلط بود که در `AGENTS.md` و دو صفحهٔ ویکی تکرار شد و بعد باید اصلاح می‌شد.
Do not document this as "only under raw/" — that false claim propagated into AGENTS.md and two wiki pages before being caught.

در `--verify` فایل seed را داخل `raw/files/` بگذار، بعد `add` بزن:

```python
staged = root / "collections" / coll / "raw" / "files" / probe.name
shutil.copy2(probe, staged)
run("add", str(staged), "-c", coll)
```

## پیت‌فال: صفحهٔ ویکی ایندکس نمی‌شود مگر `add` دومی بزنی / the wiki page needs its own add

`add` روی فایل خام، صفحهٔ ویکی را ایندکس نمی‌کند. صفحه روی دیسک ساخته می‌شود، کامل به‌نظر می‌رسد، و `search` پیدایش نمی‌کند — و `lint` هم چیزی نمی‌گوید، چون ساختار را می‌سنجد نه قابل‌جستجو بودن را. مرحلهٔ دوم `add` اجباری است:

```bash
python3 $DOCLIB_ROOT/doclib.py add $DOCLIB_ROOT/collections/<c>/wiki/sources/<slug>.md -c <c>
```

**با شمارش هیت‌ها بسنج، نه با چشم.** قبل از `add` دوم یک هیت، بعدش دو هیت:

```bash
python3 doclib.py search "<کلیدواژهٔ یکتا>"   # قبل / before
python3 doclib.py add .../wiki/sources/<slug>.md -c <c>
python3 doclib.py search "<کلیدواژهٔ یکتا>"   # باید دو هیت شود / must become two
```

هر جای دیگری که جریان ingest را بازنویسی می‌کنی (ویکی، `AGENTS.md`، راهنما)، این مرحله را با همان جملهٔ «وگرنه در جستجو پیدا نمی‌شود» نگه دار — حذفش یک رگرسیون بی‌صداست.
Whenever you rewrite the ingest flow anywhere, keep this step with the reason attached; dropping it is a silent regression.

## پیت‌فال: `doclib.py` جدول‌ها را می‌سازد ولی `user_version` را نمی‌زند

`doclib.py` با اولین اجرا (`stats`) جدول‌ها را می‌سازد، ولی `PRAGMA user_version` صفر می‌ماند. `setup.py` باید بعد از ساخت، مهر بزند:

```python
con.execute(f"PRAGMA user_version = {plan['archive']['schema_version']}")
```

## SKILL.md قابل حمل: از فایل زنده تولیدش کن، کپی نکن / Portable SKILL.md: generate it, do not copy

`skills/productivity/document-archive/SKILL.md` حدود ۲۵ بار مسیر `/opt/data/documents` را hardcode کرده. کپی خام آن در `template/` یعنی روی آرشیوی که در `~/archive` نصب شده **همهٔ دستورهایش به مسیر غلط اشاره می‌کنند**.
The live SKILL.md hardcodes `/opt/data/documents` ~25 times. A raw copy into `template/` produces a skill whose every command points at the wrong path on an archive installed elsewhere.

**راه‌حل: تبدیل مکانیکی، نه بازنویسی دستی.** فایل زنده منبع است؛ نسخهٔ قابل حمل با اسکریپت از آن تولید می‌شود تا قواعد سخت از دست نروند:

```python
src = pathlib.Path('SKILL.md').read_text(encoding='utf-8')
# ۱. بلوک‌های مخصوص این ماشین را ببر (GitHub Wiki Sync تا قرارداد صفحه ویکی)
src = src[:src.index("### GitHub Wiki Sync")] + src[src.index("## قرارداد صفحه ویکی"):]
# ۲. مسیر مطلق → متغیر
src = src.replace("/opt/data/documents", "$DOCLIB_ROOT")
# ۳. کلید از محیط، نه از فایل
src = src.replace("grep -E '^GROQ_API_KEY=' /opt/data/.env", 'KEY="${GROQ_API_KEY:?set GROQ_API_KEY first}"')
```

چهار تفاوت مجاز بین دو نسخه / Four permitted differences:

| موضوع | زنده | قابل حمل |
|---|---|---|
| مسیر ریشه | `/opt/data/documents` | `$DOCLIB_ROOT`، پیش‌فرض `~/archive` |
| کلید Groq | `/opt/data/.env` | `$GROQ_API_KEY` |
| فهرست مجموعه‌ها | ثابت | از `doclib.py collections` خوانده شود |
| GitHub/VitePress | دارد | حذف — مخصوص یک ماشین است |

**بعد از تولید، قواعد سخت را با `diff` بسنج — نه با چشم.** بلوک قواعد سخت باید بایت‌به‌بایت یکی باشد؛ اگر نیست، تبدیل چیزی را خراب کرده:

```bash
awk '/^## قواعد سخت/,/^## زبان مراجع/' SKILL.md > /tmp/a
awk '/^## قواعد سخت/,/^## زبان مراجع/' template/SKILL.md > /tmp/b
diff /tmp/a /tmp/b && echo "hard rules in sync"
```

و `setup.toml` یک `[[copy]]` برای `template/SKILL.md` → `SKILL.md` بگیرد، وگرنه آرشیوی که نصب می‌شود اسکیل ندارد.
Add a `[[copy]]` entry for `template/SKILL.md` → `SKILL.md`, or the installed archive has no skill.

## پیت‌فال: `template/references/` از `references/` عقب می‌افتد / template references drift

مرجع تازه‌ای که در آرشیو زنده اضافه می‌شود، در `template/references/` جا می‌ماند و agent تازه هیچ‌وقت آن را نمی‌بیند. یک‌بار در جلسه چک کن:

```bash
diff <(ls /opt/data/skills/productivity/document-archive/references) \
     <(ls template/references) && echo "references in sync"
```

و هر فایل مرجعی که در `SKILL.md` نام برده می‌شود باید در `template/references/` موجود باشد — نام بردن فایلی که در قالب نیست، ارجاع مرده است.

## `AGENTS.md` باید هر subcommand و هر مرجع را نام ببرد / AGENTS.md must name every subcommand and every reference

با مقایسهٔ مکانیکی پیدا می‌شود، نه با بازخوانی:

```bash
for c in add search show rm reindex list stats collections lint graph links ur-new ur-add ur-list; do
  grep -q "doclib.py $c" AGENTS.md && echo "  ok $c" || echo "  MISSING $c"
done
```

**همین بررسی را برای مراجع هم بزن.** `AGENTS.md` که `SKILL.md` و `references/` را نام نمی‌برد، agent را با یک آرشیو نصب‌شده و یک رویهٔ نادیده تنها می‌گذارد — فایل هست، ولی هیچ‌کس نمی‌داند وجود دارد:

```bash
for f in SKILL.md references/ingest-procedures.md references/collection-scope.md \
         references/wiki-page-contract.md references/living-source.md; do
  grep -q "$f" AGENTS.md && echo "  ok $f" || echo "  MISSING $f"
done
```

فایل‌های خطا را هم همین‌طور چک کن: هر صفحهٔ `wiki/layer4/Err-*.md` باید در جدول «symptom → page» باشد.

## شرط پنجم قابل‌حمل بودن، دستی است / Condition 5 is manual

چهار شرط اول با یک `--verify` سنجیده می‌شوند. شرط پنجم («یک agent تازه می‌تواند») فقط با تست واقعی سنجیده می‌شود: نشست تازه، فقط `AGENTS.md`، و اگر سؤالی پرسید که `AGENTS.md` باید جوابش را می‌داد، **باگ در `AGENTS.md` است نه در agent**. این شرط بی‌صدا کهنه می‌شود.

## VitePress: `locales` باید سطح بالا باشد / locales must be top-level

پیت‌فال پرهزینه: اگر `locales` را داخل `themeConfig` بگذاری، فقط `nav`/`sidebar` اعمال می‌شود و `lang`/`title`/`description` **بی‌صدا نادیده** گرفته می‌شوند — بیلد سبز است و `/fa/` هنوز `<html lang="en-US">` و عنوان انگلیسی دارد.

```ts
// غلط / wrong — lang and title ignored
export default defineConfig({ themeConfig: { locales: { fa: { lang: 'fa-IR', title: '…' } } } })
// درست / right
export default defineConfig({ locales: { fa: { lang: 'fa-IR', title: '…', themeConfig: { nav, sidebar } } } })
```

سنجش بعد از بیلد / verify after build:

```bash
grep -o 'lang="[^"]*"' dist/index.html dist/fa/index.html
grep -o '<title>[^<]*</title>' dist/index.html dist/fa/index.html
```

`lang="en"` برای ریشه و `lang="fa-IR"` + عنوان فارسی برای `/fa/`. اگر هر دو `en-US` بود، `locales` جای غلطی است.

## پیت‌فال: فایل‌های chrome ویکی گیت‌هاب نباید صفحهٔ سایت شوند / skip _Sidebar and _Footer

`_Sidebar.md` و `_Footer.md` مخصوص GitHub Wiki هستند. اگر اسکریپت همگام‌سازی همهٔ `*.md` را کپی کند، به صفحهٔ سایت تبدیل می‌شوند. در حلقهٔ کپی:

```python
if rel.name.startswith("_"):
    continue
```

## لینک‌ها: مسیر نسبی، و یک checker واقعی / Relative links plus a real checker

لینک‌های سبک ویکی (`[x](Architecture)`) در VitePress شکسته می‌شوند. به مسیر نسبی تبدیلشان کن. بعد با یک checker بسنج — نه با چشم:

```python
import re, pathlib
stems = {f.stem for f in pathlib.Path('.').rglob('*.md')}
for f in pathlib.Path('.').rglob('*.md'):
    for _, href in re.findall(r'\[([^\]]+)\]\(([^)]+)\)', f.read_text(encoding='utf-8')):
        h = href.split('#')[0].strip()
        if not h or h.startswith(('http','mailto')) or h.endswith(('.pdf','.png','.jpg')): continue
        base = h[:-3] if h.endswith('.md') else h
        if '/' in base:
            if not (f.parent/h).exists() and not (f.parent/(h+'.md')).exists(): print('BAD', f, href)
        elif base not in stems: print('BAD', f, href)
```

**مثال‌های درون بلوک کد را استثنا کن.** یک checker ساده‌لوح، مسیرهای نمونه مثل `sources/contract-1405` را «لینک شکسته» گزارش می‌کند و تو را دنبال باگ ناموجود می‌فرستد.
Exempt paths inside fenced code blocks — a naive checker flags example paths as dead links.

## مستندات تولیدشده نباید از منبع جدا بیفتند / Generated docs must not drift

`docs/reference/` از `wiki/` تولید می‌شود. CI باید fail کند اگر کپی کهنه است:

```yaml
- run: python3 tools/build_docs.py
- run: |
    if [ -n "$(git status --porcelain docs/reference)" ]; then
      echo "docs/reference is out of date"; exit 1
    fi
```

و **هرگز `docs/reference/` را دستی ویرایش نکن** — منبع `wiki/` است. اگر بیلد لینک شکسته گرفت، در `wiki/` درستش کن و دوباره تولید کن.

## مستندات دست‌نویس از ویکی جدا می‌افتند / Hand-written guide pages drift from the wiki

`docs/reference/` تولیدشده است، پس با `build_docs.py` خودکار همگام می‌شود. ولی `docs/guide/` و `docs/fa/guide/` **دست‌نویس**‌اند و هیچ‌چیز آن‌ها را از `wiki/` به‌روز نمی‌کند. وقتی جریانی در ویکی اصلاح می‌شود (مثلاً مرحلهٔ `add` دوم)، راهنماها همان نسخهٔ کهنه را نگه می‌دارند و کسی متوجه نمی‌شود — چون بیلد سبز است و صفحه وجود دارد.
`docs/reference/` is generated and syncs automatically; `docs/guide/` and `docs/fa/guide/` are hand-written and nothing keeps them in step with `wiki/`.

بعد از هر تغییر جریان یا دستور در `wiki/`، این جفت‌ها را چک کن / after any flow or command change in `wiki/`, check these pairs:

| راهنما / Guide | منبع / Source |
|---|---|
| `docs/guide/ingest.md` | `wiki/layer3/First-Ingest.md` + `Ingest-Workflow.md` |
| `docs/guide/cli.md` | `wiki/layer2/CLI-Reference.md` |
| `docs/guide/install.md` | `wiki/layer3/Install-Quick.md` |
| `docs/guide/architecture.md` | `wiki/layer1/Three-Layers.md` + `Data-Model.md` |

و **در خروجی بیلد تأیید کن، نه در منبع** — فایل درست با اسکریپت اشتباه، هر دو بی‌فایده‌اند:
And **verify in the build output, not the source** — a right file with a wrong build script is useless:

```bash
grep -o "<عبارت جدید>" dist/guide/ingest.html dist/fa/guide/ingest.html
```

## دوزبانگی را با `diff` بسنج، نه با ادعا / Verify bilingualism with a diff, not a claim

اگر فایل منبع دوزبانه باشد و در هر دو locale کپی شود، دو صفحه **بایت‌به‌بایت یکسان** می‌شوند: `/` فارسی نشان می‌دهد و کلیک روی English همان صفحه را. بیلد سبز است و `lang` هم درست، ولی سایت تک‌زبانه است. قبل از هر ادعای «سایت دوزبانه است»:
If the source file is bilingual and gets copied into both locales, the two pages become byte-identical — green build, correct `lang`, single-language site.

```bash
for f in index guide/ingest guide/cli guide/install guide/architecture; do
  diff -q docs/$f.md docs/fa/$f.md >/dev/null \
    && echo "IDENTICAL (not bilingual): $f" \
    || echo "differs: $f"
done
```

هر جفت باید `differs` بدهد. `IDENTICAL` یعنی یکی از دو فایل کپی است، نه ترجمه.
Every pair must report `differs`; `IDENTICAL` means one is a copy, not a translation.

## مستندسازی باید با کد واقعی سنجیده شود / Document against the running code

سه بار در یک جلسه، صفحه‌ای دستوری را مستند کرد که وجود نداشت: `remove` (واقعی: `rm`)، `rebuild-fts` (واقعی: `reindex`)، `show -i` (چنین فلگی نیست). قبل از نوشتن هر صفحهٔ CLI:

```bash
python3 doclib.py --help
grep -oE 'add_parser\("[a-z-]+"' doclib.py | sort
grep -n 'add_argument' doclib.py
```

و اگر رفتاری واقعاً زشت است (مثل traceback به‌جای پیام خطا)، **مستندش کن، پنهانش نکن** — یک صفحهٔ `Err-*` که می‌گوید «این guard است ولی بد گزارش می‌شود» صادقانه‌تر از سکوت است.
