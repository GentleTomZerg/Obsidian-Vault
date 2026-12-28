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
