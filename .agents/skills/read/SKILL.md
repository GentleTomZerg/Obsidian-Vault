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
