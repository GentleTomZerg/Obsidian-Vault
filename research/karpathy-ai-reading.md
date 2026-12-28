# Research: Karpathy's AI-reading method / LLM-maintained knowledge base

Issue: GentleTomZerg/Obsidian-Vault#18 ("Karpathy's AI-reading method") · Research compiled 2026-12-28.
Status: evidence file, not a wiki page. All claims labelled direct evidence / interpretation / researcher inference.

## Summary

Andrej Karpathy's documented pattern is called **"LLM Knowledge Bases"** (X thread, 2 Apr 2026) and **"LLM Wiki"** (gist idea file, 4 Apr 2026): raw sources sit in an immutable `raw/` directory; an LLM incrementally compiles and maintains a markdown wiki between the user and the sources; an `index.md` and append-only `log.md` let the LLM navigate without embedding RAG; and three named operations — **ingest, query, lint** — plus filing query answers back into the wiki make the knowledge compound. He explicitly frames the human as curator/questioner/explorer and the LLM as the writer of the wiki ("Obsidian is the IDE; the LLM is the programmer; the wiki is the codebase").

Separately, his own reading habit (X post, 18 Nov 2025) is **pass 1 manual, pass 2 "explain/summarize", pass 3 Q&A**, supported by his `reader3` EPUB reader; he does not present this as part of the LLM Wiki gist, and he gives no canonical directory tree, schema, `AGENTS.md`, or prompt — the gist is explicitly "intentionally abstract". Community guides add the specifics and the phrase "Karpathy's AI-reading method"; those specifics are not his.

## Findings

### A. The primary pattern: "LLM Knowledge Bases" → "LLM Wiki"

1. **Two primary documents, four days apart, cover the same pattern.**
   - **Claim:** Karpathy first described the method in an X post on 2 Apr 2026, then published a distilled "idea file" gist on 4 Apr 2026 after the post went viral.
   - **Sources:** [X post, 2026-04-02 20:42 UTC](https://x.com/karpathy/status/2039805659525644595) (text via [Thread Navigator](https://threadnavigator.com/thread/2039805659525644595/), [teapawt mirror](https://teapawt.org/karpathy/status/2039805659525644595)); [X follow-up, 2026-04-04 16:45 UTC](https://x.com/karpathy/status/2040470801506541998); [gist `karpathy/442a6bf.../llm-wiki.md`](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f), created 2026-04-04 16:25:13 UTC, commit `ac46de1`, 75 lines, single revision.
   - **Support:** Direct evidence. Follow-up tweet: *"Wow, this tweet went very viral! I wanted share a possibly slightly improved version of the tweet in an "idea file". The idea of the idea file is that in this era of LLM agents, there is less of a point/need of sharing the specific code/app, you just share the idea, then the other person's agent customizes & builds it for your specific needs."* GitHub API confirms one commit only (the later `updated_at` is comment activity, not edits).
   - **Confidence:** high.

2. **Core idea: compile once, keep current — opposed to query-time RAG.**
   - **Claim:** The wiki is a persistent, compounding artifact interposed between raw sources and the user, not a retrieval index.
   - **Sources:** [gist, "The core idea"](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f).
   - **Support:** Direct evidence: *"Instead of just retrieving from raw documents at query time, the LLM **incrementally builds and maintains a persistent wiki** — a structured, interlinked collection of markdown files that sits between you and the raw sources."* … *"The knowledge is compiled once and then kept current, not re-derived on every query."* … *"the wiki is a persistent, compounding artifact."* X post: *"I thought I had to reach for fancy RAG, but the LLM has been pretty good about auto-maintaining index files and brief summaries of all the documents and it reads all the important related data fairly easily at this ~small scale."*
   - **Confidence:** high.

3. **Three-layer architecture: raw sources / wiki / schema.**
   - **Claim:** The only named structural layers are: immutable raw sources; an LLM-owned wiki directory; and a schema document (`CLAUDE.md` for Claude Code or `AGENTS.md` for Codex).
   - **Sources:** [gist, "Architecture"](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f); [X post](https://x.com/karpathy/status/2039805659525644595).
   - **Support:** Direct evidence. Gist: *"Raw sources — your curated collection of source documents. Articles, papers, images, data files. These are immutable — the LLM reads from them but never modifies them. This is your source of truth."* *"The wiki — a directory of LLM-generated markdown files. Summaries, entity pages, concept pages, comparisons, an overview, a synthesis. The LLM owns this layer entirely. It creates pages, updates them when new sources arrive, maintains cross-references, and keeps everything consistent. You read it; the LLM writes it."* *"The schema — a document (e.g. CLAUDE.md for Claude Code or AGENTS.md for Codex) that tells the LLM how the wiki is structured, what the conventions are, and what workflows to follow when ingesting sources, answering questions, or maintaining the wiki. This is the key configuration file — it's what makes the LLM a disciplined wiki maintainer rather than a generic chatbot. You and the LLM co-evolve this over time…"*
   - **Confidence:** high.

4. **The three named operations are ingest, query, lint.**
   - **Claim:** Karpathy names exactly three operations, with concrete steps for each; query outputs are filed back as pages.
   - **Sources:** [gist, "Operations"](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f); [X post, "Data ingest / Q&A / Output / Linting"](https://x.com/karpathy/status/2039805659525644595).
   - **Support:** Direct evidence.
     - **Ingest:** *"the LLM reads the source, discusses key takeaways with you, writes a summary page in the wiki, updates the index, updates relevant entity and concept pages across the wiki, and appends an entry to the log. A single source might touch 10-15 wiki pages. Personally I prefer to ingest sources one at a time and stay involved — I read the summaries, check the updates, and guide the LLM on what to emphasize. But you could also batch-ingest many sources at once with less supervision."*
     - **Query:** *"The LLM searches for relevant pages, reads them, and synthesizes an answer with citations. Answers can take different forms depending on the question — a markdown page, a comparison table, a slide deck (Marp), a chart (matplotlib), a canvas. The important insight: **good answers can be filed back into the wiki as new pages.**"*
     - **Lint:** *"Periodically, ask the LLM to health-check the wiki. Look for: contradictions between pages, stale claims that newer sources have superseded, orphan pages with no inbound links, important concepts mentioned but lacking their own page, missing cross-references, data gaps that could be filled with a web search."*
     - X post linting: *"I've run some LLM "health checks" over the wiki to e.g. find inconsistent data, impute missing data (with web searchers), find interesting connections for new article candidates, etc."*
   - **Confidence:** high.

5. **Index and log are the navigation layer — explicitly a substitute for embedding RAG at moderate scale.**
   - **Claim:** `index.md` (content-oriented catalog, read first on queries) and `log.md` (chronological, append-only, parseable) are the two special files; the pattern is claimed to work at roughly 100 sources / hundreds of pages without embeddings.
   - **Sources:** [gist, "Indexing and logging"](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f).
   - **Support:** Direct evidence.
     - *"index.md is content-oriented. It's a catalog of everything in the wiki — each page listed with a link, a one-line summary, and optionally metadata like date or source count. Organized by category (entities, concepts, sources, etc.). The LLM updates it on every ingest. When answering a query, the LLM reads the index first to find relevant pages, then drills into them. This works surprisingly well at moderate scale (~100 sources, ~hundreds of pages) and avoids the need for embedding-based RAG infrastructure."*
     - *"log.md is chronological. It's an append-only record of what happened and when — ingests, queries, lint passes. A useful tip: if each entry starts with a consistent prefix (e.g. `## [2026-04-02] ingest | Article Title`), the log becomes parseable with simple unix tools — `grep "^## \[" log.md | tail -5` gives you the last 5 entries."*
   - **Confidence:** high.

6. **Tooling: Obsidian as frontend, Web Clipper, local image download, optional CLI search (`qmd`), Marp/Dataview, plain git.**
   - **Claim:** Suggested tooling is all optional; the core store is a directory of markdown files in git.
   - **Sources:** [gist, "Optional: CLI tools" and "Tips and tricks"](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f); [X post, "IDE / Extra tools"](https://x.com/karpathy/status/2039805659525644595).
   - **Support:** Direct evidence.
     - Obsidian Web Clipper converts web articles to markdown; set Obsidian attachment folder to `raw/assets/` and bind "Download attachments for current file"; *"LLMs can't natively read markdown with inline images in one pass — the workaround is to have the LLM read the text first, then view some or all of the referenced images separately"*.
     - *"qmd is a good option: it's a local search engine for markdown files with hybrid BM25/vector search and LLM re-ranking, all on-device. It has both a CLI (so the LLM can shell out to it) and an MCP server (so the LLM can use it as a native tool)."* (link: github.com/tobi/qmd)
     - *"The wiki is just a git repo of markdown files. You get version history, branching, and collaboration for free."*
     - X post: *"I vibe coded a small and naive search engine over the wiki, which I both use directly (in a web ui), but more often I want to hand it off to an LLM via CLI as a tool for larger queries."*
   - **Confidence:** high.

7. **Human and LLM roles; explicitly not fully autonomous at the writing stage.**
   - **Claim:** Karpathy says the LLM writes and maintains the wiki; the human sources, directs, questions, and reviews. He adds in replies that ingest is manual/one-by-one for him today.
   - **Sources:** [gist, "The core idea" / "Why this works"](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f); [X reply, 2026-04-02](https://x.com/karpathy/status/2039812403962253744); [X post](https://x.com/karpathy/status/2039805659525644595).
   - **Support:** Direct evidence. Gist: *"You never (or rarely) write the wiki yourself — the LLM writes and maintains all of it. You're in charge of sourcing, exploration, and asking the right questions."* … *"The human's job is to curate sources, direct the analysis, ask good questions, and think about what it all means. The LLM's job is everything else."* … *"Obsidian is the IDE; the LLM is the programmer; the wiki is the codebase."* Reply: *"Atm it's not a fully autonomous process, I add every source manually, one by one and I am in the loop, especially in early stages. After a while, the LLMs "gets" the pattern and the marginal document is a lot easier, I just say "file this new doc to our wiki: (path)"."*
   - **Confidence:** high.

8. **Why he says it works: maintenance cost collapses.**
   - **Claim:** The argued bottleneck is bookkeeping, not reading/thinking; LLMs remove it and can touch many files in one pass.
   - **Sources:** [gist, "Why this works"](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f).
   - **Support:** Direct evidence: *"The tedious part of maintaining a knowledge base is not the reading or the thinking — it's the bookkeeping."* … *"Humans abandon wikis because the maintenance burden grows faster than the value. LLMs don't get bored, don't forget to update a cross-reference, and can touch 15 files in one pass."* He also links the idea in spirit to Vannevar Bush's Memex (1945).
   - **Confidence:** high.

9. **Explicitly abstract: no canonical file tree, schema text, or prompt.**
   - **Claim:** Karpathy does not publish an `AGENTS.md`, directory tree, page template, or prompt; he says those are for each user and their agent to co-evolve.
   - **Sources:** [gist, closing "Note"](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f); [follow-up post](https://x.com/karpathy/status/2040470801506541998).
   - **Support:** Direct evidence: *"This document is intentionally abstract. It describes the idea, not a specific implementation. The exact directory structure, the schema conventions, the page formats, the tooling — all of that will depend on your domain, your preferences, and your LLM of choice. Everything mentioned above is optional and modular — pick what's useful, ignore what isn't."* Follow-up: *"It's intentionally kept a little bit abstract/vague because there are so many directions to take this in."* A GitHub search of his public repos updated since 2025 found no `llm-wiki` implementation repo (results: nanochat, micrograd, karpathy.github.io, autoresearch, jobs, rustbpe, hn-time-capsule, llm-council, reader3, nanoGPT, rendergit, llm.c).
   - **Confidence:** high.

### B. What he says about reading itself (separate from the wiki gist)

10. **Three-pass reading with LLMs; pass 1 is manual.**
    - **Claim:** In Nov 2025 Karpathy described reading everything with LLMs in three passes: manual read, then LLM explain/summarize, then Q&A.
    - **Sources:** [X post, 2025-11-18 00:29 UTC](https://x.com/karpathy/status/1990577951671509438) (text via [teapawt mirror](https://teapawt.org/karpathy/status/1990577951671509438)).
    - **Support:** Direct evidence: *"I'm starting to get into a habit of reading everything (blogs, articles, book chapters,…) with LLMs. Usually pass 1 is manual, then pass 2 "explain/summarize", pass 3 Q&A. I usually end up with a better/deeper understanding than if I moved on. Growing to among top use cases."* He adds a writer-side prediction about writing for LLMs rather than only for humans.
    - **Confidence:** high (text; date from mirror).

11. **Mechanics of his reading workflow: copy-paste, "instant reading group on demand", no special AI tool required.**
    - **Claim:** He copies text into whichever LLM he is using; the benefit he attributes is partly the active-manipulation / reading-group effect.
    - **Sources:** [X reply, 2025-11-18](https://x.com/karpathy/status/1990580578287300816); [X reply, 2025-11-18](https://x.com/karpathy/status/1990581548169769099); [reader3 tweet, 2025-11-18](https://x.com/karpathy/status/1990612045700739548); [reader3 repo](https://github.com/karpathy/reader3) (created 2025-11-18T02:37Z); [reader3 README](https://raw.githubusercontent.com/karpathy/reader3/master/README.md).
    - **Support:** Direct evidence. Reply: *"I just copy paste stuff around to LLM of the day (I cycle), there's no "tool"."* Reply on retention: *"In my experience it helps *a lot*. 50% of it is probably just the "instant reading group on demand" effect, where you just have to manipulate the information in some way instead of just passively attending to it."* reader3 tweet: *"I put up a simple repo I call reader3 (it's my 3rd version...) to illustrate how I read EPUBs with LLMs. Basically get some epub (e.g. Project Gutenberg is great), go chapter by chapter, and with this you can easily copy paste text to your favorite LLM."* README: *"A lightweight, self-hosted EPUB reader that lets you read through EPUB books one chapter at a time. This makes it very easy to copy paste the contents of a chapter to an LLM, to read along."* and *"This project was 90% vibe coded just to illustrate how one can very easily read books together with LLMs. … I'm not going to support it in any way… Code is ephemeral now and libraries are over, ask your LLM to change it in whatever way you like."*
    - **Confidence:** high.

12. **Earlier (Dec 2024) framing: an "AI book club" with context engineering and query types.**
    - **Claim:** Karpathy has long wanted an AI reading companion conditioned on surrounding book content, with a design space for context construction and query types.
    - **Sources:** [X post, 2024-12-11 17:22 UTC](https://x.com/karpathy/status/1866896395363553418); [reply, 2024-12-11](https://x.com/karpathy/status/1866902647804203363); [reply, 2024-12-12](https://x.com/karpathy/status/1867293153361113357).
    - **Support:** Direct evidence. *"One of my favorite applications of LLMs is reading books together. I want to ask questions or hear generated discussion (NotebookLM style) while it is automatically conditioned on the surrounding content."* Reply: *"I want to highlight some text in the pdf, pull out the highlight, the preceding text of the chapter, maybe the generated summaries of the other chapters, put it all together, attach nearby images if any… there's a whole design space on how to build the context before you submit different kinds of queries to the AI book club. Queries like explain, discuss, argue in favor or opposed, take notes, create anki cards, generate quiz or exercises for thinking through the content, …"* Reply: *"The most amusing part is that it is me reading Aurelius' Meditations that sparked the tweet in the first place, where I found the LLM incredibly helpful to help interpret the text and "translate" it more into modern language and give context."*
    - **Confidence:** high.

13. **`llm-council` is a reading-side experiment, not a knowledge-base repo.**
    - **Claim:** The repo issue #18 mentions (`karpathy/llm-council`, created 2025-11-22) is a multi-model Q&A web app built to compare LLMs while reading, not an LLM Wiki implementation.
    - **Sources:** [llm-council README](https://raw.githubusercontent.com/karpathy/llm-council/master/README.md).
    - **Support:** Direct evidence: *"This project was 99% vibe coded as a fun Saturday hack because I wanted to explore and evaluate a number of LLMs side by side in the process of reading books together with LLMs."* The README describes 3-stage query orchestration (parallel first opinions → anonymized review/rank → chairman synthesis); no wiki, raw directory, index, or log.
    - **Confidence:** high.

14. **Note-taking: the "append-and-review note" is a separate pre-LLM method.**
    - **Claim:** Karpathy's documented note-taking system (19 Mar 2025) is one giant Apple Note, append on top, periodic skimming/review, minimal tags. He does not connect it to the LLM Wiki in the retrieved primary sources; a gist commenter suggested combining them.
    - **Sources:** [Karpathy, "The append-and-review note" — karpathy.bearblog.dev, 2025-03-19](https://karpathy.bearblog.dev/the-append-and-review-note/); [gist comment by `expectfun`, 2026-04-04](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f#gistcomment-6078984) (comment ID from API `6078984`).
    - **Support:** Direct evidence (post) + interpretation (the link to LLM Wiki is only a commenter's suggestion, not Karpathy's). Post: *"I maintain one single text note in the Apple Notes app just called "notes"."* … *"Any time any idea or any todo or anything else comes to mind, I append it to the note on top, simply as text."* … *"I don't find that tagging these notes with any other structured metadata (dates, links, concepts, tags) is that useful and I don't do it by default. The only exception is that I use tags like "watch:", "listen:", or "read:"…"* … *"One text note ftw."*
    - **Confidence:** high for the post; medium for "separate from LLM Wiki" (absence of connection in retrieved sources).

### C. What is Karpathy's vs. community extrapolation

15. **Directly attributable to Karpathy (primary artifacts retrieved):** the Apr 2, 2026 X thread; the Apr 4, 2026 follow-up X post; the `llm-wiki.md` gist (archived at commit `ac46de1`); his replies in those threads (manual ingest, staying in the loop, possible future video); the Nov 18, 2025 reading tweet and replies; `reader3` repo/README; the Dec 2024 book-reading posts; `llm-council` README; the Mar 19, 2025 append-and-review post. Labels he uses: "LLM Knowledge Bases", "LLM Wiki", "idea file". He does **not** use the phrases "Karpathy's AI-reading method" or "reading like Karpathy" in the retrieved material. **Support:** direct evidence + interpretation of labels. **Confidence:** high.

16. **Community extrapolation (secondary; do not cite as Karpathy's own instructions):**
    - The named "Three-Pass Reading Method" and detailed pass-3 procedures (e.g. "Based on your notes from the first pass…") — Karpathy's tweet only says "pass 1 is manual, then pass 2 'explain/summarize', pass 3 Q&A". Example: [xugj520.cn explainer](https://www.xugj520.cn/en/archives/ai-powered-reading-method.html) (secondary, expanded).
    - Concrete file trees, schemas, slash commands, and walkthroughs (e.g. a "Reading a Book … Imagine reading War and Peace" walkthrough, directory layouts, `AGENTS.md` templates): [agentpedia "Complete Guide"](https://agentpedia.codes/blog/karpathy-llm-wiki-idea-file), [ronancodes "LLM Wiki Docs"](https://ronancodes.github.io/llm-wiki/docs/research/karpathy/), [implicator.ai](https://www.implicator.ai/karpathys-llm-wiki-got-16-million-views-the-code-isnt-the-point-2/). None of these specifics appear in the gist.
    - Community implementations and comment-thread schemas: e.g. `breferrari/obsidian-mind` (linked in a [reply to the follow-up post](https://x.com/brennoferrari/status/2040472638301127010)), `Lameda12/my-llm-wiki` (linked by `@AmadiSabit`), and schemas posted in gist comments (`.brain/index.md`, etc.). These are third-party designs, not Karpathy's.
    - Merging the append-and-review note with LLM Wiki: suggested by gist commenter `expectfun`, not by Karpathy.
    - **Support:** interpretation from source comparison. **Confidence:** high that the listed items are not in Karpathy's gist/thread; medium that this list is exhaustive.

### Vault implications (researcher inference — not Karpathy)

17. **Mapping to this vault's schema (inference only):** the vault's `raw/`, `wiki/`, `AGENTS.md`, `index.md`, and ingest/query/lint operations closely mirror the gist's three layers and three operations. Two differences worth a human decision:
    - The vault's **human-owned pass 1** (reading the source before ingest) comes from Karpathy's separate Nov 2025 reading habit, **not** from the LLM Wiki gist. In the gist, ingest is described as the LLM reading the source and discussing key takeaways with the human, with the human reading *summaries* and checking updates; Karpathy explicitly says he reads summaries and stays in the loop, and the human's job is curating/directing/questions. A strict "pass1 is read by the human before ingest" rule is therefore a vault design choice, not a Karpathy requirement.
    - Karpathy's gist does **not** prescribe a `## Tests` / recall loop or `## In my words`; those are vault-specific additions. Conversely, the vault's `wiki/index.md` is generated from a Base, while Karpathy's `index.md` is an LLM-maintained catalog file — same function, different mechanism. **Support:** researcher inference. **Confidence:** medium (reading of both sources).

## Contradictions

1. **"You never write the wiki" vs. "not a fully autonomous process."** Not a true contradiction but a nuance frequently flattened by community summaries: the LLM writes the wiki; Karpathy still adds every source manually, one at a time, and stays in the loop in early stages ([gist](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f); [X reply, 2026-04-02](https://x.com/karpathy/status/2039812403962253744)). Any claim that his method is "fully automated AI reading" overstates it.
2. **Pass 1 manual vs. LLM-compiled ingest.** His Nov 2025 reading habit says pass 1 is manual ([tweet](https://x.com/karpathy/status/1990577951671509438)); his Apr 2026 LLM Wiki thread says the LLM "reads the source" and the human's job is to curate, ask questions, and think, with him reading summaries/checking updates ([gist](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)). Reconcilable as two different activities (reading as a learner vs. compiling a knowledge base), but he never states that reading a source is a prerequisite for ingesting it. Flagged as unresolved.
3. **Date of the Nov 2025 reading post.** Mirrors disagree: [teapawt](https://teapawt.org/karpathy/status/1990577951671509438) shows 18 Nov 2025 00:29 UTC; [blockchain.news](https://blockchain.news/flashnews/andrej-karpathy-details-3-pass-llm-reading-workflow-and-shift-toward-writing-for-llms) says Nov 17, 2025; [unrollnow](https://www.unrollnow.com/status/1990577951671509438) displays "Sep 7" (clearly wrong/stale). Best reading: Nov 18, 2025 UTC (Nov 17 in US time zones). Confidence medium on exact calendar date, high on text.
4. **"Updated" gist.** GitHub API `updated_at` on the gist is 2026-12-28, while the commits endpoint lists exactly one commit from 2026-04-04. The later date reflects comments/subscription activity; the content was not revised. ([gist API](https://api.github.com/gists/442a6bf555914893e9891c11519de94f), [commits API](https://api.github.com/gists/442a6bf555914893e9891c11519de94f/commits)).

## Missing evidence

- **x.com could not be fetched directly** (dynamic page, 169 characters extracted). All X quotes were retrieved from mirrors (teapawt, Thread Navigator, Thread Reader App), which agree on the core texts. `source_check` was unavailable (Exa free MCP rate limit; returned `missing-evidence`), so the tweet-based claims were validated only by cross-checking mirrors and Karpathy's own linked GitHub artifacts, not by direct X or source_check. The gist and repo README/metadata were fetched directly from GitHub and are solid.
- **No Karpathy `AGENTS.md`, schema snippet, file tree, prompt, or page template exists in the retrieved material.** The gist names `raw/`, `raw/assets/`, `index.md`, `log.md`, `CLAUDE.md`/`AGENTS.md`, and a sample log prefix; that is the full extent of concrete artifacts. Anything more detailed is community-authored.
- **No Karpathy reply found in the first 100 gist comments** (out of 1,202 at fetch time); later pages were not scanned. He did discuss the gist on X (e.g. [Apr 5 post](https://x.com/karpathy/status/2040806346556428585)). Absence of a Karpathy comment in the rest of the thread is unverified.
- **Thread Reader App includes an extra closing line** — *"Oh and in the natural extrapolation, you could imagine that every question to a frontier grade LLM spawns a team of LLMs to automate the whole thing: iteratively construct an entire ephemeral wiki, lint it, loop a few times, then write a full report."* — that did not appear in the teapawt or Thread Navigator captures of the main post. It may be a second tweet in the thread; attribution is medium confidence until checked against X directly.
- **The Feb 27, 2025 "How I use LLMs" video** (YouTube `EWvNQjAaOHw`) reportedly covers "Reading with file uploads", but video extraction failed (needs Gemini API key). Not relied on for any finding.
- **No primary statement** that he uses Obsidian's Dataview, Marp, or qmd himself beyond naming them as options; the gist lists them as optional tips/tools. Also no verification that he still uses the single Apple Note from the append-and-review post.

## Sources

- Kept:
  - [llm-wiki gist (Karpathy), created 2026-04-04](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f) — the primary artifact for architecture, operations, index/log, tools, and explicit abstractness.
  - [X post "LLM Knowledge Bases", 2026-04-02](https://x.com/karpathy/status/2039805659525644595) — original public description; scale (~100 articles, ~400K words); query output filing; linting; search engine.
  - [X follow-up, 2026-04-04](https://x.com/karpathy/status/2040470801506541998) — explains "idea file" and the gist.
  - [X reply on manual ingest, 2026-04-02](https://x.com/karpathy/status/2039812403962253744) — autonomy boundary and workflow specifics.
  - [X post on reading in passes, 2025-11-18](https://x.com/karpathy/status/1990577951671509438) + replies [start](https://x.com/karpathy/status/1990580578287300816) — the reading method ("pass 1 manual, pass 2 explain/summarize, pass 3 Q&A") and its rationale.
  - [reader3 repo](https://github.com/karpathy/reader3) and [reader3 tweet, 2025-11-18](https://x.com/karpathy/status/1990612045700739548) — concrete reading-with-LLM tool and how he uses EPUBs.
  - [X post on reading books together, 2024-12-11](https://x.com/karpathy/status/1866896395363553418) + [reply](https://x.com/karpathy/status/1866902647804203363) — earlier articulation, query types, context design.
  - [The append-and-review note, 2025-03-19](https://karpathy.bearblog.dev/the-append-and-review-note/) — his note-taking method (separate from LLM Wiki).
  - [llm-council README](https://github.com/karpathy/llm-council) — clarifies that repo is a reading experiment, not a wiki implementation.
  - [teapawt](https://teapawt.org/karpathy/status/1990577951671509438), [Thread Navigator](https://threadnavigator.com/thread/2039805659525644595/), [Thread Reader App](https://threadreaderapp.com/thread/2039805659525644595.html) — mirrors used because x.com is not directly fetchable; used for verbatim text, not as independent evidence.
- Rejected/deprioritized (community/secondary; useful only as examples of extrapolation):
  - [ronancodes LLM Wiki Docs](https://ronancodes.github.io/llm-wiki/docs/research/karpathy/), [agentpedia guide](https://agentpedia.codes/blog/karpathy-llm-wiki-idea-file), [implicator.ai article](https://www.implicator.ai/karpathys-llm-wiki-got-16-million-views-the-code-isnt-the-point-2/), [Medium explainer](https://medium.com/@urvvil08/andrej-karpathys-llm-wiki-create-your-own-knowledge-base-8779014accd5), [Substack](https://mattpaige68.substack.com/p/andrej-karpathy-just-showed-us-how), [xugj520 explainer](https://www.xugj520.cn/en/archives/ai-powered-reading-method.html) — they restate Karpathy and add invented specifics ("War and Peace" walkthrough, elaborated pass-3 steps, templates).
  - [WebSeitz wiki page](https://webseitz.flux.garden/wiki/2026-04-02-KarpathyLlmKnowledgeBases), [blumify](https://blumify.io/people/andrej-karpathy/topics/reading-with-llms), [agentsocialx](https://agentsocialx.com/karpathy/ai-generated-books-and-reading) — aggregator/derived pages.
  - `jermainebrown.org` posts — secondary accounts of the reader3/video; not needed once primary README and repo were fetched.
  - GitGenius/Context7/DeepWiki — SEO mirrors of repo README; replaced by GitHub README/API.

## Next steps

1. If exact X verification is needed for the vault record, fetch the five cited statuses through an authenticated X API; current evidence relies on agreeing mirrors.
2. Optionally watch/transcribe "How I use LLMs" (Feb 27, 2025, YouTube `EWvNQjAaOHw`, "Reading with file uploads" chapter) to see whether his reading workflow changed before Nov 2025 — not decision-critical given the Nov 2025 tweet and `reader3`.
3. For the vault's own design decision, compare the vault's `AGENTS.md` conventions against the gist's three operations and two special files; the gaps to decide are (a) whether pass1 manual reading remains mandatory before ingest, and (b) whether `wiki/index.md` should stay Base-generated or become an LLM-updated catalog file like Karpathy's `index.md`. This is a human decision, not a research gap.
