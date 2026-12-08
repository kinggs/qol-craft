# qol-craft

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

> A game-agnostic knowledge base, curated Vanilla+ QoL catalog, multiplayer architecture guide, and reusable AI agent skill for building clean, well-tested, co-op-first game mods across survival, crafting, factory-building, and automation games.

Almost every survival, crafting, or factory game eventually hits the same wall: chests, inventories, and repetitive base-building chores that get in the way of actually playing. After years of talking about it, building more Minecraft redstone sorting machines than anyone should admit, and almost starting our own QoL mods a dozen times, coding agents finally dropped the activation energy far enough to do it properly — not as throwaway hacks, but as clean, well-tested, co-op-first mods that respect the game's vanilla rules.

What started with chests and storage widened into a curated Vanilla+ QoL catalog (storage, inventory flow, building/upgrading/blueprinting ergonomics, input, HUD telemetry, and navigation), a multiplayer architecture guide forged in live co-op, and a reusable agent skill.

---

## Current Status: Stage 0 (Pre-Mod #1)

**No greenfield mod has been built from `qol-craft` yet.** Everything here is distilled from two real pre-Stage-1 inputs:

1. **Mod-engineering inspiration:** Rolf Wessels' [`upgrade-planner`](https://github.com/rolfwessels/upgrade-planner) (*Oxygen Not Included*) — pure-logic linked tests without game DLLs, verification-to-claim honesty, HTML UI prototyping, license hygiene, and modular repo-local agent skills.
2. **Live multiplayer learnings:** Our fork of [`red-socket/raft-qol`](https://github.com/red-socket/raft-qol) ([`kinggs/raft-qol`](https://github.com/kinggs/raft-qol), branch `fix/mp-correctness`), where we added co-op multiplayer support and fixed edge-case bugs while playtesting live between a Windows host and an Arch Linux/Proton guest.

**First Planet Crafter milestone — Quick Deposit.** Return from a loot run and press one key to move unprotected items into accessible communal lockers already holding the same item. The first investigation in the game repo is whether the installed build can debit the backpack and credit the locker in one native authoritative transfer. If the game splits ownership, keep guest deposits disabled until reservations, retry and reconnect recovery are demonstrated. Quick Deposit remains the first feature. See the [storage acceptance criteria](catalog/qol-catalog.md) and [multiplayer verification matrix](architecture/multiplayer-patterns.md).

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

Greenfield mods use the `qol-craft-<game>` naming convention (for example, `qol-craft-planet-crafter`) to avoid colliding with existing `<game>-qol` community mods. Upstream forks keep their upstream name.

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
| [`catalog/qol-catalog.md`](catalog/qol-catalog.md) | Curated cross-game Vanilla+ QoL catalog (`Storage`, `Inventory`, `Building & Upgrading`, `Input`, `HUD`, `Navigation`), UX benchmarks (*Grounded*, *Terraria*, *Core Keeper*, *Factorio*, *ONI*, *Valheim*, *Minecraft*), storage-saturation feedback, and the Tier 1 vs. Tier 2 boundary. |
| [`architecture/multiplayer-patterns.md`](architecture/multiplayer-patterns.md) | Comparative study of multiplayer-first modding architectures across 7 game ecosystems, messaging tradeoffs, transaction models, container locking/settle windows, vanilla-peer coexistence, and multiplayer testing. |
| [`playbook/engineering-playbook.md`](playbook/engineering-playbook.md) | Cross-game mod engineering playbook combining `upgrade-planner` practices with our live Windows ↔ Linux/Proton co-op dev loop. |
| [`field-notes/raft-qol.md`](field-notes/raft-qol.md) | Concrete multiplayer lessons, commits, and pitfalls harvested from our co-op fork of `raft-qol`. |
| [`.agents/skills/qol-mod-engineering/`](.agents/skills/qol-mod-engineering/SKILL.md) | Reusable agent skill + focused reference checklists for auditing, designing, or onboarding a QoL mod in any game. |

---

## Influences & Target Roadmap

| Project | Role | Engine & Loader | Notes |
|---|---|---|---|
| [`rolfwessels/upgrade-planner`](https://github.com/rolfwessels/upgrade-planner) (*Oxygen Not Included*) | **Engineering inspiration** | Unity (`netstandard2.1`) — native `KMod.UserMod2` | Linked-file NUnit tests without game DLLs, repo-local agent skill, HTML UI prototyping, explicit verification checklists, strict license hygiene. |
| [`kinggs/raft-qol`](https://github.com/kinggs/raft-qol) (`fix/mp-correctness`, fork of `red-socket/raft-qol`) | **Multiplayer learning ground** | Unity / Mono (`net472`, C# 7.3) — BepInEx 5 + RML | Upstream fork where we added opt-in PlayFab `ModNet`, split guest craft/deposit, optimistic build/refuel, vanilla echo-gated `HoldToFill`, and a 3s chest settle window. |
| ***The Planet Crafter*** *(planned)* | **Mod #1 (first greenfield build)** | Unity / Mono — BepInEx 5 (10-player co-op) | First mod built from scratch using `qol-craft` to validate the catalog, pure-logic test split, and co-op patterns end-to-end. |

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
