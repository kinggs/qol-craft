# AGENTS.md

Profile: docs

Read this before working in this repository. The rules in [`CONTRIBUTING.md`](CONTRIBUTING.md) apply to people and coding agents alike; this file is the repo map and the invariants to preserve.

## What This Repository Is

`qol-craft` is an MIT-licensed, game-agnostic **knowledge base, curated Vanilla+ QoL catalog, multiplayer architecture guide, and reusable agent skill** for building clean, well-tested, co-op-first game mods.

Each game's actual mod lives in its **own dedicated repository** (named `qol-craft-<game>`, e.g., `qol-craft-planet-crafter`, holding all game-specific code, pure-logic tests, build/deploy scripts, and repo-local game skills) rather than inside a monorepo here. Do not add game-specific mod code, scripts, duplicate starter-project boilerplate, or compiled mod binaries to `qol-craft`. If asked to build or scaffold a game mod while the session is opened inside `qol-craft`, stop before writing files and direct the user to create and open a separate `qol-craft-<game>` git repository outside `qol-craft`.

## The Map

| Path | What it holds |
|---|---|
| `README.md` | Project overview, Two-Tier Vanilla+ boundary, Stage 1 status, repo map, living mod index, and licence summary. |
| `ROADMAP.md` | Phase 2 multi-game & beyond-storage roadmap (Wave 1: *Stardew Valley*, *Raft*, *StarRupture*; Wave 2: *Graveyard Keeper 2*, *Romestead*, *Windrose*) and mandatory clean-room research gate. |
| `catalog/qol-catalog.md` | Curated cross-game QoL primitives (`Storage`, `Inventory`, `Building & Upgrading`, `Input`, `HUD`, `Navigation`), bidirectional target-stock restock, asymmetric containers, UX benchmarks, and Tier 1 (Vanilla+) vs. Tier 2 (Comfort) boundary. |
| `catalog/reference-implementations.md` | Clean-room index of vanilla UX benchmarks and notable community mods with explicit license boundaries. |
| `architecture/multiplayer-patterns.md` | Comparative study of 8 multiplayer modding ecosystems (including Unity NGO / *The Planet Crafter*), the 4 transaction patterns, contention/watcher-baseline/sidecar-sync invariants, and 3-layer verification. |
| `playbook/engineering-playbook.md` | Cross-game mod engineering playbook (pure-logic linked tests, fast assembly & prefab inspection, Unity 6/UI/HUD toast pitfalls, hot-path/logging hygiene, two-speed gates, Day-1 OSS baseline & Pre-Publish Gate, and Windows ↔ Linux/Proton co-op dev loop). |
| `playbook/live-testing-guide.md` | Reusable manual playtest & multi-agent parallel evaluation protocol (Stages 0 + A–E, frozen baseline save, 5-press `G` benchmark, sidecar save-sync check, vanilla safety, and co-op matrix). |
| `field-notes/raft-qol.md` | Concrete co-op engineering lessons harvested from `kinggs/raft-qol` (`fix/mp-correctness`). |
| `field-notes/planet-crafter-try1.md` | Greenfield Attempt #1 lessons, commit ledger, and Unity 6 / NGO traps harvested from `kinggs/qol-craft-planet-crafter-try1-gemini`. |
| `field-notes/planet-crafter-try2.md` | Attempt #2 multi-agent bake-off report (`try2-codex`, `try2-gemini`, `try2-claude`), 11 harvested lessons, and verbatim reproducibility appendix. |
| `.agents/skills/qol-mod-engineering/` | Reusable agent skill (`SKILL.md` + 3 focused `references/`) for auditing, designing, or onboarding a QoL mod in any game. |
| `CREDITS.md` | Attribution and explicit licence boundary for every external mod, game, and reference studied. |

## Non-Negotiable Invariants

1. **Zero proprietary or GPL code leaks:** Never commit game DLLs, decompiled game source, proprietary assets, or copied code from GPL/source-available mods. Describe patterns and architectural lessons in original prose; link upstream repos instead.
2. **Zero personal leaks:** Never commit hardcoded user home paths (`C:\Users\<name>\...`), hostnames, credentials, or private machine details. Parameterize scripts cleanly.
3. **Keep the skill lean (anti-rot):** Keep `.agents/skills/qol-mod-engineering/` focused on durable workflows and checklists. Do not duplicate volatile version numbers, test counts, or full source listings inside the skill; link to canonical docs instead.
4. **Preserve the Two-Tier Boundary:** Keep Tier 1 (Vanilla+ Core: zero game-rule/balance/save changes) cleanly separated from Tier 2 (Comfort / Relaxed, opt-in off by default) across all docs.
5. **Be honest about evidence:** When adding field notes or multiplayer claims, distinguish what was verified in live two-machine co-op vs. solo smoke vs. static inspection vs. researched from docs.
6. **No game mods inside `qol-craft`:** Refuse to scaffold or write game-specific mod source, project files, or build scripts inside this repository. Mod builds belong in a dedicated local `qol-craft-<game>` repository outside `qol-craft`.
