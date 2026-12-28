# Log

Append-only record of wiki operations, newest at bottom.

Entry shape:

```markdown
## [YYYY-MM-DD] ingest | <source title>
- pages: [[Page]], [[Page]]
- flags: <contradictions or other flags>
```

Operations: `ingest | query | lint | init`. Recent entries: `grep "^## \[" log.md | tail -5`
