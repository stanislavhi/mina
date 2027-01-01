# CLAUDE.md

This repo holds the Mina method: how AI coding assistants keep durable project knowledge in a `mina/` folder. It is documentation plus small optional adapters, not an application.

## Layout

- `prompt/`: what the agent reads. `MINA.md` is the method and the canonical source; `plan-template.md`, `boundary-contract.md` and `audit.md` are the files it refers to.
- `adapters/`: optional setups per tool (`agents-md/`, `claude-code/`, `pi/`).
- `docs/`: optional engineering rules for humans (`engineering-rules.md`).
- `tools/mina-check/`: dependency-free checker (plain ESM, Node 18.3+), published to npm as `mina-check`. Pure logic in `core.mjs`, git access in `git.mjs`, CLI in `mina-check.mjs`.
- `tools/release/`: version-marker check and release-notes extraction used by CI and `release.yml`.
- `CHANGELOG.md`: release history and what each kind of version bump means.
- `examples/mina/`: a sample filled-in Mina.
- `assets/`: `logo.svg` (the mark, no text) and `social-preview.png` (1280×640, uploaded in repo settings).
- `LICENSE` (MIT) and `THIRD-PARTY-NOTICES.md` (FJ Zeit's MIT notice for Lode Coding).

## Rules

- After editing `prompt/MINA.md`, rebuild `adapters/claude-code/mina-agent.md`: its frontmatter block followed by the full `prompt/MINA.md`. The two must not drift.
- Keep FJ Zeit's copyright and MIT notice in `THIRD-PARTY-NOTICES.md`, and the Credits section in `README.md`. If a new file copies from `fjzeit/lode`, list it there.
- No personal, employer or machine-specific content (names of teams, internal tools, `/Users/...` paths). Examples use the fictional invoice service.
- Tests: `cd adapters/pi/pi-mina-nudge && node --experimental-strip-types --test test/*.test.ts`; `cd tools/mina-check && node --test test/*.test.mjs`.
- `node tools/mina-check/mina-check.mjs --mina examples/mina` must stay clean: the example Mina is the checker's reference input.

## Releasing

One version for the whole repo, recorded in three places that CI keeps in agreement (`tools/release/check-version.sh`): the `<!-- mina vX.Y.Z -->` first line of `prompt/MINA.md`, `tools/mina-check/package.json`, and a `## [X.Y.Z] - YYYY-MM-DD` heading in `CHANGELOG.md`.

1. Add changes under `## [Unreleased]` in `CHANGELOG.md` as they land. Pick the bump by the rules at the top of that file.
2. To release: move them under a new version heading, update the stamp and `package.json`, rebuild `mina-agent.md`, merge.
3. Tag `vX.Y.Z` on `main` and push the tag. `release.yml` checks the markers, runs the tests, creates the GitHub release with `prompt/MINA.md` and `mina-agent.md` attached, and publishes `mina-check` to npm when the `NPM_TOKEN` secret is set.
