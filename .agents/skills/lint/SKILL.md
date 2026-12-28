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
