# qol-craft

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

> A game-agnostic knowledge base, curated Vanilla+ QoL catalog, multiplayer architecture guide, and reusable AI agent skill for building clean, well-tested, co-op-first game mods.

Rather than maintaining a monolithic multi-game repo or starter boilerplate that rots out of sync with real builds, **each game's mod lives in its own dedicated repository** and acts as a living reference implementation. `qol-craft` holds the durable cross-game thinking: what great QoL feels like, how to keep multiplayer rock-solid, and how to engineer mods with real tests and honest verification.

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
Heavily inspired by Rolf Wessels' [`upgrade-planner`](https://github.com/rolfwessels/upgrade-planner) (*Oxygen Not Included*):
- **Pure logic separated from engine hooks** and tested via fast unit tests without launching the game or shipping game DLLs.
- **Explicit evidence limits:** compiling and passing unit tests proves logic, not UI layout, input focus, save/reload, or live co-op latency.
- **Inspect real assemblies before patching** — never guess signatures, and keep decompiled artifacts out of repos and packages.
- **Upstream PR hygiene:** when contributing to someone else's mod, keep PRs idiomatic and tightly scoped; bank the broader cross-game specs, multiplayer patterns, and agent skills here.

---

## Repository Map

| Path | Purpose |
|---|---|
| [`catalog/qol-catalog.md`](catalog/qol-catalog.md) | Curated cross-game Vanilla+ QoL catalog (`Storage`, `Inventory`, `Input`, `HUD`, `Navigation`), UX benchmarks (*Grounded*, *Terraria*, *Core Keeper*, *Factorio*, *Valheim*, *Minecraft*), and the Tier 1 vs. Tier 2 boundary. |
| [`architecture/multiplayer-patterns.md`](architecture/multiplayer-patterns.md) | Comparative study of multiplayer-first modding architectures across 7 game ecosystems, messaging tradeoffs, transaction models, container locking/settle windows, vanilla-peer coexistence, and multiplayer testing. |
| [`playbook/engineering-playbook.md`](playbook/engineering-playbook.md) | Cross-game mod engineering playbook combining `upgrade-planner` practices with our live Windows ↔ Linux/Proton co-op dev loop. |
| [`field-notes/raft-qol.md`](field-notes/raft-qol.md) | Concrete lessons, commits, and architecture pointers harvested from live co-op work on `kinggs/raft-qol` (`fix/mp-correctness`). |
| [`.agents/skills/qol-mod-engineering/`](.agents/skills/qol-mod-engineering/SKILL.md) | Reusable agent skill + focused reference checklists for auditing, designing, or bootstrapping a QoL mod in any game. |
| [`scripts/publish-raft-qol-dev.ps1`](scripts/publish-raft-qol-dev.ps1) | Reference PowerShell helper for publishing rolling co-op dev builds to a GitHub prerelease. |

---

## Living Reference Mods

| Game | Repository / Branch | Engine & Loader | Status | Highlights |
|---|---|---|---|---|
| **Raft** | [`kinggs/raft-qol`](https://github.com/kinggs/raft-qol) (`fix/mp-correctness`, fork of `red-socket/raft-qol`) | Unity / Mono (`net472`, C# 7.3) — BepInEx 5 + RML | Active co-op testbed (Windows host ↔ Arch Linux/Proton guest) | Opt-in PlayFab `ModNet`, two-phase guest craft/deposit, optimistic build/refuel, vanilla echo-gated `HoldToFill`, 3s chest settle window. |
| **Oxygen Not Included** *(Engineering Reference)* | [`rolfwessels/upgrade-planner`](https://github.com/rolfwessels/upgrade-planner) | Unity (`netstandard2.1`) — native `KMod.UserMod2` | Inspiration / engineering benchmark | Linked-file NUnit tests without game DLLs, repo-local agent skill, HTML UI prototyping, explicit verification checklists, strict license hygiene. |

*Next greenfield target:* TBD from our co-op backlog (leading candidates: *Dinkum*, *The Planet Crafter*, *Valheim*, or *Minecraft Fabric* as a cross-engine proof).

---

## What This Is Not

- **Not a downloadable game mod or monorepo of binaries.** Each game's mod lives in its own repo under its own build chain and licence.
- **Not a collection of game DLLs, decompiled source, or proprietary assets.** Nothing proprietary is checked in here.
- **Not a cheat/balance-overhaul guide.** Tier 1 QoL preserves vanilla game rules; anything that alters balance is explicitly walled off in Tier 2.

---

## Contributing

Contributions from people and coding agents are welcome under the same rules. Read [`CONTRIBUTING.md`](CONTRIBUTING.md) and [`AGENTS.md`](AGENTS.md) before starting.

---

## Licence & Credits

[MIT](LICENSE). Copyright (c) 2026 Kenny Inggs and the `qol-craft` contributors. Third-party credits, influences, and licence boundaries are listed in [`CREDITS.md`](CREDITS.md).

**Why MIT:** Anyone — mod authors, players, or coding agents working on any game — should be able to reuse these specs, checklists, skills, and helper scripts with zero licensing friction. No GPL or proprietary mod code is copied into this repository.
