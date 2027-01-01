# Changelog

Notable changes to the Mina method and its tools. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

Versions follow [Semantic Versioning](https://semver.org), read for a method:

- **Major:** existing `mina/` folders or agent behaviour must change to follow it (a mandatory file renamed or removed, the map format changed, a rule dropped or reversed).
- **Minor:** a new rule, section, adapter or tool option that existing Minas can adopt without changes.
- **Patch:** wording and fixes that change no behaviour.

Before 1.0.0, a minor version may also include breaking changes; they are called out under **Changed**.

## [Unreleased]

### Changed

- The method moved to `prompt/MINA.md`, with the files it refers to next to it: `prompt/plan-template.md`, `prompt/boundary-contract.md`, `prompt/audit.md` (previously in `docs/`). `MINA.md` now names them as siblings. Update copies and symlinks that point at the old paths; the release asset is still `MINA.md`.

### Fixed

- The release workflow updates a release that already exists for the tag (title, notes, attached `MINA.md` and `mina-agent.md`) instead of failing.

## [0.1.0] - 2026-12-18

First public release.

### Added

- `MINA.md`: the method. An AI-owned `mina/` folder of current-state markdown, decomposed by the project's resolved architecture and indexed by `mina-map.md` with a "read when" trigger per file. Covers integration boundaries, build/test/run knowledge, how to operate deployed services (logs, metrics, traces, alerts and runbooks), a no-secrets rule for every Mina file, data facts for repos that own tables, a planning loop, and a settle checklist that runs whenever work settles (confirmation, a commit or push on the user's go, a merged PR, a correction).
- Adapters: an `AGENTS.md` snippet, a Claude Code agent file and launcher, and pi extensions (system-prompt append, settle nudge, lifecycle prompts).
- `tools/mina-check`: dependency-free checker for broken `path:line` pointers and links, map gaps and missing triggers, oversized files, and Mina files whose code changed since their last update.
- `docs/audit.md`: on-demand prompt that checks Mina claims against the code.
- `docs/plan-template.md`, `docs/boundary-contract.md`, `docs/engineering-rules.md`.
- `examples/mina/`: a filled-in Mina for a sample invoice service.

[Unreleased]: https://github.com/stanislavhi/mina/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/stanislavhi/mina/releases/tag/v0.1.0
