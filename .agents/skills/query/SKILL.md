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
