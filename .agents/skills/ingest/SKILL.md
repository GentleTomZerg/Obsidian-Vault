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
