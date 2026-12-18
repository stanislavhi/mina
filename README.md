<p align="center"><img src="assets/logo.svg" alt="Mina logo: two sunlit mountain peaks forming an M, with a timber mine entrance between them" width="112"></p>

<h1 align="center">Mina</h1>

Durable project knowledge for AI coding assistants. Markdown files in your repo that the assistant owns, maintains, and reads whenever a task touches an area — so it operates like it designed the system instead of reverse-engineering it from source every time.

Tool-agnostic. Works with any assistant that can read files (Copilot, Claude Code, Pi, whatever you switch to next quarter). No vendor memory, no lock-in.

Mina is a working method, not a blockchain: it is unrelated to the Mina Protocol cryptocurrency.

## The problem

An AI assistant sees your code but doesn't know your project. It can't recall why a decision was made, which patterns you follow, or what a domain term means. That context lives in your head and in review threads — invisible to the model. Every session restarts from zero and you re-explain the same things.

Mina is the persistence layer for that context. A structured set of markdown files at `mina/`, written and maintained by the assistant as a byproduct of your work, describing how the system is built and why.

## How it differs from a big AGENTS.md

The common failure mode is a single 500-line, 20k-token instruction file holding the entire project description. It is the worst option available:

- It loads in full on every request. A two-line config change pays for the whole architecture overview.
- No decomposition. The agent reads dozens of irrelevant sections to "understand the architecture," burns tens of thousands of tokens, and produces worse output.
- It rots as one monolith. Nobody can tell which parts are still true.

Mina inverts this. Knowledge is decomposed into focused files and loaded on relevance through an index (`mina-map.md`). The instruction file stays lean. The assistant pulls only the files a task needs.

If a Mina ever starts feeling like that 500-line monster, decompose it. Don't append.

## Core model

**You own the outcome.** The assistant is a fast executor with broad theory and zero judgment — a junior who types at 200wpm and makes confident mistakes. Nothing ships unless it's fully understood, ownable, and at the bar you'd defend in review. You drive with intent; you are never pulled along by the model's choices. If the assistant disappeared, you could maintain everything it produced.

**The assistant writes the Mina, not you.** You never hand-author these files. Telling the model it's writing for itself forces you to surface the design intent it needs — and it captures that better than you would by hand. Documentation stops being a chore and becomes a side effect of solving problems.

**Current state, not changelog.** Files describe how the system *is*, not its history. No "changed X to Y on date Z." When behaviour changes, the file is rewritten. The payoff: any session reads the Mina and gets truth, not archaeology. Changelog scraps, if you need them, go in git-ignored `mina/tmp/`.

**Conversational orchestration.** You converse with the assistant like you're mentoring a colleague — stating intent, correcting course, demanding a plan before code. That back-and-forth supplies the context that makes output good and the Mina rich. You orchestrate, anchor, review, refine. You don't type implementation.

**Switch, not a dial.** Mina sessions and hand-coding don't blend within a task. Either you're hand-coding with full deliberation, or you're orchestrating end-to-end through the model. Pick one per task. After a hand-coded change, tell the assistant — it reads the diff and updates the Mina.

## When to use it

Use Mina when the project earns it:

- Complex domain, multiple bounded contexts or integrations.
- Sustained, multi-session work.
- Shared codebase where the team should share the same knowledge base.
- Anything you return to after time away and have to reload "why" for.

Don't bother for:

- Throwaway scripts and spikes.
- Trivial changes with no future knowledge value — a dependency bump doesn't belong in the Mina.

An unfed Mina rots and misleads. If you won't maintain it, don't install it.

## Structure

```
mina/
├── summary.md          # one-paragraph living snapshot
├── terminology.md      # domain language — short (term — meaning) lines
├── practices.md        # patterns and antipatterns — what to do, what not to do
├── architecture.md     # resolved architecture style + folder mapping
├── build-test.md       # build/run/test commands + test strategy
├── operations.md       # optional, deployed services: where logs, metrics, traces live; alerts and runbook links
├── mina-map.md         # index: one line per file — what it holds — read when <task>
├── tables-schema.md    # optional, pipeline repos: data facts for the tables they own or write
├── tmp/                # untracked session state: scratchpad, handovers, implementation plans
└── <boundary>/         # one subtree per architectural boundary
    └── summary.md + *.md   # one topic per file, ≤250 lines
```

[`examples/mina/`](./examples/mina) is a filled-in Mina for a sample invoice service.

Mina is committed with your code, so it never holds secrets, credentials or personal data, only where they are kept.

## Architecture detection

Mina does not assume a style. At bootstrap it inspects the codebase, infers the architecture from structural signals, proposes a decomposition, and waits for you to confirm or correct. The decision is recorded in `architecture.md` and resolved once.

## Data facts

Repos that own or write tables keep the facts the code does not show quickly: relations and cardinality, how rows are written or versioned, and differences between environments. They live in each module's Mina files, or in one `tables-schema.md` in a pipeline repo. Columns stay in the code, linked as `path:line`. Anything read from a live system (row counts, the columns a view exposes) carries its as-of date, its source and the event that makes it stale.

The assistant reads these facts before querying a schema or saying what a table or endpoint holds, and writes a re-checked result back in the same turn.

## Session lifecycle

- **Anchor** (start) — reads `mina-map.md`, `summary.md`, `terminology.md`.
- **Every task** — the map is an index, not a read. Before editing an area, the assistant opens the Mina file whose "read when" matches the task. Before writing code it lists the helpers it found to reuse (or "none found"). Before saying done it reviews its own diff against `practices.md`.
- **Re-anchor** (mid-session) — when context drifts or you switch sub-tasks, discards speculative context and reloads from the map.
- **Settle** (whenever work settles — you confirm it, a commit or push is made on your go, a PR is merged, or you correct the work — and at session end) — updates touched files to current state, records decisions and rejected options, strips historical narration, checks every map line has its trigger, runs [`mina-check`](./tools/mina-check) if available, graduates `tmp/` files. At session end it also writes a handover if work is unfinished.

Review findings that a later session could repeat become antipatterns in `practices.md`, and every review is checked against them. If your repo does not track `mina/`, give it its own git history, and end each Mina commit with a `Code-Commit: <sha>` trailer naming the code commit it describes, so `mina-check` can tell which Mina files are outdated.

## Using it with your tool

The method is one file, [`MINA.md`](./MINA.md). Put it where your assistant reads instructions. [`adapters/`](./adapters) has ready setups:

- [`adapters/agents-md/`](./adapters/agents-md) — a snippet for `AGENTS.md` (Cursor, Codex, Copilot and others).
- [`adapters/claude-code/`](./adapters/claude-code) — Claude Code agent file and launcher.
- [`adapters/pi/`](./adapters/pi) — a pi extension that adds `MINA.md` to the system prompt (`/append`), an optional nudge extension that reminds the agent to update Mina when you confirm work, and lifecycle prompt shortcuts.

Adapters are optional conveniences. The method does not depend on any of them.

## Keeping it honest

An unfed Mina rots silently. Two optional tools catch it:

- [`tools/mina-check/`](./tools/mina-check) — a dependency-free checker: broken `path:line` pointers and links, map gaps and missing triggers, oversized files, and Mina files whose code changed since their last update (from git history, whether the repo tracks `mina/` or `mina/` has its own). Cheap enough for every settle, a pre-commit hook or CI.
- [`docs/audit.md`](./docs/audit.md) — an on-demand prompt that checks what Mina files claim against the code, one boundary at a time.

[`docs/engineering-rules.md`](./docs/engineering-rules.md) holds the engineering rules the author uses next to Mina (design and testability, ownership, tests first, verification, measurement integrity, comments, commits, review and debugging patterns). They are optional and independent of the method.

## Planning and bounded execution

For non-trivial work, Mina uses a two-session loop:

1. **Plan.** Produce a structured plan ([`docs/plan-template.md`](./docs/plan-template.md)) — objective, requirements, acceptance criteria, constraints, the explicit set of files execution may touch, and `path:line` pointers to authoritative code.
2. **Execute from the plan.** A fresh session implements from the plan. For high-risk changes, an optional strict boundary is available ([`docs/boundary-contract.md`](./docs/boundary-contract.md)).

## Versions

Mina is versioned with [Semantic Versioning](https://semver.org), read for a method: major when existing `mina/` folders or agent behaviour must change, minor for new rules and tools you can adopt without changes, patch for wording. See [`CHANGELOG.md`](./CHANGELOG.md).

`MINA.md` starts with its version (`<!-- mina v0.1.0 -->`), so a repo that copies it can tell which version it runs. To pin one, take `MINA.md` from that version's [release](https://github.com/stanislavhi/mina/releases):

```sh
curl -fsSLo MINA.md https://github.com/stanislavhi/mina/releases/download/v0.1.0/MINA.md
```

## Author

Built by Stanislav Hiznicenco. For questions, help adopting Mina in a team, or a workshop, open an issue or reach out through [GitHub](https://github.com/stanislavhi).

## Credits

Mina extends the [Lode Coding](https://fjzeit.github.io/lode) method by FJ Zeit for engineering work. Parts of `MINA.md` come from [`fjzeit/lode`](https://github.com/fjzeit/lode) under the MIT License; see [`THIRD-PARTY-NOTICES.md`](./THIRD-PARTY-NOTICES.md).

## License

[MIT](./LICENSE).
