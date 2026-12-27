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
| **The Planet Crafter Mods** (*The Planet Crafter*) | [`akarnokd/ThePlanetCrafterMods`](https://github.com/akarnokd/ThePlanetCrafterMods) | **Apache-2.0** | Clean-room study of Unity 6 / BepInEx 5 patterns (`HideManagerGameObject = true`, startup `HarmonyIntegrityCheck`, `StoreByDemand` drone-logistics fallback, `GeneticsGrouping` metadata sub-keying, `suppressSanitizeAndUiUpdates` batch select, client-only HUD/anti-accident/wayfinder ergonomics). Also documented anti-patterns to avoid: hidden `Container2` `WorldObject` save storage, post-placement build payment, per-frame HUD `Dictionary` scans, and All-or-None multiplayer. |
| **PlanetCrafterMods** (*The Planet Crafter*) | [`mcnicki2002/PlanetCrafterMods`](https://github.com/mcnicki2002/PlanetCrafterMods) | **Apache-2.0** | Clean-room behavioral inspiration for `QoLMoveContainers` (ghost relocation of full containers — singleplayer-only there, inspiring co-op-safe `BLD-4`), `QoLAutoLogistics` (copy/paste drone logistics & anti-shredder-loop guards), `UiConfineMouse` (multi-monitor/Proton cursor confinement), and `ToolInfoExtractor` (`LoadStaticData` dump complement). Anti-pattern avoided: `Nicki0Lib.SaveState` synthetic `Container2` save hijacking. |
| **PlanetCrafterMods** (*The Planet Crafter*) | [`John-K/PlanetCrafterMods`](https://github.com/John-K/PlanetCrafterMods) | **MIT** | Clean-room engineering micro-pattern: debounced `Config.SettingChanged` (~`0.25s` coroutine) with clean `DefaultValue` revert on disable (`MachineOptimizerTweak`). Gameplay tweaks (`CraftingEnabler`, `CheatDroneSpeed`) classified as Tier 2 / out of scope. |
| **Smart Deposit** *(Naagara)*, **Container Auto Deposit** *(jamarir)*, **StorageCapacityDisplay** & **PlayerInventoryStacks** *(NoXie)* (*The Planet Crafter*) | *Nexus Mods / Thunderstore* | **Unverified** *(behavioral UX benchmark only — zero binaries downloaded, decompiled, or copied)* | Public UX benchmarks for container-UI filter/keep affordances (`Smart Deposit`, note: requires peer version parity), zero-new-hotkey `LCtrl + MoveAll` single-chest deposit (`Container Auto Deposit`), distance-culled `{used}/{total}` container nameplate telemetry (`StorageCapacityDisplay`), and backpack-only stacking as a textbook Tier 2 boundary case (`PlayerInventoryStacks`). |
| **raft-qol** (*Raft*) | [`red-socket/raft-qol`](https://github.com/red-socket/raft-qol) / [`kinggs/raft-qol`](https://github.com/kinggs/raft-qol) | **GPL-3.0** *(copyleft — **no code copied into MIT repos**)* | Opt-in PlayFab `ModNet` (`Hello`/`HelloAck`), 3-second remote-close settle window, echo-gated `HoldToFill`, auto-stamped `DisplayVersion`, and live Options `STATUS` header. |
| **Snap to Grid**, **Recursive Placement**, **Building Utilities** (*Raft*); **ChestGrid**, **ChestSnap**, **ChestSnapping** (*Valheim*); **SnapBuilder** (*Subnautica*); **Grid Snap**, **ARCHITECT**, **Build Align** (*The Planet Crafter*); **FurnitureGrid** (*Lethal Company*) | *RaftModding / Thunderstore / Nexus Mods* | **Unverified** *(behavioral UX benchmark only — researched from public listing summaries and comments; zero source read, zero binaries downloaded, decompiled, or copied)* | Inspiration for `BLD-6`. Worth copying: snapping beside or on top of placed items using real item sizes (SnapBuilder, ChestGrid), flush-to-wall alignment (SnapBuilder), a magnet radius with hold-to-bypass and never moving existing objects (ChestGrid), rotation snapping (FurnitureGrid, Build Align), leaving natively snapped items to the game (Build Align), and rule-plus-exclusions over a hand-kept list (ARCHITECT). Anti-patterns avoided: a uniform world grid that stops some items placing and needs an ignore key (Snap to Grid), injecting snap points into shared prefabs (ChestSnap), and batch line or rectangle placement that cannot guarantee per-block payment (Building Utilities). |

---

## 3. Using This Catalog in a `qol-craft-<game>` Repo

1. During onboarding (Step 1.2 of [game-onboarding.md](../.agents/skills/qol-mod-engineering/references/game-onboarding.md)), survey both the target game's vanilla QoL and its existing community mods, then record the relevant entries and verified licenses in the game repo's `docs/Research.md`.
2. Reuse **UX invariants and architecture patterns** from this catalog while writing mod implementations clean-room from direct inspection of the target game's installed assemblies.
3. Whenever a new game mod surfaces a standout vanilla benchmark or community reference, propose adding it here alongside an attribution entry in [`CREDITS.md`](../CREDITS.md).
