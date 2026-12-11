# Curated Cross-Game QoL Catalog

A game-agnostic catalog of high-value, rule-preserving QoL primitives to evaluate whenever entering a new survival, crafting, factory-building, or automation game. Inspired by the cleanest vanilla implementations (*Grounded*, *Terraria*, *Core Keeper*, *Factorio*, *Satisfactory*, *Abiotic Factor*, *Stardew Valley*) and iconic community mods (*Oxygen Not Included*'s `upgrade-planner`, *Valheim*'s *AzuCraftyBoxes* / *QuickStackStore*, *Minecraft*'s *QuickStack & Craft* / *Quark* / *Inventory Profiles Next*, and *Raft*'s *raft-qol*). See [`catalog/reference-implementations.md`](reference-implementations.md) for the full clean-room reference index and license boundaries.

> **Phase 2 expansion ahead:** Stage 1 battle-tested the Storage & Inventory slice (`STO-4`–`STO-6`, `INV-2`, `INP-3`) across *The Planet Crafter*. See [`ROADMAP.md`](../ROADMAP.md) for the Phase 2 expansion beyond storage — adding richer HUD telemetry (`HUD-*`), recipe/world lookup (`UI-*`), building/upgrading ergonomics (`BLD-*`), and field-chore helpers (`AUT-*`) across *Stardew Valley*, *Raft*, *StarRupture*, and Wave 2 games.

---

## 1. The Two-Tier Rule Boundary

Before adding any feature to a game mod, classify it honestly:

| Tier | Rule | Default | Examples |
|---|---|---|---|
| **Tier 1 — Vanilla+ Core** | **Zero game-rule changes.** Same recipes, costs, timers, yields, damage, drop rates, progression gates, and save compatibility. Only removes repetitive UI/inventory/building/input/telemetry friction. | **ON** (modular per-feature toggles) | Craft/build/refuel from nearby chests, quick deposit, restock, inventory sort, area upgrade planners (using normal materials & labor), drag/line build, blueprint UX polish, hold-to-repeat interact, look-at telemetry, compass/markers, steering recenter, sub-ingredient quick craft. |
| **Tier 2 — Comfort / Relaxed** | **Alters convenience/rules** (balance, progression, or inventory automation beyond pure UI friction). Must be clearly walled off in settings/presets and never bundled into Vanilla+. | **OFF** | Keep inventory on death, 100% build refund, faster gathering tools, boosted engines/sails, auto-refill hand from chests, cross-map "magic" storage. |

**Save-Safety Invariant (Both Tiers):** Prefer **zero custom serialized data** in world saves. Uninstalling the mod must leave existing worlds cleanly loadable in vanilla.

---

## 2. UX Benchmarks: What Makes the Best Implementations Feel Effortless

| Game / Mod | Standout Mechanic | Core UX Lesson to Steal |
|---|---|---|
| **Grounded** | Hot Deposit (`N`), radius pull for blueprints & benches, per-item un-depositable toggle | Stand in your storage hub, press one key, and move on. Blueprints pull from chests/pallets just like crafting benches. |
| **Terraria** | Flying-item deposit trails, `Alt+Click` slot favoriting, Restock button | **Spatial confirmation** beats silent disappearance. Seeing where items flew + locking tools eliminates inventory anxiety. |
| **Core Keeper** | Strict-match quick stack (`Q`), crisp grid & fast sort (`R`) | Never pollute empty chests by default; honor player-curated storage organization. |
| **Factorio / ONI (`upgrade-planner`)** | Personal logistics thresholds, area Upgrade Planner, blueprint ghost workflows | Returning to base should both **push loot out** and **top off essentials**; upgrading/rebuilding should drag over an area and queue **normal materials and labor** (never free/instant swaps) while preserving existing connections and orientation. |
| **Satisfactory** | Zoop (line drag-build) & Blueprint Designer | Turning 20 identical clicks into one drag (still spending exact vanilla materials) eliminates carpal tunnel without changing balance. |
| **Valheim Mods** (*AzuCraftyBoxes*, *QuickStackStore*) | Combined `Inventory + Chests` recipe counts, container exclusion/reservation | Crafting UI must show honest combined totals, and players need a way to exclude personal/trophy chests in co-op. |
| **Minecraft Mods** (*QuickStack & Craft*, *Quark*) | Quick Stack + Restock pair, hotbar immunity, locked slots | Minimal keybinds (1–2 keys total) cover 90% of base chores without cluttering the HUD. |

---

## 3. Tier 1 — Vanilla+ Core Catalog

### A. Storage & Crafting Flow
| ID | Primitive | Player Problem Solved | UX & Edge-Case Invariants |
|---|---|---|---|
| `STO-1` | **Craft from Nearby Chests** | Digging through 10 chests before crafting a recipe (and sub-ingredients). | Show combined `inventory + nearby chests` counts in recipe UI. Consume player inventory first (partial stacks before full), then open chest, then nearby closed chests nearest-first. Respect range radius. |
| `STO-2` | **Build / Repair / Upgrade from Chests** | Hauling wood/nails/stone back and forth while building or repairing a base. | Ghost/preview affordability matches actual pullable pool. Handle partial refunds safely. Skip chests currently open by another player. |
| `STO-3` | **Refuel / Load Stations from Chests** | Carrying fuel/raw ore/planks to grills, smelters, engines, purifiers, or furnaces. | Prompt availability check and actual consumption must agree. Never consume durable tools/containers unintentionally. |
| `STO-4` | **Quick Deposit (Stack to Nearby)** | Manually opening every chest to dump matching loot after an expedition — and spotting full storage before it silently clogs your backpack. | Use accessible `CommunalStorage` already holding the item. In stacking games, fill partial stacks first, then empty slots in matching containers; in non-stacking games, move whole items directly. Protect hotbar, equipped gear, tools, locked items, and configured target-stock reserves (in hotbar-less games, consumable target stocks + vanilla-locked/quest items replace hotbar immunity). Allow triggering from normal gameplay, Inventory, and Container screens while blocking text inputs, Chat, Pause, and Options (`INP-3`). See the acceptance checks below. |
| `STO-5` | **Bidirectional Target-Stock Restock** | Forgetting to refill water, oxygen, food, arrows, torches, or building staples before leaving base — including in non-stacking games or after running down to `0`. | Supports both partial-stack top-off and empty-slot pulls up to explicit per-item or per-category targets (toggleable via `RestockEnabled`). May share one hotkey with `STO-4` (**Phase 1 Deposit extras** frees backpack slots → **Phase 2 Restock shortfalls**) or use a sibling key/modifier. Rank candidates by a data-driven quality/tier hierarchy (highest quality first; e.g., numeric restore value or ordered tier list) and default progression-optional categories to `0` so players aren't spammed with `low stock` alerts. Report unmet shortfalls cleanly (`low stock: Water x1` or `backpack full for restock`). *(Mid-action auto-refill hand while fighting/building stays in Tier 2.)* |
| `STO-6` | **Per-Chest Exclusion (Co-op Hygiene)** | Teammate's crafting or deposits touching your personal gear or trophy chest. | Lightweight opt-out (e.g., chest label tag or toggle) that excludes a container from communal `STO-1`–`STO-5` without custom save formats. When using the default `[private]` tag, match both `[private]` and bare whole-word `private` (case-insensitive, word-bounded so `Private`, `Iron (private)`, and `[private]` match while substrings like `Deprived` do not). |

**Asymmetric Container Roles (`STO-1`–`STO-5`)**

Do not treat every container-like object as uniform storage. Classify prefabs explicitly from assembly inspection into three roles:
- **`Excluded`** (never push, never pull): private/locked storage, shredders/destructors, seed/grower input slots, active recipe-conversion inputs, death crates, and world loot chests.
- **`CommunalStorage`** (Push + Pull): player-built lockers, chests, and storage crates eligible for both deposit (`STO-4`) and restock/crafting pulls.
- **`ProducerOutput`** (Pull-Only): verified output-only producer machines (e.g., water collectors, auto-crafters, water purifiers) that hold finished outputs with zero seeds or recipe inputs. `PullFromProducers` is **ON by default in Tier 1** (toggleable by host and player). Within the same quality tier, drain `ProducerOutput` before `CommunalStorage` lockers so producers stay unblocked and keep running.

**Quick Deposit & Restock acceptance checks**

- **Reach, LOS & progression rules:** From the player's host-known position (and active planet/dimension), match default reach and line-of-sight (LOS) to the game's vanilla base-automation scale (for example, a `20m` sphere with `RequireLineOfSight = false` by default where vanilla automation ignores walls, keeping strict `RequireLineOfSight = true` opt-in for strict hosts). Respect vanilla progression gates (locked doors, vaults, zones) and skip private, busy, and excluded containers. Finite, host-capped base-scale radius (e.g., `1–100m`) belongs in Tier 1; unlimited, cross-map, or cross-planet pulls belong in Tier 2. A matching communal locker needs no destination marker.
- **UI allowlist:** Work smoothly during normal world gameplay and while Inventory or Container screens are open (refreshing open grids live), while staying blocked whenever a text input (`TMP_InputField` / `InputField`), Chat, Rename, Pause, Options, or modal dialog is active.
- **Conservation & feedback:** Account for each eligible unit once across deposit and restock phases. Report deposited units, restocked items, and destinations. For leftovers or shortfalls, distinguish matching storage temporarily busy, matching storage full, low stock in reach, backpack full for restock, and no eligible match. If 7 of 10 iron fit and all remaining matching lockers are full, report 7 deposited and 3 blocked by full storage. Protected and locked items stay untouched.
- **Host policy:** Apply the host's enabled features (`RestockEnabled`, `PullFromProducers`, `RequireLineOfSight`), eligible containers, transfer limits, and maximum reach. A guest may shorten reach, set personal targets/locks, and choose controls and feedback.

**Chest-funded actions in Tier 1.** Require full vanilla payment before building or adding fuel. A hook that places the block first and drains whatever stock remains later cannot qualify.

### B. Inventory & Item Ergonomics
| ID | Primitive | Player Problem Solved | UX & Edge-Case Invariants |
|---|---|---|---|
| `INV-1` | **Smart Inventory & Chest Sort** | Messy grids with split partial stacks. | Merge partial stacks first, then sort deterministically (category → name → durability/stack size). **Never touch the hotbar or locked slots.** Native-styled button inside existing inventory/chest UI. |
| `INV-2` | **Slot Locking / Favoriting** | Accidentally dumping, sorting, or crafting away weapons, tools, or emergency food. | Simple toggle (`Alt+Click` or similar where UI permits) with a clear visual badge/border keeping item icons full brightness and usable (distinct from vanilla dimmed machine locks). Respected by Quick Deposit, Sort, and Craft-from-Inventory. In dynamic list inventories without fixed slot indices, lock by persistent object ID in a **per-save** local mod sidecar outside game saves (zero save edits) and **flush dirty sidecar state inside the game's primary Save hook** (ignoring hidden backup-autosave filenames, staging changes in memory until save so quitting without saving rolls back locks in sync with the save). In co-op, transmit locked IDs in host-bound RPCs and have the host broadcast a `SaveNotice` to acknowledged modded guests so guest sidecars flush in step with host saves. Count locked consumables toward stock targets (so locking water never pulls an extra bottle). Keep the boundary crisp: **`INV-2` instance locks** protect a specific carried item (naturally ending when consumed or moved into a chest, optionally guarding accidental click-transfers), while rules that must survive consumption or storage belong in **`STO-5` target-stock rules**. |
| `INV-3` | **Return Empty Containers** | Crafting/cooking with bottles, buckets, or bowls deletes or misplaces the container when inventory is tight. | Route returned containers back cleanly without overwriting slots or breaking vanilla recipes. |
| `INV-4` | **Loot Routing (Backpack-First)** | Picked-up raw materials cluttering empty hotbar slots during exploration. | Route plain stackable raw materials into backpack first; keep tools, weapons, consumables, and placeables eligible for hotbar. *(Evaluate per game whether Tier 1 or Tier 2.)* |

### C. Building, Upgrading & Blueprinting Ergonomics
| ID | Primitive | Player Problem Solved | UX & Edge-Case Invariants |
|---|---|---|---|
| `BLD-1` | **Area / Batch Upgrade Planner** | Tediously tearing down and replacing wires, belts, pipes, walls, or foundations one tile at a time when unlocking a higher tier. | Directly inspired by Factorio's Upgrade Planner and Rolf's ONI `upgrade-planner`. Choose "replace X with Y" (+ target material), select an area, and **queue normal in-game replacement/construction** respecting full material costs, labor, research/unlocks, priority, and cancellation. Preserve original geometry, orientation, and network connectivity (never accidentally bridge intentionally separate circuits). Deduplicate multi-tile structures (bridges/machines). |
| `BLD-2` | **Line / Grid Drag-Build ("Zoop")** | Clicking 30 times to place a straight row of foundations, walls, fences, nets, pipes, or crop plots. | Preview exact ghost count and combined cost (`inventory + nearby chests`); place via the game's normal placement & validation path; stop cleanly on blocked tiles or depleted stock. Zero custom save state. |
| `BLD-3` | **Blueprint & Copy-Paste Ergonomics** | Rebuilding repeated factory modules, storage walls, or base layouts by hand — or wrestling with clunky native blueprint tools. | **Prefer enhancing native ghost/blueprint systems first** (material swap inside blueprints, missing-ingredient shopping list, pull-from-nearby-chests for ghost fulfillment, cleaner rotate/mirror/snap). **Greenfield caution:** building a full blueprint system from scratch in a game *without* native ghosts (e.g., *Raft*, *Valheim*) is high-complexity — it introduces custom ghost rendering, structural-support validation, multiplayer ghost sync, undo/cancel state, and often breaks the **zero custom save data** invariant. Prefer `BLD-1` / `BLD-2` first unless the base game already supports ghost construction orders. |

### D. Input & Interaction Ergonomics
| ID | Primitive | Player Problem Solved | UX & Edge-Case Invariants |
|---|---|---|---|
| `INP-1` | **Hold-to-Repeat Interact** | Spamming `E` 40 times to fill tanks, load smelters, harvest plots, or collect cooked stacks. | Configurable hold delay + repeat interval; stops immediately on release or look-away. **In multiplayer:** verify that the vanilla echo confirms the pending interaction, including after a target switch or re-press. |
| `INP-2` | **Bulk Craft Modifiers** | Clicking "Craft" 20 times for ropes, planks, or ingots. | Standard `Shift` (+5) / `Ctrl` (+10 or max) modifiers; batch chest sync snapshots into one push per touched chest rather than N snapshots. |
| `INP-3` | **Input Focus & Shortcut Hygiene** | Mod UI stealing movement keys, leaking typed letters into game hotkeys, or firing world drags through UI panels. | Separate UI pointer capture from world input; avoid text-search fields unless game shortcut suppression is verified in-game; `Esc` / right-click closes nested pickers before exiting the screen. |

### E. HUD & World Telemetry
| ID | Primitive | Player Problem Solved | UX & Edge-Case Invariants |
|---|---|---|---|
| `HUD-1` | **Look-At Container & Machine Telemetry** | Opening chests/smelters/crops just to check fill level, cook timer, fuel remaining, or growth %. | Minimal, native-styled hover readout. Scales cleanly with UI scale/resolution and non-ASCII/localized item names. |
| `HUD-2` | **Rich Item Tooltips** | Guessing stack size, durability, fuel value, hunger/thirst yield, or chest stock. | Append concise facts to existing tooltips; never bloat or cover the item grid. |
| `HUD-3` | **Lightweight Orientation / Compass** | Getting disoriented without opening a map or spamming waypoints. | Native-feeling compass strip or subtle directional markers when a game's vanilla navigation is unnecessarily opaque. |

### F. Vehicle, Base & Navigation Controls
| ID | Primitive | Player Problem Solved | UX & Edge-Case Invariants |
|---|---|---|---|
| `NAV-1` | **Steering / Control Ergonomics** | Fighting awkward steering wheels, anchors, or multi-switch base systems (e.g., Raft's wheel recenter + lock key, toggle all engines/sails). | Keep control state host-authoritative via native messages; let guests toggle locks or switches safely when host supports it. |

---

## 4. Tier 2 — Comfort / Relaxed Boundary (Opt-In Only)

Examples that **change game rules or progression** and must live behind an explicit opt-in tier (off by default, clearly labeled):
- **Auto-Refill Hand from Chests (Mid-Action)** (automatically pulling fresh tools/stacks into your active hand mid-combat or mid-building — alters active pacing; distinct from explicit base-side `STO-5` target-stock restock).
- **Keep Inventory on Death / Full Dismantle Refund** (changes survival risk/economy).
- **Gathering Speed / Stack Size / Engine Power Multipliers** (changes game balance).
- **Unlimited / Cross-Map / Cross-Planet Storage Pulls** (removes spatial base-layout meaning; finite host-capped base-scale radius stays in Tier 1).

---

## 5. Cross-Cutting UX Invariants (Check Before Shipping Any Feature)

1. **Minimal Keybinds:** Aim for ≤ 2 new hotkeys across an entire QoL mod; prefer native UI buttons and automatic context hooks.
2. **Native Look & Feel (`QoL-Craft` Branding):** Reuse the game's existing fonts, sprites, sound cues, and Settings/Options screen rather than bolting on foreign IMGUI overlays. Standardize user-facing tab names, headers, and toasts on `QoL-Craft` (repository slugs stay `qol-craft` / `qol-craft-<game>`).
3. **Actionable Storage-Saturation Feedback:** Never stay silent when matching storage is full. Quick Deposit and automated routing must distinguish *deposited cleanly* from *blocked because matching chests are full* (naming the overflowing items/counts so it acts as a prompt to expand storage or process materials) from *temporarily busy* and *no accessible matching chest*.
4. **Zero Silent Failures in Co-op:** If a guest tries a host-authoritative feature on a vanilla host, fail gracefully with a single clear toast (`"Quick deposit requires the host to have <Mod>"`) — never silently corrupt local state.
5. **Honest Defaults:** Safe defaults out of the box (hotbar protected, strict chest matching, Tier 2 off).
