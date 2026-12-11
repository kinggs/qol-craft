# qol-craft

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

> A game-agnostic knowledge base, curated Vanilla+ QoL catalog, multiplayer architecture guide, and reusable AI agent skill for building clean, well-tested, co-op-first game mods across survival, crafting, factory-building, and automation games.

Almost every survival, crafting, or factory game eventually hits the same wall: chests, inventories, and repetitive base-building chores that get in the way of actually playing. After years of talking about it, building more Minecraft redstone sorting machines than anyone should admit, and almost starting our own QoL mods a dozen times, coding agents finally dropped the activation energy far enough to do it properly — not as throwaway hacks, but as clean, well-tested, co-op-first mods that respect the game's vanilla rules.

What started with chests and storage widened into a curated Vanilla+ QoL catalog (storage, inventory flow, building/upgrading/blueprinting ergonomics, input, HUD telemetry, and navigation), a multiplayer architecture guide forged in live co-op, and a reusable agent skill.

---

## Current Status: Stage 1 (Attempt #2 Multi-Agent Bake-Off Solo-Verified; Stage C Vanilla Reload & Stage D Co-op Pending)

`qol-craft` is actively being validated through greenfield dry runs alongside two foundational pre-Stage-1 inputs:

1. **Mod-engineering inspiration:** Rolf Wessels' [`upgrade-planner`](https://github.com/rolfwessels/upgrade-planner) (*Oxygen Not Included*) — pure-logic linked tests without game DLLs, verification-to-claim honesty, HTML UI prototyping, license hygiene, and modular repo-local agent skills.
2. **Live multiplayer learnings:** Our fork of [`red-socket/raft-qol`](https://github.com/red-socket/raft-qol) ([`kinggs/raft-qol`](https://github.com/kinggs/raft-qol), branch `fix/mp-correctness`), where co-op multiplayer support was added and edge-case bugs were fixed while playtesting live between a Windows host and an Arch Linux/Proton guest.
3. **Attempt #1 experimental dry run (*The Planet Crafter*):** [`kinggs/qol-craft-planet-crafter-try1-gemini`](https://github.com/kinggs/qol-craft-planet-crafter-try1-gemini) verified the linked pure-logic NUnit suite, Unity NGO single-authority server model, native **Options → QoL-Craft** tab with live `STATUS` header, bidirectional Quick Deposit + Target-Stock Restock (`STO-4`/`STO-5`), asymmetric producer pull, and `Alt+Click` item locking (`INV-2`) in live solo play through `v2.206` (harvested in [`field-notes/planet-crafter-try1.md`](field-notes/planet-crafter-try1.md)).
4. **Attempt #2 multi-agent bake-off (*The Planet Crafter* `v2.208`):** Three independent agents ran in parallel against pinned `qol-craft@0ef7ef0` — [`try2-codex`](https://github.com/kinggs/qol-craft-planet-crafter-try2-codex), [`try2-gemini`](https://github.com/kinggs/qol-craft-planet-crafter-try2-gemini), and [`try2-claude`](https://github.com/kinggs/qol-craft-planet-crafter-try2-claude). All three avoided 5 out of 5 Attempt #1 rework traps on commit #1, passed live solo Stages A–B with sub-millisecond warm execution (`0.155–0.287 ms` median over 207 objects), and surfaced 11 new lessons now folded into `qol-craft` (full comparison, timings, and verbatim prompts in [`field-notes/planet-crafter-try2.md`](field-notes/planet-crafter-try2.md)). **Stage C pure-vanilla reload and Stage D live two-machine/three-player co-op verification are still pending**, and the canonical `qol-craft-planet-crafter` repository name stays reserved until graduation.

**What comes next (Phase 2):** See [`ROADMAP.md`](ROADMAP.md) for the Phase 2 plan expanding `qol-craft` beyond storage (HUD telemetry, recipe/world lookup, building/upgrading ergonomics) and beyond Unity/BepInEx (Wave 1: *Stardew Valley*, *Raft*, *StarRupture*; Wave 2: *Graveyard Keeper 2*, *Romestead*, *Windrose*).

**First Planet Crafter milestone — Quick Deposit & Bidirectional Restock.** Return from a loot run and press one key to deposit matching unprotected items into accessible communal lockers and optionally top off configured target stocks (including from output-only producers). Direct assembly inspection confirmed that *The Planet Crafter* uses single-authority server inventories (`InventoriesHandler._allWorldInventories`), allowing atomic host-side transfers without split-ownership reservations. In games that split ownership, keep guest deposits disabled until reservations, retry, and reconnect recovery are demonstrated. See the [storage acceptance criteria](catalog/qol-catalog.md) and [multiplayer verification matrix](architecture/multiplayer-patterns.md).

---

## How `qol-craft` Connects to Each Game Repo

We intentionally keep a **strict split** rather than building a multi-game monorepo or premature template boilerplate before Mod #1 proves what is genuinely reusable:

| Lives in `qol-craft` (Cross-Game) | Lives in `qol-craft-<game>` (Per-Game Repo) |
|---|---|
| Curated Vanilla+ QoL catalog & UX invariants | Actual mod source code (pure logic + thin engine/Harmony integration) |
| Cross-game multiplayer architecture patterns & tradeoffs | Independent pure-logic unit test project (`dotnet test` / `JUnit`) |
| Mod engineering playbook & onboarding protocol | Build, package, local install, and co-op dev-publish scripts |
| Harvested field notes (`field-notes/<game>.md`) | Game-specific `docs/Testing.md` (verified vs. untested matrix) & `docs/Research.md` |
| Cross-game agent skill (`.agents/skills/qol-mod-engineering/`) | Game-specific repo-local skill (`.agents/skills/<game>-mod-development/`) with build-stamped quirks |

Greenfield mods use the `qol-craft-<game>` repository naming convention (for example, `qol-craft-planet-crafter`) to avoid colliding with existing `<game>-qol` community mods, while standardizing user-facing UI tabs, headers, and toasts on **`QoL-Craft`**. Upstream forks keep their upstream name.

**Workflow for starting Mod #1 (and future games):**
1. Create a fresh local `qol-craft-<game>` git repository **outside `qol-craft`** (typically as a sibling directory) — never build a game mod inside `qol-craft`:
   ```bash
   # From the parent directory that holds qol-craft (not inside qol-craft)
   mkdir qol-craft-planet-crafter && cd qol-craft-planet-crafter
   git init
   ```
   Work locally until ready, then publish to your own GitHub account when you want to share it or push dev releases.
2. Open your coding-agent session **inside that new `qol-craft-<game>` directory** and use the kickoff prompt below.
3. Put one onboarding link in the game repo pointing to the [engineering skill](.agents/skills/qol-mod-engineering/SKILL.md) at the chosen full `qol-craft` commit on GitHub. Its relative links then resolve within that revision. Keep build-specific findings in the game repo's own skill.
4. Inspect the installed game, load the minimal mod, then exercise the first feature through its native entry point, linked logic tests and live co-op.
5. Harvest reusable findings into the field notes. Extract shared test, CI and packaging setup after a second project uses it successfully. Revisit skill syncing when the destination supports Codex and preserves the reference links.

### Example kickoff prompt

Open a session inside the new `qol-craft-<game>` repo (never inside `qol-craft`). For another game, change the title and optionally name the chore you want to remove.

> Build the first playable Vanilla+ QoL mod for **The Planet Crafter** in this dedicated game repo. Follow the `qol-mod-engineering` skill and README in `../qol-craft` (or `kinggs/qol-craft` on GitHub), using the game's agreed milestone if there is one. Ask me only about decisions that depend on how I play. Implement, package and try the feature, then tell me how to run it and what you verified.

---

## Core Philosophy

### 1. Two-Tier Quality-of-Life Boundary
We separate **friction removal** from **rule changes** cleanly:

- **Tier 1 — Vanilla+ Core (Default ON):** Removes UI, storage, input, and telemetry tedium while keeping every vanilla game rule, cost, speed, yield, balance curve, and save format untouched. Removing the mod leaves worlds 100% loadable in vanilla.
- **Tier 2 — Comfort / Relaxed (Opt-in, Off by Default):** Strictly walled off behind explicit opt-in presets or toggles when a specific game warrants comfort tweaks (e.g., keep-inventory on death, full build refund, higher gathering speed). Never silently bundled into Vanilla+.

### 2. Co-op First, Vanilla-Peer Safe
Every QoL feature is designed from day one for **real multiplayer play** (including mixed Windows host ↔ Linux/Proton co-op), not bolted onto singleplayer hooks as an afterthought:
- Prefer vanilla-compatible interactions and native state snapshots wherever possible.
- When custom mod-to-mod messaging is needed, make it **opt-in** so unmodded peers never receive unexpected packets.
- Keep world-state mutations host/server-authoritative and race-safe.

### 3. Engineered Like Real Software
- **Pure logic separated from engine hooks** and tested via fast unit tests without launching the game or shipping game DLLs.
- **Explicit evidence limits:** compiling and passing unit tests proves logic, not UI layout, input focus, save/reload, or live co-op latency.
- **Inspect real assemblies before patching** — never guess signatures, and keep decompiled artifacts out of repos and packages.
- **Upstream PR hygiene:** when contributing to someone else's mod, keep PRs idiomatic and tightly scoped; bank the broader cross-game specs, multiplayer patterns, and agent skills here.

---

## Repository Map

| Path | Purpose |
|---|---|
| [`ROADMAP.md`](ROADMAP.md) | Phase 2 roadmap: beyond-storage expansion, mandatory clean-room community-mod research gate, and multi-engine target waves (Wave 1: *Stardew Valley*, *Raft*, *StarRupture*; Wave 2: *Graveyard Keeper 2*, *Romestead*, *Windrose*). |
| [`catalog/qol-catalog.md`](catalog/qol-catalog.md) | Curated cross-game Vanilla+ QoL catalog (`Storage`, `Inventory`, `Building & Upgrading`, `Input`, `HUD`, `Navigation`), bidirectional target-stock restock, 3-role asymmetric containers, UX benchmarks, storage-saturation feedback, and the Tier 1 vs. Tier 2 boundary. |
| [`catalog/reference-implementations.md`](catalog/reference-implementations.md) | Clean-room index of vanilla UX benchmarks (*Factorio*, *Terraria*, *Grounded*, *Core Keeper*, *Satisfactory*) and notable community mods with explicit license boundaries. |
| [`architecture/multiplayer-patterns.md`](architecture/multiplayer-patterns.md) | Comparative study of multiplayer-first modding architectures across 8 game ecosystems (including Unity NGO / *The Planet Crafter*), messaging tradeoffs, transaction models, container locking/watcher baselines, guest sidecar sync, vanilla-peer coexistence, and multiplayer testing. |
| [`playbook/engineering-playbook.md`](playbook/engineering-playbook.md) | Cross-game mod engineering playbook combining `upgrade-planner`, `raft-qol`, and *The Planet Crafter* Attempt #1 & #2 practices (pure-logic tests, fast assembly & prefab inspection, Unity 6/UI/HUD toast pitfalls, hot-path/logging hygiene, two-speed gates, Day-1 OSS baseline, and Windows ↔ Linux/Proton co-op dev loop). |
| [`playbook/live-testing-guide.md`](playbook/live-testing-guide.md) | Reusable manual playtest & multi-agent parallel evaluation protocol (Stages 0 + A–E, frozen baseline save, 5-press `G` benchmark, sidecar quit-without-saving rollback, vanilla save safety, and co-op matrix). |
| [`field-notes/raft-qol.md`](field-notes/raft-qol.md) | Concrete multiplayer lessons, commits, and pitfalls harvested from our co-op fork of `raft-qol`. |
| [`field-notes/planet-crafter-try1.md`](field-notes/planet-crafter-try1.md) | Greenfield Attempt #1 lessons, commit ledger, and Unity 6 / NGO traps harvested from `kinggs/qol-craft-planet-crafter-try1-gemini` (solo-verified; co-op pending). |
| [`field-notes/planet-crafter-try2.md`](field-notes/planet-crafter-try2.md) | Attempt #2 multi-agent bake-off report (`try2-codex`, `try2-gemini`, `try2-claude`): side-by-side timings/metrics, 11 harvested lessons, and full reproducibility appendix with verbatim prompts (solo Stages A–B verified; Stage C/D pending). |
| [`.agents/skills/qol-mod-engineering/`](.agents/skills/qol-mod-engineering/SKILL.md) | Reusable agent skill + focused reference checklists for auditing, designing, or onboarding a QoL mod in any game. |

---

## Influences & Target Roadmap

| Project | Role | Engine & Loader | Notes |
|---|---|---|---|
| [`rolfwessels/upgrade-planner`](https://github.com/rolfwessels/upgrade-planner) (*Oxygen Not Included*) | **Engineering inspiration** | Unity (`netstandard2.1`) — native `KMod.UserMod2` | Linked-file NUnit tests without game DLLs, repo-local agent skill, HTML UI prototyping, explicit verification checklists, strict license hygiene. |
| [`kinggs/raft-qol`](https://github.com/kinggs/raft-qol) (`fix/mp-correctness`, fork of `red-socket/raft-qol`) | **Multiplayer learning ground** | Unity / Mono (`net472`, C# 7.3) — BepInEx 5 + RML | Upstream fork where we added opt-in PlayFab `ModNet`, split guest craft/deposit, optimistic build/refuel, vanilla echo-gated `HoldToFill`, and a 3s chest settle window. |
| [`kinggs/qol-craft-planet-crafter-try1-gemini`](https://github.com/kinggs/qol-craft-planet-crafter-try1-gemini) (*The Planet Crafter*) | **Stage 1 — Attempt #1 (experimental dry run)** | Unity 6 / Mono (`netstandard2.1`) — BepInEx 5 + Unity NGO | Solo-verified through `v2.206` (`32` pure-logic tests, `0.14–0.69 ms` warm, native Options tab, bidirectional restock, asymmetric producer pull, `Alt+Click` lock); live co-op pending. |
| [`try2-codex`](https://github.com/kinggs/qol-craft-planet-crafter-try2-codex), [`try2-gemini`](https://github.com/kinggs/qol-craft-planet-crafter-try2-gemini), [`try2-claude`](https://github.com/kinggs/qol-craft-planet-crafter-try2-claude) (*The Planet Crafter*) | **Stage 1 — Attempt #2 (3-agent parallel bake-off)** | Unity 6 / Mono (`netstandard2.1`) — BepInEx 5 + Unity NGO | All 3 avoided 5/5 Attempt #1 rework traps on commit #1 and passed solo Stages A–B on `v2.208` (`0.155–0.287 ms` warm median; `35–103` pure-logic tests); Stage C vanilla reload & Stage D live co-op pending. See [`field-notes/planet-crafter-try2.md`](field-notes/planet-crafter-try2.md). |
| ***The Planet Crafter*** (`qol-craft-planet-crafter`, *reserved*) | **Mod #1 (canonical release target)** | Unity 6 / Mono — BepInEx 5 (10-player co-op) | Reserved for graduation after Stage C vanilla reload and Stage D two-machine/three-player co-op verification complete (currently leaning `try2-claude` foundation + `try2-gemini` Options UI polish). |
| **Phase 2 Multi-Game Expansion** ([`ROADMAP.md`](ROADMAP.md)) | **Phase 2 — Beyond Storage & Multi-Engine** | MonoGame/SMAPI, Unity dual-loader, Unreal Engine 5 | Wave 1: *Stardew Valley*, *Raft*, *StarRupture*. Wave 2: *Graveyard Keeper 2*, *Romestead*, *Windrose*. Mandatory clean-room community-mod research gate before coding. |

---

## What This Is Not

- **Not a downloadable game mod or monorepo of binaries.** Each game's mod lives in its own repo under its own build chain and licence.
- **Not a template repository yet.** Template extraction waits for a second project to exercise the same setup.
- **Not a collection of game DLLs, decompiled source, or proprietary assets.** Nothing proprietary is checked in here.
- **Not a cheat/balance-overhaul guide.** Tier 1 QoL preserves vanilla game rules; anything that alters balance is explicitly walled off in Tier 2.

---

## Contributing

Contributions from people and coding agents are welcome under the same rules. Read [`CONTRIBUTING.md`](CONTRIBUTING.md) and [`AGENTS.md`](AGENTS.md) before starting.

---

## Licence & Credits

[MIT](LICENSE). Copyright (c) 2026 Kenny Inggs and the `qol-craft` contributors. Third-party credits, influences, and licence boundaries are listed in [`CREDITS.md`](CREDITS.md).

**Why MIT:** Anyone — mod authors, players, or coding agents working on any game — should be able to reuse these specs, checklists, and skills with zero licensing friction. No GPL or proprietary mod code is copied into this repository.
