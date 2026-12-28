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
