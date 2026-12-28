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
