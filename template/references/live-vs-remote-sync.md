# Live archive vs GitHub: audit and sync

Two jobs share this file: **audit** (report only, change nothing) and **sync** (push live files up). Pick one from the request — an audit that clones or pushes has already failed the request.

## Repo layout (decide by role, not by name)

`net-packet/Hybrid_SQLiteFTS5-Karpathy_Wiki`, branch `main`. The repo is laid out by role:

| Path on GitHub | Live counterpart |
|---|---|
| `template/SCHEMA.md` | `/opt/data/documents/SCHEMA.md` |
| `src/doclib.py` | `/opt/data/documents/doclib.py` |
| `template/SKILL.md` | `skills/productivity/document-archive/SKILL.md` |
| `template/references/<name>.md` | same name under `references/` — a **full mirror**: every `references/*.md` exists on both sides. It was a curated subset until the subset quietly published a `SKILL.md` linking `wiki-promotion.md` and `persian-charts.md`, which were absent there. Compare all of them, and compare them **after normalizing the root path** (`/opt/data/documents/` → `$DOCLIB_ROOT/` on both sides) — the template side tokenizes every command path, so a plain `cmp` reports false drift on each file that carries one |
| `template/collections/<c>/COLLECTION.md` | `documents/collections/<c>/COLLECTION.md` |
| `src/requirements.txt`, `src/setup.py`, `src/schema.sql`, `tools/`, `wiki/`, `demo/` | no live counterpart — repo-only |

A change to a **lint check number or label** has no `template/references/lint` home: the repo carries that text in `wiki/layer3/Wiki-Lint.md`, and the ingest workflow that cites it in `wiki/layer3/Ingest-Workflow.md`. Skill reference names are kebab-case, the repo wiki pages are Capitalized-Hyphen (`wiki-page-contract.md` → `wiki/layer3/Wiki-Page-Contract.md`, `ingest-procedures.md` → `layer3/Ingest-Workflow.md`) — an exact-name search finds nothing and reads as "no counterpart". Patch both sides, then `cmp`.

**A documented asymmetry is not an exemption.** Once the mapping describes a directory as a "curated subset", the audit stops reporting the rest of it as live-only and the gap survives every sync that hashes what it does compare — that is how six references (58KB, the largest file in the set among them) stayed unpublished while the published `SKILL.md` linked two of them. Either mirror the directory in full, or keep an explicit allowlist naming each exempt file and the reason it is exempt; anything not on that list is drift. When the gap turns out to be structural like this, offer minimal (the dangling links only) against full (the whole directory) and recommend full — a partial fix leaves the blind spot that produced the gap.

The account also holds an **older repo** of the same project with flat top-level names (`Skills-And-Automation.md`, `Ingest-Workflow.md`, `Wiki-Layer.md`). A name that 404s in the current repo usually means you are reading the old one. List both sides from the API; never assume symmetry — live and repo each contain files the other does not.

## Audit procedure (no writes)

1. `pushed_at` from the repo API — how stale the last sync is.
2. `git/trees/main?recursive=1` — one call, every path with size and SHA. Faster and complete compared with walking `contents/`.
3. Fetch `raw.githubusercontent.com/<owner>/<repo>/main/<path>`, md5 both sides, compare.
4. Report four buckets: SAME, DIFF (which side is bigger), repo-only, live-only.
5. Compare **directory sets**, not only same-name pairs — list the basenames on both sides and diff them. Every shared name can match while half the directory is missing on one side, and no per-file hash reports that.
6. Resolve the links in the *published* files against the published tree:

       cd /opt/data/work/repo/template && grep -rho "references/[a-z0-9-]*\.md" . | sort -u \
         | while read p; do [ -f "$p" ] || echo "DEAD LINK $p"; done

   A published `SKILL.md` that links a reference the template does not contain is a broken install for everyone who clones the repo, and `cmp`-ing the files that *are* present never shows it.

Size proves change; only the hash proves sameness; `pushed_at` gives the direction.

## Sync procedure (only after the user asks for a push)

1. Clone to a **persistent** path, `/opt/data/work/repo`. A `/tmp` clone does not survive and forces the whole thing to be rebuilt.
2. `git config user.email` / `user.name` in the clone — otherwise the push exits with `Author identity unknown`.
3. Copy only the DIFF files, then `git status --short`. It must list exactly the intended files; an extra entry means the mapping is wrong — fix the mapping, do not `git add -A` past it. For `references/`, sync the **whole directory** in one loop and print both directions, so a file absent from the repo cannot pass as "no diff":

       S=/opt/data/skills/productivity/document-archive/references
       norm() { sed 's|/opt/data/documents/|$DOCLIB_ROOT/|g; s|cd $DOCLIB_ROOT|cd $DOCLIB_ROOT|g' "$1"; }
       for f in $S/*.md; do b=$(basename $f)
         cmp -s <(norm $f) <(norm template/references/$b) || { cp $f template/references/$b; echo "regenerated $b"; }
       done
       bash tools/check_portability.sh   # 0 absolute command paths, or it names the file

   Re-run and require one `SAME` line per file (`18/18` in the current tree) — the printed count is the only proof the directory is whole.
4. `git remote -v` (masked, see Token handling), then push. If `origin` carries the credential, `git push -q origin main && git log --oneline -1` is enough. If it is a plain URL, pass the tokenized URL as the **push argument** — `git push -q https://x-access-token:***@github.com/<owner>/<repo>.git main:main` — so `.git/config` never stores the secret and there is no remote to restore afterwards. Commit with `git -c user.name=... -c user.email=...` when the clone has no identity configured, and match the repo's own subject style (`promote:` / `docs:` + what changed, English), naming in the body every file that was propagated.
5. Prove the ref moved before trusting content: `git ls-remote <tokenized-url> refs/heads/main` must equal `git rev-parse HEAD` — a push that reported success while the ref stayed put shows up here and nowhere else. Then verify by re-fetching each pushed file from `raw.githubusercontent.com` and md5-comparing with the live file. The push output proves the ref moved, not that content matches. Append a cache-buster (`?cb=<random>`) to the raw URL — the CDN can serve the pre-push copy for a short while and a stale match looks like a failed push.
6. Pre-push build check: `cd /opt/data/work/repo && python3 tools/build_docs.py` → `built docs/ — N pages -> docs/reference`. It takes no arguments and ignores `--help` (running it *is* the build); `docs/` is gitignored, so a build never dirties the commit.
7. Leave `origin` exactly as found. Do not "tidy" a tokenized remote into a plain URL — for this clone the remote URL is where the credential lives, so tidying it away costs the next session a hunt through `$HOME/.git-credentials` before it can push at all. And do not paste the remote URL into the transcript unmasked.

## Changing behaviour: the copies move together

One behavioural change has five or more textual homes, and a stale copy is not cosmetic — the next session reads whichever copy it hits first:

| Home | Examples |
|---|---|
| `/opt/data/documents/` | `SCHEMA.md`, `doclib.py` |
| skill dir | `SKILL.md`, `references/*.md` |
| repo root | `README.md` |
| repo `template/` | `SCHEMA.md`, `SKILL.md`, `references/*.md` |
| repo `wiki/` | `layer2/CLI-Reference.md`, `layer3/Ingest-Workflow.md`, `layer3/Wiki-Page-Contract.md`, `layer3/Wiki-Lint.md`, `layer4/Verify-Checklist.md` |

**Before committing, compare every mirrored pair — after normalizing the root path — not just the file you touched** — `SCHEMA.md`, `SKILL.md`, `references/*.md`. `template/` routinely lags several sessions behind, and syncing only your own edit leaves the older drift in place as the version a future session reads. Sync the laggards in the same commit and name them in the commit message.

**A rule that changes is `SCHEMA.md` + `SKILL.md` + every `references/` file that still restates it.** The first two are mandatory in the same pass. For the rest the test is not "does this reference cover the same ground" but **"does this reference repeat the retired wording"** — a stale restatement wins the next read, because references load on demand and the stale sentence is often the one a session hits first. Grep every home for the retired literal and fix each hit; references that only cover the same *topic* without asserting the old rule stay untouched.

**Drift that does not repeat the retired wording is out of scope for the approved change.** A shared-name reference whose repo copy is merely older, or a reference that has no repo counterpart at all, stays untouched — note it and leave it; folding unrelated drift into an approved change turns a reviewable diff into a wide one. Only *additions* beyond the approved change wait for the user: a new rule, a new section, a new file. Never ship a half-propagated change and file the stale copies as a follow-up — "references updated in the same pass" is part of doing the change, and this user treats an un-purged old rule as unfinished work rather than as a smaller diff.

Before committing, grep the **old literals** — the old count words and the old printed message, not just the topic keyword. These files are bilingual, so one rule has two literals: grep the Persian phrase **and** its English counterpart as separate patterns (`≥۲ منبع مستقل` / `≥2 independent sources`) — a single keyword misses half the corpus, and the half it misses is the half the next session reads first. `patch` one file at a time (several share the literal) and batch the calls in one script; re-run the grep at the end — an empty result is the only proof the purge finished:

    grep -rn "six of nine\|nine steps\|nine-step\|9 مرحله" \
      /opt/data/documents /opt/data/skills/productivity/document-archive /opt/data/work/repo

Every hit gets updated or knowingly left; nothing is deferred to "next time". The same pass catches duplicated numbering: editing a numbered flow can leave two step 8s and two step 9s while the file still reads as a clean 1..N — assert the list is `1..N` with no repeats, before and after.

## `src/doclib.py` is a fork, not a mirror

The repo copy lags live and can be hundreds of lines short of the same feature set. Never copy the whole file over, and never assume the missing hunks are accidental drift you should silently remove.

1. `diff /opt/data/documents/doclib.py /opt/data/work/repo/src/doclib.py` — expect unrelated drift, not only your change.
2. Port only the hunks the change needs: helper, call site, and any list/tuple it appends to.
3. `python3 -m py_compile src/doclib.py`.
4. Run both copies against the same data and require identical findings:

       cd $DOCLIB_ROOT && python3 doclib.py lint -c office-works
       cd /opt/data/work/repo && DOCLIB_ROOT=/opt/data python3 src/doclib.py lint -c office-works

   `DOCLIB_ROOT` is what makes the repo copy read the live archive instead of a repo-relative one.

## Verifying a `doclib.py` behaviour change before it touches live data

`index.db` holds the user's real corpus, so a code path that writes to it gets rehearsed on a copy that is real rather than synthetic:

1. `cp -a /opt/data/documents/collections <scratch>/collections && cp /opt/data/documents/index.db <scratch>/index.db && cp /opt/data/documents/doclib.py <scratch>/`, then run every command with `DOCLIB_ROOT=<scratch>`.
2. Drive the exact scenario the change is about. For an `add` fix: add an already-indexed file (expect a no-op), edit that file's text, add again, then `search` for a string that exists **only** in the new text.
3. Require all four: the row keeps its **existing** `file_id`, `n_chunks` matches the new chunk count, the new text is found, and a second run reports "already present" — idempotence is what proves the trigger path was not double-fired.
4. Only then go live, and there run the harmless path only: `add` over unchanged files must answer `از قبل هست` for each and change nothing; `lint -c <collection>` before and after must report the same findings. Never rehearse on live by editing a live page.

## Token handling

1. `git remote -v` **first**. In the standing clone at `/opt/data/work/repo`, `origin` normally already embeds the credential (`https://x-access-token:***@github.com/...`) for both fetch and push — then `git push origin main` simply works and no environment variable is involved. Check before assuming a token is missing.
2. Only if `origin` is a plain public URL: the credential is recoverable from **`$HOME/.git-credentials`**, the `credential.helper=store` file (`/opt/data/home/.git-credentials`; one line per host in the form `https://x-access-token:<tok>@github.com`). Prefer passing the value as the push argument for the single push (`git push https://x-access-token:<tok>@github.com/... main:main`); only fall back to writing it into `origin` when a tool needs the remote itself, and then restore the plain URL you found — a store file without its matching helper config does not serve the push on its own.

   `/opt/data/.env` is a decoy for this purpose: its keys are platform ones (telegram / firecrawl / groq / api-server) and there is **no** GitHub token in it, so `set -a; . /opt/data/.env; set +a` leaves the variable unset. An unset name fails as `${TOK:?no token}` with a bare `no token`, which reads like a bad credential but is just a missing name — check `grep -o '^[A-Z_]*=' /opt/data/.env` before blaming the token. Locate the store file with `git config --get credential.helper` and `ls -l $HOME/.git-credentials`; both are cheap and neither prints the secret.
3. Mask every URL you print: `re.sub(r"x-access-token:[^@]+@", "x-access-token:***@", out)`. A credential in tool output is compromised-adjacent even when the command succeeded.
4. Never ask the user to paste a token into chat and never store one they do. If one appears in chat, say it is compromised and ask for a revoke.

## Pitfalls

- A `references/<name>.md` string quoted in prose can belong to a *different* tree: `upstream-llm-wiki.md` naming the official skill's own `references/typed-graph.md` is a description, not a link to ours. Read the sentence before logging it as a dead link.
- `mkdir -p` the scratch directory before writing fetched files. A missing directory makes the fetch write nothing and the later read raise `FileNotFoundError`, which reads like a network error and is not one.
- A failed read in your scratch directory is not proof a file is absent from the repo or from live — list both sides before saying "we do not have it."
- `write_file` is restricted to paths under the write-safe root; scratch fetches go under `/opt/data/cache/scratch`, not `/tmp`.
- An `md5` match against a raw URL fetched too soon after the push can be the old content. Cache-bust the URL and re-check before declaring the sync verified.
