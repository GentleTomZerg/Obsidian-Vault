#!/usr/bin/env bash
set -euo pipefail

# Scaffold an LLM-maintained reading wiki (Karpathy's LLM Wiki pattern).
# Fresh-only: never deletes directories, never touches raw/, assets/, .obsidian/, logs/.

usage() {
  echo "usage: scripts/init.sh [target-dir] [--force]" >&2
  echo "  target-dir   directory to scaffold (default: .)" >&2
  echo "  --force      scaffold into a non-empty directory; overwrites script-owned paths" >&2
}

FORCE=0
TARGET="."
for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "unknown option: $arg" >&2; usage; exit 2 ;;
    *)
      if [ "$TARGET" != "." ]; then echo "unexpected argument: $arg" >&2; usage; exit 2; fi
      TARGET="$arg"
      ;;
  esac
done

if [ -e "$TARGET" ] && [ ! -d "$TARGET" ]; then
  echo "error: $TARGET exists and is not a directory" >&2
  exit 1
fi

if [ -d "$TARGET" ]; then
  conflicts=()
  while IFS= read -r entry; do
    base="$(basename "$entry")"
    [ "$base" = ".git" ] && continue
    conflicts+=("$base")
  done < <(find "$TARGET" -mindepth 1 -maxdepth 1)
  if [ "${#conflicts[@]}" -gt 0 ] && [ "$FORCE" -ne 1 ]; then
    echo "refusing: $TARGET is not empty (${conflicts[*]})" >&2
    echo "re-run with --force to overwrite script-owned paths" >&2
    exit 1
  fi
fi

mkdir -p "$TARGET"
mkdir -p "$TARGET/wiki/concepts" "$TARGET/wiki/entities" "$TARGET/wiki/topics" "$TARGET/wiki/queries"
mkdir -p "$TARGET/raw/articles" "$TARGET/raw/papers" "$TARGET/raw/books" "$TARGET/raw/notes" "$TARGET/raw/assets"
mkdir -p "$TARGET/.agents/skills/read" "$TARGET/.agents/skills/ingest" \
         "$TARGET/.agents/skills/query" "$TARGET/.agents/skills/lint"
mkdir -p "$TARGET/.claude"

touch "$TARGET/wiki/concepts/.gitkeep" "$TARGET/wiki/entities/.gitkeep" \
      "$TARGET/wiki/topics/.gitkeep" "$TARGET/wiki/queries/.gitkeep"

write_gitignore() {
  local file="$TARGET/.gitignore"
  if [ ! -f "$file" ]; then
    cat > "$file" <<'__VAULT_EOF__'
# Obsidian local state — unrelated to wiki content
.obsidian/
.trash/
.DS_Store
*.code-workspace

# Runtime logs — never part of the wiki
logs/

# Sources — never tracked, never published. Books, clippings and dumps all live here.
raw/
__VAULT_EOF__
  else
    local line
    while IFS= read -r line; do
      [ -z "$line" ] && continue
      if ! grep -qxF "$line" "$file"; then
        printf '%s\n' "$line" >> "$file"
      fi
    done <<'__VAULT_EOF__'
.obsidian/
.trash/
.DS_Store
*.code-workspace
logs/
raw/
__VAULT_EOF__
  fi
}

write_gitignore

cat > "$TARGET/AGENTS.md" <<'__VAULT_EOF__'
# AGENTS.md — vault schema

This vault is an LLM-maintained reading wiki: `raw/` holds immutable sources, `wiki/` holds LLM-written notes, this file is the schema every skill reads. Obsidian is the IDE; you are the programmer; the wiki is the codebase.

## Conventions

**Layout**

```
raw/                     # sources — immutable, gitignored, never edited
  articles/  papers/  books/  notes/  assets/
wiki/                    # LLM-owned notes — the only layer you write
  concepts/  entities/  topics/  queries/
  catalog.base
index.md                 # static page embedding wiki/catalog.base — never hand-edited
log.md                   # append-only record of wiki writes; newest at bottom
.agents/skills/          # read, ingest, query, lint
```

**Frontmatter** — every wiki page:

```yaml
---
type: concept            # concept | entity | topic | query — matches the folder
tags: [logic]
sources: ["raw/articles/foo.md"]
updated: 2026-12-28      # YYYY-MM-DD of last edit
---
```

Optional: `aliases`. No `title` field. Filename = Title Case canonical term (`[[In-Context Learning]]`); raw filenames unchanged.

**Types** — `concept` one idea · `entity` person/work/project/named thing · `topic` area where sources disagree (adds `## Where they disagree`) · `query` filed question (question → answer → citations).

**Page skeleton** — H1, a one-line lead (what the page defines or claims), cited claims, `## Related` with ≥2 `[[wikilinks]]`.

**Citations** — every claim cites its source, locator verbatim: PDF `[[raw/papers/foo.pdf#page=3]]` · Markdown `[[raw/articles/bar.md#Heading]]` · EPUB `[[raw/books/foo.epub]]` + `(ch. 3)`.

**Contradictions** — keep both claims attributed and mark in place; never overwrite:

```markdown
> [!warning] Contradiction — [[Existing Page]]
> <new claim> (source, locator) vs <existing claim> (source, locator). Unresolved.
```

**Log** — `log.md`, append-only, newest at bottom, grep-parseable:

```markdown
## [YYYY-MM-DD] ingest | Attention Is All You Need
- pages: [[Transformer]], [[Self-Attention]]
- flags: contradiction with [[RNN Sequence Modeling]]
```

Operations: `ingest | query | lint | init`. `grep "^## \[" log.md | tail -5` shows recent entries.

**Catalog** — `index.md` embeds `wiki/catalog.base` (one table view per type: `file.name`, `updated`, `sources`, `tags`, plus an `All` view). Never edit `index.md` or `catalog.base` during operations. Navigate by grep on frontmatter: `rg '^type: concept' wiki/`, `rg 'sources:.*<source>' wiki/`.

## Operations

- **read** (`.agents/skills/read`) — read a `raw/` source with the human: pass 2 explain/summarize, pass 3 Q&A. Conversational and stateless; writes nothing to the wiki.
- **ingest** (`.agents/skills/ingest`) — compile a `raw/` source into wiki pages: propose takeaways + page plan, wait for confirmation, write pages, flag contradictions, append to `log.md`.
- **query** (`.agents/skills/query`) — answer from the wiki with `[[page]]` + source citations; file good answers into `wiki/queries/` only with the human's yes.
- **lint** (`.agents/skills/lint`) — health-check the wiki: report problems grouped by severity, apply fixes only with the human's yes.

Each skill holds its step-by-step procedure; this file holds the contract.

## Boundaries

- Never edit `raw/` — read it only.
- Never overwrite a contradiction; flag it in place.
- Cite every claim; say explicitly when you are inferring.
- Every wiki write gets a `log.md` entry (the `init` op is for bootstrap only).
- Create wiki pages only when a source gives them citable substance; a bare mention stays a red link.
__VAULT_EOF__

cat > "$TARGET/index.md" <<'__VAULT_EOF__'
# Reading Wiki

Notes compiled from my sources by an LLM, kept as Markdown.

![[catalog.base]]
__VAULT_EOF__

cat > "$TARGET/log.md" <<'__VAULT_EOF__'
# Log

Append-only record of wiki operations, newest at bottom.

Entry shape:

```markdown
## [YYYY-MM-DD] ingest | <source title>
- pages: [[Page]], [[Page]]
- flags: <contradictions or other flags>
```

Operations: `ingest | query | lint | init`. Recent entries: `grep "^## \[" log.md | tail -5`
__VAULT_EOF__

cat > "$TARGET/wiki/catalog.base" <<'__VAULT_EOF__'
filters:
  and:
    - file.inFolder("wiki")
    - file.ext == "md"
properties:
  type:
    displayName: Type
  updated:
    displayName: Updated
  sources:
    displayName: Sources
  tags:
    displayName: Tags
views:
  - type: table
    name: Concepts
    filters:
      and:
        - type == "concept"
    order:
      - file.name
      - updated
      - sources
      - tags
  - type: table
    name: Entities
    filters:
      and:
        - type == "entity"
    order:
      - file.name
      - updated
      - sources
      - tags
  - type: table
    name: Topics
    filters:
      and:
        - type == "topic"
    order:
      - file.name
      - updated
      - sources
      - tags
  - type: table
    name: Queries
    filters:
      and:
        - type == "query"
    order:
      - file.name
      - updated
      - sources
      - tags
  - type: table
    name: All
    order:
      - file.name
      - type
      - updated
      - sources
      - tags
    sort:
      - property: updated
        direction: DESC
__VAULT_EOF__

cat > "$TARGET/.agents/skills/read/SKILL.md" <<'__VAULT_EOF__'
---
name: read
description: Read a raw/ source with the human — pass 2 explain/summarize a unit, then pass 3 Q&A grounded in it. Use when the user asks to read, explain, or go through a source, chapter, or section together.
---

# Read

Read a source in `raw/` with the human: pass 2, then pass 3. This skill writes nothing; wiki pages belong to `ingest`.

## Steps

1. **Resolve the source and unit.** A source is a path under `raw/`; a pasted text or URL is saved to `raw/notes/` first and read from there.
   - Book (EPUB): unit = one chapter; list the TOC via ebook-mcp and ask which chapter when none is named.
   - Article / paper: whole file; heading/section if long.
   - Note: as-is.

   Completion: the unit's text is loaded and its locator (path, plus `#page=N` / `#Heading` / `(ch. N)`) is in hand.
2. **Pass 2 — explain/summarize.** Plain-language explanation and summary of the unit, quoting each key sentence verbatim with its locator. Pass 1 is the human's default first step; no proof required.
   Completion: explanation and summary delivered; every key quote verbatim and located.
3. **Pass 3 — Q&A.** Answer questions grounded in the unit with locators; label any claim that goes beyond the source (other pages, inference, web).
   Completion: every question answered, off-source material marked.
4. **Hand off.** If a takeaway deserves keeping, offer `ingest`, which owns the wiki write.
   Completion: the offer is made, and this session has written nothing to `wiki/`.
__VAULT_EOF__

cat > "$TARGET/.agents/skills/ingest/SKILL.md" <<'__VAULT_EOF__'
---
name: ingest
description: Compile a raw/ source into the wiki — propose a page plan, then write pages, flag contradictions, log the entry. Use when the user asks to ingest a source, or to file a paper, article, book, or note into the wiki.
---

# Ingest

Compile one `raw/` source into the wiki. The schema lives in `AGENTS.md`; this is the procedure.

## Steps

1. **Resolve the source and unit.** Path under `raw/`; default unit = whole file, or the book chapter / section the human names. Read it via ebook-mcp for EPUB.
   Completion: the unit's text is loaded and its locator is in hand.
2. **Propose the page plan.** Present the key takeaways, the page plan (each page to create or update, its type `concept`/`entity`/`topic`, the content going there), and contradictions with existing pages.
   Completion: the human has said go. Writing starts after that.
3. **Write the pages in the plan** per the `AGENTS.md` schema: page skeleton, frontmatter (`sources` gets the `raw/...` path, `updated` = today), citations, contradiction callout.
   - Create a page only where the source gives citable substance; a bare mention stays a red link.
   - Leave `raw/`, `index.md`, `catalog.base`, and `wiki/queries/` untouched.

   Completion: every planned page written or updated with frontmatter, cited claims, and ≥2 `## Related` links; `git status --short` shows changes only under `wiki/{concepts,entities,topics}/` and `log.md`.
4. **Log.** Append one `## [YYYY-MM-DD] ingest | <source title>` entry to `log.md` with `- pages:` and `- flags:`.
   Completion: the entry's `- pages:` lists every page written in step 3.
__VAULT_EOF__

cat > "$TARGET/.agents/skills/query/SKILL.md" <<'__VAULT_EOF__'
---
name: query
description: Answer a question from the wiki with cited wiki pages and raw sources, and offer to file the answer. Use when the user asks what the wiki says about something or to search the vault's notes.
---

# Query

Answer from the wiki. The schema lives in `AGENTS.md`.

## Steps

1. **Find pages.** Grep wiki frontmatter and content (`rg -i <terms> wiki/`, `rg '^type: <type>' wiki/`, `rg 'sources:.*<source>' wiki/`).
   Completion: the candidate pages are listed and read.
2. **Read and answer.** Answer with `[[Page]]` links and the raw locators from the pages' `sources`; state explicitly what is sourced and what is inference. When the wiki has no answer, say so — the gap is a `read` or research job.
   Completion: every claim cites a page; the answer ends with a conclusion or a named gap.
3. **Offer to file.** On the human's yes, write `wiki/queries/<Question>.md` (question → answer → citations) to the `AGENTS.md` schema and append `## [YYYY-MM-DD] query | <question>` to `log.md`.
   Completion: yes → page written and log entry exists; no → nothing written and no log entry.
__VAULT_EOF__

cat > "$TARGET/.agents/skills/lint/SKILL.md" <<'__VAULT_EOF__'
---
name: lint
description: Health-check the wiki — orphans, broken and red links, duplicates, stale claims, unflagged contradictions, invalid frontmatter, thin Related sections. Use when the user asks to lint, check, or health-check the wiki.
---

# Lint

Health-check the wiki. Report first; fix only on the human's yes. The schema lives in `AGENTS.md`.

## Steps

1. **Scan every page** in `wiki/{concepts,entities,topics,queries}/` for:
   - broken `[[wikilinks]]` and red links (pages mentioned but missing);
   - orphan pages with no inbound links;
   - missing or invalid frontmatter (`type` matching the folder, `tags`, `sources`, `updated`);
   - pages without ≥2 `## Related` links;
   - duplicate or mergeable pages;
   - stale claims superseded by newer sources;
   - contradictions lacking the `> [!warning]` cross-flag.

   Completion: every file under `wiki/` checked against every item above.
2. **Report.** Group findings: problem → pages → suggested fix.
   Completion: every finding reported; `git status --short` clean.
3. **Fix on yes.** Apply only the approved fixes, then append one `## [YYYY-MM-DD] lint | <summary>` entry to `log.md` with `- pages:`.
   Completion: every applied fix is listed in the log entry; unapproved findings unchanged.
__VAULT_EOF__

ln -sfn AGENTS.md "$TARGET/CLAUDE.md"
ln -sfn ../.agents/skills "$TARGET/.claude/skills"

echo "scaffolded reading wiki in $TARGET"
