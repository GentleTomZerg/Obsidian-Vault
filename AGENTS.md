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
