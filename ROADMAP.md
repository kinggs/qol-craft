# `qol-craft` Roadmap — Phase 2: Beyond Storage & Multi-Game Expansion

Stage 1 validated that `qol-craft` can guide multiple independent coding agents to build clean, sub-millisecond, well-tested Vanilla+ storage/logistics mods for *The Planet Crafter* ([Attempt #1](field-notes/planet-crafter-try1.md), [Attempt #2](field-notes/planet-crafter-try2.md)).

Phase 2 widens `qol-craft` in two directions:
1. **Wider than storage:** Expand the catalog and real builds into **HUD telemetry, recipe/world lookup, building/upgrading/painting ergonomics, farming/harvesting flow, machine/production visibility, and co-op coordination** — while keeping the strict **Tier 1 (Vanilla+) vs. Tier 2 (Comfort, off by default)** boundary.
2. **Wider than Unity/BepInEx:** Test `qol-craft` across genuinely different engines and mod loaders (**MonoGame/SMAPI**, **Unity dual-loader BepInEx+RML**, and **Unreal Engine 5 / UE4SS**).

---

## Integration sequence

For the current candidate hashes, live test cards, merge order and release gates, start with the [live launch plan](playbook/mod-launch-plan.md). Planet Crafter has one focused feedback pass before graduation. Raft is now `kinggs/qol-craft-raft` and tracks its public release acceptance in issue #19. After both launches, fold in verified lessons, simplify the workflow twice and then pilot one deterministic automation step.

1. **Consolidate this knowledge base.** Merge the live harvest and the source audit into `main`. Use the [catalog](catalog/qol-catalog.md) for player-facing behavior and defaults, the [architecture guide](architecture/multiplayer-patterns.md) for authority and payment, the [engineering playbook](playbook/engineering-playbook.md) for the build contract, and the [live-testing guide](playbook/live-testing-guide.md) for acceptance. Keep the [three-way audit](field-notes/cross-pollination-pc-raft.md) and [Raft comparison](field-notes/raft-implementation-comparison.md) as evidence. Close the audit after both handoffs are linked. Reconcile the Stage 1 checklist and the Raft experiment ledger against the merged docs before closing their tracking issues.
2. **Integrate Planet Crafter from its current `main`.** Pin the merged knowledge-base SHA. Retest the six 0.3.2 fixes. Then add an offline patch-target gate alongside the runtime audit, prove runner lifetime through scene transitions, and extend deterministic watcher, payment, replay and save-notice tests. Graduate after vanilla reload and Windows/Proton co-op evidence are recorded. Keep [graduation #8](https://github.com/kinggs/qol-craft/issues/8) open through that gate.
3. **Integrate the MIT Raft build from its current `main`.** Pin the same baseline and use [the Raft backlog](https://github.com/kinggs/qol-craft-raft/issues/2) as the starting work list. Fix fresh-config restock, native Options and build stamps. Add frame-sequence tests for prepayment and cancellation. Close the parity gates below before switching the play group.
4. **Harvest new evidence back into this repo.** Send confirmed cross-game lessons through a focused knowledge-base PR. Keep game hooks, distribution scripts and game-specific tests inside their mod repos.

### Recommended Raft cutover gate

- Ship a single versioned BepInEx ZIP for Windows and Proton. Match the installed build, archive, Options and handshake stamps. Require active category restock, a discoverable inventory sort control, usable steering and sail/engine keys, and refuel support for the devices used by the play group.
- Verify guest deposit, craft, build and refuel. Require full payment before world effects and test timeout, retry, reconnect, the last shared item and the last free slot with a host and two guests. Keep unproven guest transfers disabled. If a third player is unavailable, defer the full replacement unless the play group explicitly accepts narrower guest functionality.
- Run a normal co-op session on a cloned world with the exact release ZIP, then save, reload and reconnect. Also load the cloned save with the loader disabled. Retain the previous mod artifact and a pre-cutover save backup through acceptance.
- Confirm whether bulk craft, anchor and reverse controls, compass or raft marker, hold-to-collect, RML, or Relaxed features are required for this group before locking the release scope. The recommended baseline defers these until the group identifies a blocker.

### Implementation session preflight

Open one session inside each mod repo so its own instructions and clean-room rules apply. Record the branch, commit, knowledge-base pin, game build and loader. Verify Git fetch/push, package restore, the pinned SDK and shell tools, and the path to the installed game assemblies. Run the existing verification gate before changing code. Use independent review for high-risk payment or persistence changes and keep one coordinator responsible for merges and release evidence.

## Phase 2A — Complete & Graduate *The Planet Crafter* (Mod #1)

1. Fold the 11 Attempt #2 lessons into `qol-craft` (`playbook/`, `architecture/`, `catalog/`, `.agents/skills/qol-mod-engineering/`) — **completed**.
2. Run **Stage C** (pure-vanilla save safety check) and **Stage D** (two-machine Windows ↔ Linux/Proton + three-player contention matrix) — specifically verifying `WatcherRules` busy-container detection and host-to-guest `SaveNotice` sidecar flushes.
3. Complete the release checks for the canonical `kinggs/qol-craft-planet-crafter` graduation build.

---

## Phase 2B — Mandatory Pre-Build Research Protocol (For Every New Game)

Before writing a single line of mod code for a new game, run a focused **clean-room research pass** and record findings in [`catalog/reference-implementations.md`](catalog/reference-implementations.md) (cross-game inspiration) and the new game repo's `docs/Research.md`:

1. **Survey the community's 10–15 most-loved QoL mods** (Nexus, Thunderstore, Modrinth, GitHub) — **strictly clean-room** (study *what friction players hate* and *what UX works*, record exact licences, never copy GPL/ARR/proprietary code).
2. **Map recurring non-storage friction into [`catalog/qol-catalog.md`](catalog/qol-catalog.md):**
   - **HUD & Telemetry (`HUD-*`):** Contextual hover tooltips, machine progress/output rates, NPC/teammate map pins, daily reminders/checklists, buff/timer bars.
   - **Building & Upgrading (`BLD-*`):** In-place tier upgrade/replace, pipette/eyedropper, area paint/demolish preview, blueprint ghost snapping, craft-from-nearby-chests.
   - **Inventory & Loadouts (`INV-*`):** Smart sort, item locking, quick equipment/tool swapping, bulk split/transfer, trash/filter rules.
   - **Crafting & Lookup (`UI-*`):** In-game recipe/ingredient/usage lookup ("what uses this?", "where does this drop?"), missing-ingredient checklists, craft-queue visibility.
   - **Automation & Field Chores (`AUT-*`):** Vanilla-rule-preserving interaction smoothing (harvest/replant helpers, collector/net emptying, fuel/input visibility — keeping rule-bending automation cleanly walled off in Tier 2).
3. **Inspect the real installed game & savegames** (exact build ID, engine, loader, multiplayer authority model, save format) and clone a dedicated test save (`QolTest-1`) before building.
4. **Pick a tight Milestone 1 slice** (1–2 high-impact non-storage + storage QoL features) and run [`playbook/live-testing-guide.md`](playbook/live-testing-guide.md) Stages 0 + A–D.

---

## Phase 2C — Target Game Waves

### Wave 1 (Immediate Research & Next Builds)

| Game | Engine & Modding Stack | Why It Stress-Tests `qol-craft` | Beloved QoL Areas Beyond Storage to Study (Clean-Room) |
|---|---|---|---|
| ***Stardew Valley*** | MonoGame / C# (`net6+`) · **SMAPI** | First non-Unity C# ecosystem; official mod API, native multiplayer messaging, GMCM native config menu. | *UI Info Suite 2* (HUD telemetry, crop/machine timers, luck/birthday icons), *Lookup Anything* (contextual wiki/recipe overlay), *NPC Map Locations*, *Data Layers* (sprinkler/scarecrow coverage), *Better Chests* / *Chests Anywhere*, *Automate* (Tier 1 vs. Tier 2 boundary study!). |
| ***Raft*** | Unity / Mono (`net472`, C# 7.3) · **BepInEx 5 + RML** (PlayFab co-op) | Dual-loader C# 7.3 ceiling + split-ownership co-op (`kinggs/raft-qol` baseline). | Building/painting/upgrading ergonomics (area paint, in-place plank/foundation upgrade, blueprint/pipette), collection-net & purifier/smelter telemetry, engine/fuel HUD, item locking + clean greenfield `qol-craft-raft` evaluation. |
| ***StarRupture*** | **Unreal Engine 5** · UE4SS / `dwmapi.dll` proxy mod loader / `.pak` | First **non-C# / Unreal Engine 5** target — tests how well `qol-craft`'s pure-logic separation, verification honesty, and co-op patterns translate outside .NET/Unity. | Factory/base telemetry, build/upgrade/dismantle ergonomics, logistics/inventory friction, dedicated-server & co-op sync constraints, HUD readability. |

### Wave 2 (Queued After Wave 1 Validates Multi-Engine & Non-Storage Patterns)

| Game | Engine & Modding Stack | Notes |
|---|---|---|
| ***Graveyard Keeper 2*** | Unity · BepInEx / MelonLoader (emerging, launched Sept 2026) | Huge non-storage QoL potential: recipe/tech-tree lookup, crafting queue visibility, automation/worker telemetry, energy & day-cycle HUD. |
| ***Romestead*** | Unreal Engine · UE modding pipeline (Early Access) | Co-op survival & colony management — villager/colony task visibility, building ergonomics, shared storage. |
| ***Windrose*** | Unreal Engine 5 · UE5 extension framework (Early Access, April 2026) | Open-world pirate co-op survival — ship/crew HUD telemetry, supply/ammo/repair logistics, client-vs-server co-op boundaries. |

---

## Phase 2D — Template & Tooling Extraction Gate

The shared verification contract is ready to document. Keep executable extraction gated as follows.

Only after **2+ distinct games** (e.g., *The Planet Crafter* + *Stardew Valley* or *Raft*) share identical build/test/packaging/CI conventions will `qol-craft` extract reusable templates or shared scripts — avoiding premature boilerplate.
