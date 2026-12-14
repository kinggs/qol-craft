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
| `STO-4` | **Quick Deposit (Stack to Nearby)** | Manually opening every chest to dump matching loot after an expedition — and spotting full storage before it silently clogs your backpack. | Use accessible `CommunalStorage` already holding the item. In stacking games, fill partial stacks first, then empty slots in matching containers; in non-stacking games, move whole items directly. **Native logistics tag fallback:** where vanilla already has container demand/filter metadata (e.g., drone logistics `Demand` groups), fall back to demand-tagged communal storage after strict same-item matching so emptied curated lockers remain usable with zero custom save data. **Metadata-aware sub-keying:** never match/group solely on bare `GroupId` when items carry traits, genetics, blueprints, or nested payloads. Protect hotbar, equipped gear, tools, locked items, and configured target-stock reserves (in hotbar-less games, consumable target stocks + vanilla-locked/quest items replace hotbar immunity). Allow triggering from normal gameplay, Inventory, and Container screens while blocking text inputs, Chat, Pause, and Options (`INP-3`); optionally pair with a zero-new-hotkey modifier click on the container's native `MoveAll` button (`Ctrl + MoveAll`) for single-container strict-match dumps. See the acceptance checks below. |
| `STO-5` | **Bidirectional Target-Stock Restock** | Forgetting to refill water, oxygen, food, arrows, torches, or building staples before leaving base — including in non-stacking games or after running down to `0`. | Supports both partial-stack top-off and empty-slot pulls up to explicit per-item or per-category targets (toggleable via `RestockEnabled`). Ship **sensible out-of-the-box per-category defaults** (e.g., `Water=1, Food=1`, defaulting progression-optional categories to `0` so players aren't spammed with `low stock` alerts — never leave restock inert behind an empty per-item list by default). May share one hotkey with `STO-4` (**Phase 1 Deposit extras** frees backpack slots → **Phase 2 Restock shortfalls**) or use a sibling key/modifier. Rank candidates by a data-driven quality/tier hierarchy (highest quality first; e.g., numeric restore value or ordered tier list). Report unmet shortfalls cleanly (`low stock: Water x1` or `backpack full for restock`). *(Mid-action auto-refill hand while fighting/building stays in Tier 2.)* |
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
| `INV-1` | **Smart Inventory & Chest Sort** | Messy grids with split partial stacks or buried survival essentials. | Merge partial stacks first, then sort deterministically (optional **pinned-essentials priority list** such as Oxygen/Water/Food at the top → category → name → metadata/trait/durability tie-breakers). **Never touch the hotbar or `INV-2` locked slots.** Native-styled button inside existing inventory/chest UI. |
| `INV-2` | **Slot Locking / Favoriting** | Accidentally dumping, sorting, or crafting away weapons, tools, or emergency food. | Simple toggle (`Alt+Click` or similar where UI permits) with a clear visual badge/border keeping item icons full brightness and usable (distinct from vanilla dimmed machine locks). Respected by Quick Deposit, Sort, and Craft-from-Inventory. In dynamic list inventories without fixed slot indices, lock by persistent object ID in a **per-save** local mod sidecar outside game saves (zero save edits) and **flush dirty sidecar state inside the game's primary Save hook** (ignoring hidden backup-autosave filenames, staging changes in memory until save so quitting without saving rolls back locks in sync with the save). In co-op, transmit locked IDs in host-bound RPCs and have the host broadcast a `SaveNotice` to acknowledged modded guests so guest sidecars flush in step with host saves. Count locked consumables toward stock targets (so locking water never pulls an extra bottle). Keep the boundary crisp: **`INV-2` instance locks** protect a specific carried item (naturally ending when consumed or moved into a chest, optionally guarding accidental click-transfers), while rules that must survive consumption or storage belong in **`STO-5` target-stock rules**. |
| `INV-3` | **Return Empty Containers** | Crafting/cooking with bottles, buckets, or bowls deletes or misplaces the container when inventory is tight. | Route returned containers back cleanly without overwriting slots or breaking vanilla recipes. |
| `INV-4` | **Loot Routing (Backpack-First)** | Picked-up raw materials cluttering empty hotbar slots during exploration. | Route plain stackable raw materials into backpack first; keep tools, weapons, consumables, and placeables eligible for hotbar. *(Evaluate per game whether Tier 1 or Tier 2.)* |

### C. Building, Upgrading & Blueprinting Ergonomics
| ID | Primitive | Player Problem Solved | UX & Edge-Case Invariants |
|---|---|---|---|
| `BLD-1` | **Area / Batch Upgrade Planner** | Tediously tearing down and replacing wires, belts, pipes, walls, or foundations one tile at a time when unlocking a higher tier. | Directly inspired by Factorio's Upgrade Planner and Rolf's ONI `upgrade-planner`. Choose "replace X with Y" (+ target material), select an area, and **queue normal in-game replacement/construction** respecting full material costs, labor, research/unlocks, priority, and cancellation. Preserve original geometry, orientation, and network connectivity (never accidentally bridge intentionally separate circuits). Deduplicate multi-tile structures (bridges/machines). |
| `BLD-2` | **Line / Grid Drag-Build ("Zoop")** | Clicking 30 times to place a straight row of foundations, walls, fences, nets, pipes, or crop plots. | Preview exact ghost count and combined cost (`inventory + nearby chests`); place via the game's normal placement & validation path; stop cleanly on blocked tiles or depleted stock. Zero custom save state. |
| `BLD-3` | **Blueprint & Copy-Paste Ergonomics** | Rebuilding repeated factory modules, storage walls, or base layouts by hand — or wrestling with clunky native blueprint tools. | **Prefer enhancing native ghost/blueprint systems first** (material swap inside blueprints, missing-ingredient shopping list, pull-from-nearby-chests for ghost fulfillment, cleaner rotate/mirror/snap). **Greenfield caution:** building a full blueprint system from scratch in a game *without* native ghosts (e.g., *Raft*, *Valheim*) is high-complexity — it introduces custom ghost rendering, structural-support validation, multiplayer ghost sync, undo/cancel state, and often breaks the **zero custom save data** invariant. Prefer `BLD-1` / `BLD-2` first unless the base game already supports ghost construction orders. |
| `BLD-4` | **Relocate Placed Containers & Stations (Co-op-Safe)** | Emptying a full locker across 3 temporary chests just to shift it two feet left or rotate it. | Reuse the game's native placement ghost to reposition/rotate an existing container or station while preserving its contents, custom label, and settings — zero custom save data. **In co-op:** must be host-authoritative (host verifies no peer is watching/editing the container, placement is valid, and active planet/dimension matches, then mutates and syncs transform natively). Cancel cleanly on dimension/planet switch. |
| `BLD-5` | **Destructive Action Safety Guard (Anti-Accident Deconstruct)** | Accidentally clicking and dismantling a loaded storage locker, habitat, or machine while holding the deconstruct tool. | Gate destructive dismantle/deconstruct actions behind a modifier hold (reusing the game's vanilla accessibility/modifier key where available so zero new world hotkeys are added) and display a clear cursor hint when a plain click is blocked. 100% client-only safe even on vanilla hosts. |

### D. Input & Interaction Ergonomics
| ID | Primitive | Player Problem Solved | UX & Edge-Case Invariants |
|---|---|---|---|
| `INP-1` | **Hold-to-Repeat Interact** | Spamming `E` 40 times to fill tanks, load smelters, harvest plots, or collect cooked stacks. | Configurable hold delay + repeat interval; stops immediately on release or look-away. **In multiplayer:** verify that the vanilla echo confirms the pending interaction, including after a target switch or re-press. |
| `INP-2` | **Bulk Craft Modifiers** | Clicking "Craft" 20 times for ropes, planks, or ingots. | Standard `Shift` (+5) / `Ctrl` (+10 or max) modifiers; batch chest sync snapshots into one push per touched chest rather than N snapshots. |
| `INP-3` | **Input Focus & Shortcut Hygiene** | Mod UI stealing movement keys, leaking typed letters into game hotkeys, or firing world drags through UI panels. | Separate UI pointer capture from world input; avoid text-search fields unless game shortcut suppression is verified in-game; `Esc` / right-click closes nested pickers before exiting the screen. Audit input dispatchers beyond text inputs (auto-walk, rotate, hotbar/menu shortcuts firing inside Options or hover panels). |
| `INP-4` | **Contextual Menu Shortcuts & Keycap Legend** | Repetitive mouse travel to click Take All, Sort Backpack, or Sort Container inside inventory/machine screens. | Provide consistent screen-local shortcuts (`Take All`, `Sort Player`, `Sort Other`) accompanied by a subtle bottom legend listing only actions valid for the currently open screen. **Never bind a screen shortcut to the mod's primary Quick Deposit/world hotkey** — dynamically reserve `Cfg.HotkeyKey` so rebinding always keeps primary-hotkey priority and hides collided keys from the legend. Suppress during text input (`INP-3`) and hide non-applicable actions on read-only inventories. |
| `INP-5` | **Batch Filter Multi-Select & Cursor Confinement** | Clicking 50+ entries one-by-one in logistics/filter pickers, or losing the mouse cursor onto a second monitor in windowed/Proton play. | `Select All` (`Ctrl+A`) toggles on large picker lists must suppress per-item conflict-sanitization and UI redraws until the final item (avoiding `O(N²)` UI freezes). Optional client-only UI cursor confinement (`CursorLockMode.Confined` while menus are open, preserving `Locked` during gameplay) solves multi-monitor & Linux/Proton window escape with zero save/co-op impact. |

### E. HUD & World Telemetry
| ID | Primitive | Player Problem Solved | UX & Edge-Case Invariants |
|---|---|---|---|
| `HUD-1` | **Look-At & Nearby Container / Machine Telemetry** | Opening chests/smelters/crops just to check fill level, cook timer, fuel remaining, or growth %. | Minimal, native-styled hover readout (`[used / cap]`, first item, `FULL`) and optional **distance-culled** nameplate capacity badges (`ShowOnlyWhenNearby`) so megabases never become floating-text soup. Event-driven updates; scales cleanly with UI scale and localized names. |
| `HUD-2` | **Rich Item Tooltips** | Guessing stack size, durability, fuel value, hunger/thirst yield, or owned/craftable stock. | Append concise facts (`x owned`, `<craftable>` from inventory + optional nearby chests) to existing tooltips and refresh live after bulk crafts; never bloat or cover the item grid. |
| `HUD-3` | **Lightweight Orientation / Compass** | Getting disoriented without opening a map or spamming waypoints. | Native-feeling compass strip or subtle directional markers when a game's vanilla navigation is unnecessarily opaque. |
| `HUD-4` | **Survival Consumable & Capacity Readiness** | Dying in wrecks or leaving base short on oxygen/water/food because pocket counts aren't visible alongside survival gauges. | Anchor live pocket counts of critical consumables next to their matching survival gauges with a `0`-stock alert tint, plus compact backpack slot usage `[used / cap]` on existing HUD telemetry (labeled clearly so it cannot be misread as a health stat). **Anchor each active gauge independently** (never abort all gauges because an optional/biome-specific gauge is inactive or a bar lacks numeric `valueText`), keep updates **event/dirty-checked (zero per-frame inventory scans or allocations)**, and hide cleanly with native HUD-off/photo toggles. |
| `HUD-5` | **Sidecar-Backed Multi-Recipe Pinning** | Forgetting shopping lists across multiple build/craft goals during an expedition. | Pin multiple craft/build recipes with live per-ingredient `(have / need)` and `<craftable>` counts and a single clear-all control. **Persist pins in a local per-save sidecar** (never in hidden synthetic world objects inside game saves) so saves stay 100% vanilla-clean and the feature stays client-only safe. |
| `HUD-6` | **In-Screen Station Readiness & Progression ETA Telemetry** | Guessing why an auto-crafter stalled, how long the next world milestone will take, or how many multiplier units (e.g., rockets) are active. | Inject missing-ingredient highlights (`available / required`) inside automated crafter pickers, formatted `ETA`s onto world-progress displays, and active global counts into relevant craft/status screens — zero permanent HUD clutter. Clean up any client-subscribed inventory watches on world quit. |
| `HUD-7` | **Co-op Teammate Roster & Edge-Clamped Wayfinder** | Losing track of co-op friends across caves, biomes, or megabases. | Compact teammate list (highlighting local player and `<Host>`) plus a toggleable screen-space distance overlay (`Name (X m)`) that flips behind-camera projections and clamps off-screen markers to viewport edges. 100% client-side using vanilla player transforms (works even on vanilla hosts). |

### F. Vehicle, Base & Navigation Controls
| ID | Primitive | Player Problem Solved | UX & Edge-Case Invariants |
|---|---|---|---|
| `NAV-1` | **Steering / Control Ergonomics** | Fighting awkward steering wheels, anchors, or multi-switch base systems (e.g., Raft's wheel recenter + lock key, toggle all engines/sails). | Keep control state host-authoritative via native messages; let guests toggle locks or switches safely when host supports it. |

### G. Session & Menu Lifecycle
| ID | Primitive | Player Problem Solved | UX & Edge-Case Invariants |
|---|---|---|---|
| `UI-1` | **Continue, Natural Save Sort & Host-Safe Save-on-Quit** | Hunting through unsorted saves on every launch or losing progress on a muscle-memory Quit click. | Main Menu `Continue` previewing the newest non-backup save (name, mode badge, progress, timestamp), natural alphanumeric/date Load-list sorting, and optional async-awaited Save-on-Quit strictly gated to Singleplayer/Host (never guests). Zero custom save data. |

---

## 4. Tier 2 — Comfort / Relaxed Boundary (Opt-In Only)

Examples that **change game rules or progression** and must live behind an explicit opt-in tier (off by default, clearly labeled):
- **Auto-Refill Hand / Auto-Consume Survival Items / Auto-Harvest & Auto-Mine** (automatically consuming food/water/oxygen or harvesting/mining hands-free — alters active survival pacing; distinct from explicit base-side `STO-5` target-stock restock).
- **Backpack-Only or Container Stack-Size Expansion** (e.g., stacking 1-per-slot items to 64 alters carrying capacity, progression pacing, and uninstall/serialization safety).
- **Collision-Bypass Building Placement** (disabling terrain/structure collision checks lets players clip through world geometry — keep physical collision bypass in Tier 2, distinct from precision snap-alignment toggles).
- **Keep Inventory on Death / Full Dismantle Refund** (changes survival risk/economy).
- **Gathering Speed / Machine Optimizer / Drone Speed / Recipe & Unlock Overrides** (changes game balance or progression gates).
- **Unlimited / Cross-Map / Cross-Planet Storage Pulls or Remote Machine-to-Chest Teleportation** (removes spatial base-layout meaning and bypasses vanilla logistics progression; finite host-capped base-scale radius stays in Tier 1).

---

## 5. Cross-Cutting UX Invariants (Check Before Shipping Any Feature)

1. **Minimal Keybinds:** Aim for ≤ 2 new hotkeys across an entire QoL mod; prefer native UI buttons and automatic context hooks.
2. **Native Look & Feel (`QoL-Craft` Branding):** Reuse the game's existing fonts, sprites, sound cues, and Settings/Options screen rather than bolting on foreign IMGUI overlays. Standardize user-facing tab names, headers, and toasts on `QoL-Craft` (repository slugs stay `qol-craft` / `qol-craft-<game>`).
3. **Actionable Storage-Saturation Feedback:** Never stay silent when matching storage is full. Quick Deposit and automated routing must distinguish *deposited cleanly* from *blocked because matching chests are full* (naming the overflowing items/counts so it acts as a prompt to expand storage or process materials) from *temporarily busy* and *no accessible matching chest*.
4. **Zero Silent Failures in Co-op:** If a guest tries a host-authoritative feature on a vanilla host, fail gracefully with a single clear toast (`"Quick deposit requires the host to have <Mod>"`) — never silently corrupt local state.
5. **Honest Defaults:** Safe defaults out of the box (hotbar protected, strict chest matching, Tier 2 off).
