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
description: Read a raw/ source with the human — pass 2 (explain/summarize a unit) and pass 3 (Q&A grounded in that unit). Use when the user says "read this chapter with me", "explain this paper/article/note", "go through <source>", or mentions pass 2 / pass 3. Conversational only — writes nothing to the wiki; hand off to ingest to file takeaways.
---

# Read

Read a source in `raw/` with the human, pass 2 then pass 3. Never writes to the wiki.

## Steps

1. **Resolve the source and unit.** The source must be a path under `raw/`. If the user pasted text or a URL, save it to `raw/notes/` first, then read from there.
   - Book (EPUB): unit = one chapter; list the TOC (ebook-mcp) and ask which chapter when none is named.
   - Article / paper: whole file; heading/section if long.
   - Note: as-is.

   Completion: the unit's text is in front of you.
2. **Pass 2 — explain/summarize.** Give a plain-language explanation and summary of the unit, quoting key sentences verbatim with their locators (PDF `#page=N`; markdown `#Heading`; EPUB + `(ch. N)`). Pass 1 (the human reading the source) is the human's default first step — do not wait for proof of it.
3. **Pass 3 — Q&A.** Answer questions grounded in the unit with locators. Say explicitly when you go beyond the source (other pages, inference, web).
4. **Hand off.** If a takeaway deserves keeping, offer to run `ingest`, which owns wiki writes. Write no wiki pages from this skill.
__VAULT_EOF__

cat > "$TARGET/.agents/skills/ingest/SKILL.md" <<'__VAULT_EOF__'
---
name: ingest
description: Compile a raw/ source into wiki pages — propose takeaways and a page plan, wait for confirmation, create/update pages in wiki/{concepts,entities,topics}/, flag contradictions, append to log.md. Use when the user says "ingest <path>", "file this source/paper", or "add this to the wiki".
---

# Ingest

Compile one `raw/` source into the wiki. The contract lives in `AGENTS.md`; this is the procedure.

## Steps

1. **Resolve source and unit.** Path under `raw/`. Default unit: whole file; a book chapter or section when the human names it. Read the source (ebook-mcp for EPUB). Completion: the text is in front of you.
2. **Propose — no writes yet.** Present:
   - key takeaways;
   - the page plan: each page to create or update, its type (`concept`/`entity`/`topic`), and what content goes where;
   - any contradictions with existing pages.

   Wait for the human's go before writing anything.
3. **Write pages.**
   - Create/update `wiki/{concepts,entities,topics}/<Title Case>.md` per the `AGENTS.md` skeleton and frontmatter: `type` matches the folder, `tags`, `sources` gets the `raw/...` path, `updated` set to today, optional `aliases`.
   - Create a page only when the source gives citable substance; a bare mention stays a red link (lint surfaces it).
   - Cite every claim with the `AGENTS.md` citation grammar.
   - Contradiction with an existing page: append the `> [!warning] Contradiction — [[Page]]` callout, keep both claims attributed, never overwrite.
   - Leave `raw/`, `index.md`, `catalog.base`, and `wiki/queries/` untouched.
4. **Log.** Append one `## [YYYY-MM-DD] ingest | <source title>` entry to `log.md` with `- pages:` and `- flags:`.

Completion: pages written, each with frontmatter and ≥2 `## Related` links, and a log entry exists.
__VAULT_EOF__

cat > "$TARGET/.agents/skills/query/SKILL.md" <<'__VAULT_EOF__'
---
name: query
description: Answer a question from the wiki with [[page]] and raw-source citations, and offer to file good answers into wiki/queries/. Use when the user asks "what does the wiki say about X", "search my notes/wiki", or "answer from the vault".
---

# Query

Answer from the wiki, not from memory. The contract lives in `AGENTS.md`.

## Steps

1. **Find pages.** Grep the wiki frontmatter and pages (`rg -i <terms> wiki/`, `rg '^type: <type>' wiki/`, `rg 'sources:.*<source>' wiki/`). Navigate by frontmatter, not by `index.md` rows — `index.md` is a static Base view.
2. **Read and answer.** Read the relevant pages (`concepts/`, `entities/`, `topics/`, `queries/`); answer with `[[Page]]` links and raw locators from their `sources`. State explicitly what is sourced and what is inference. When the wiki cannot answer, say so — the gap may be a `read` or research job.
3. **Offer to file.** Ask first; only on the human's yes:
   - write `wiki/queries/<Question>.md` (question → answer → citations) with `type: query`, `tags`, `sources`, `updated`, and `## Related` with ≥2 links;
   - append `## [YYYY-MM-DD] query | <question>` to `log.md` with `- pages:`.

   Un-filed conversational queries leave no trace — no log entry.
__VAULT_EOF__

cat > "$TARGET/.agents/skills/lint/SKILL.md" <<'__VAULT_EOF__'
---
name: lint
description: Health-check the wiki — orphan pages, broken and red links, duplicate pages, stale or superseded claims, contradictions without cross-flags, invalid frontmatter, pages with <2 Related links. Use when the user says "lint", "check the wiki", or "health-check the vault".
---

# Lint

Health-check the wiki. Report first; edit only on the human's yes. The contract lives in `AGENTS.md`.

## Steps

1. **Scan.** Check every page in `wiki/{concepts,entities,topics,queries}/` for:
   - broken `[[wikilinks]]` and red links (pages mentioned but missing);
   - orphan pages with no inbound links;
   - missing/invalid frontmatter (`type` matching the folder, `tags`, `sources`, `updated`; no `title` field);
   - pages without ≥2 `## Related` links;
   - duplicate or mergeable pages;
   - stale claims superseded by newer sources;
   - contradictions lacking the `> [!warning]` cross-flag.
2. **Report.** Group findings: problem → pages → suggested fix. Write nothing yet.
3. **Fix on yes.** Apply only the fixes the human approves, then append one `## [YYYY-MM-DD] lint | <summary>` entry to `log.md` with `- pages:`.
__VAULT_EOF__

ln -sfn AGENTS.md "$TARGET/CLAUDE.md"
ln -sfn ../.agents/skills "$TARGET/.claude/skills"

echo "scaffolded reading wiki in $TARGET"
