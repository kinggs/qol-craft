# Contributing

Contributions are welcome from people and coding agents alike. The same rules hold for both.

One person maintains this repository in spare time. Replies may be slow. Small, focused pull requests that keep the docs sharp and honest get merged soonest.

## What Makes a Great Contribution

- **Battle-tested field notes:** Real co-op or singleplayer modding lessons from a game you actually built and played (`field-notes/<game>.md`), clearly stating what was verified live vs. inferred.
- **Multiplayer architecture critiques:** Edge cases, race conditions, or ecosystem patterns we missed in [`architecture/multiplayer-patterns.md`](architecture/multiplayer-patterns.md).
- **QoL catalog refinements:** Clean Vanilla+ primitives or UX benchmarks from games/mods that nail ergonomics without breaking vanilla rules.
- **Agent skill improvements:** Sharper checklists or pitfalls in [`.agents/skills/qol-mod-engineering/`](.agents/skills/qol-mod-engineering/SKILL.md) without bloating or duplicating canonical docs.

## Working With Coding Agents

Nearly everything here was written in collaboration with coding agents, so AI-assisted PRs are welcome. Three things are asked of any PR:

1. **Say which tool helped** (if an agent assisted).
2. **Be able to explain the change yourself** — especially trade-offs and edge cases.
3. **Be explicit about verification** — distinguish observed runtime behavior (with game build / loader version) from static code reading or documentation research.

## Rules Before Opening a PR

- Read [`AGENTS.md`](AGENTS.md) first.
- **Never commit** game DLLs, decompiled game code, proprietary assets, personal file paths, or code copied from non-MIT / source-available repositories.
- If you reference a new mod, framework, or game architecture, add its attribution and licence note to [`CREDITS.md`](CREDITS.md).
- Make small commits with plain-English messages (one intent per commit).

## Contributor credit

The maintainer names outside contributors in the pull request and preserves their authorship in the squash commit. When a commit has multiple authors, the maintainer includes a `Co-authored-by` trailer for each additional author using their preferred public credit details.
