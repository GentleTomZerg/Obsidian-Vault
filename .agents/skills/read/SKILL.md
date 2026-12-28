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
