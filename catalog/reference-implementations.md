# Curated Reference Implementations

A cross-game index of vanilla UX benchmarks and notable community mods studied by `qol-craft` when designing Vanilla+ QoL primitives.

> **Clean-room & license boundary (mandatory):**
> This catalog is for **behavioral and architectural inspiration only**. Never copy source code, shaders, or assets from GPL, AGPL, source-available, or unverified-license repositories into MIT-licensed `qol-craft` repos. Always inspect the exact repository and per-file license notices before touching any external code.

---

## 1. Vanilla UX Benchmarks

Games whose base-game ergonomics set the bar for Tier 1 (Vanilla+) feel:

| Game | Standout Mechanics | Core UX Lessons for `qol-craft` |
|---|---|---|
| **Factorio** | Personal Logistics `(min, max)` request bands, auto-trash above `max`, pull below `min`, logistics groups, Upgrade Planner | Returning to base should be bidirectional: push surplus out and top off shortfalls in one coherent mental model, with dead-band ranges so push and pull never fight. Area upgrades queue normal materials and labor without breaking connectivity. |
| **Terraria** | `Alt+Click` item favoriting, Quick Stack to Nearby Chests, flying-item deposit trails, Restock button | Favorited items stay usable and full-brightness while remaining immune to quick-stack, sort, and trash. Spatial/visual confirmation beats silent disappearance. |
| **Grounded** | Hot Deposit (`N`), per-chest exclusion toggle, per-item un-depositable toggle, blueprint/bench radius pull | One key in your storage hub handles the whole deposit pass; per-chest and per-item opt-outs live directly in the inventory/container UI without config-file editing. |
| **Core Keeper** | Strict-match quick stack (`Q`), fast deterministic grid sort (`R`) | Strict matching protects player-curated chest organization and never pollutes empty chests by default. |
| **Satisfactory** | Zoop (line drag-build) & Blueprint Designer | Turning 20 identical placement clicks into a single drag (spending exact vanilla materials) removes tedium while leaving balance untouched. |

---

## 2. Community Mod References (With Explicit License Boundaries)

| Mod & Game | Repository | Licence | Clean-Room Boundary & Patterns Worth Studying |
|---|---|---|---|
| **QuickStackStore** (*Valheim*) | [`Goldenrevolver/QuickStackStore`](https://github.com/Goldenrevolver/QuickStackStore) | **MIT** | Unified Quick Stack + Restock + `Alt+Click` favoriting/slot locking; crisp separation between deposit and restock flows. |
| **AzuCraftyBoxes** (*Valheim*) | *Thunderstore release* | **Unverified** *(design benchmark only — verify exact repo/file license before inspecting or reusing code)* | Combined `Inventory + Nearby Chests` recipe totals and per-container exclusion hygiene in co-op. |
| **upgrade-planner** (*Oxygen Not Included*) | [`rolfwessels/upgrade-planner`](https://github.com/rolfwessels/upgrade-planner) | **MIT** | Linked-file pure-logic NUnit tests with zero game DLLs, evidence-to-claim verification discipline, HTML UI prototyping, strict license hygiene, and modular repo-local agent skills. |
| **Inventory Profiles Next** (*Minecraft*) | [`blackd/Inventory-Profiles`](https://github.com/blackd/Inventory-Profiles) | **AGPL-3.0** *(copyleft — **design study only; never copy code into MIT repos**)* | `Alt+Click` / `K` locked slots, per-slot auto-refill toggles (classified as Tier 2 in `qol-craft` when mid-action), and temporary bypass modifiers. |
| **The Planet Crafter Mods** (*The Planet Crafter*) | [`akarnokd/ThePlanetCrafterMods`](https://github.com/akarnokd/ThePlanetCrafterMods) | **Apache-2.0** | Ecosystem reference for *The Planet Crafter* on BepInEx 5 / Unity 6 (`HideManagerGameObject = true`, storage and crafting ergonomics). |
| **raft-qol** (*Raft*) | [`red-socket/raft-qol`](https://github.com/red-socket/raft-qol) / [`kinggs/raft-qol`](https://github.com/kinggs/raft-qol) | **GPL-3.0** *(copyleft — **no code copied into MIT repos**)* | Opt-in PlayFab `ModNet` (`Hello`/`HelloAck`), 3-second remote-close settle window, echo-gated `HoldToFill`, auto-stamped `DisplayVersion`, and live Options `STATUS` header. |

---

## 3. Using This Catalog in a `qol-craft-<game>` Repo

1. During onboarding (Step 1.2 of [game-onboarding.md](../.agents/skills/qol-mod-engineering/references/game-onboarding.md)), survey both the target game's vanilla QoL and its existing community mods, then record the relevant entries and verified licenses in the game repo's `docs/Research.md`.
2. Reuse **UX invariants and architecture patterns** from this catalog while writing mod implementations clean-room from direct inspection of the target game's installed assemblies.
3. Whenever a new game mod surfaces a standout vanilla benchmark or community reference, propose adding it here alongside an attribution entry in [`CREDITS.md`](../CREDITS.md).
