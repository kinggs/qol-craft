# Field Notes: *The Planet Crafter* — Attempt #1 (`try1-gemini`)

- **Experimental Attempt #1 repo:** [`kinggs/qol-craft-planet-crafter-try1-gemini`](https://github.com/kinggs/qol-craft-planet-crafter-try1-gemini) (MIT, commits `1a649bf` → `a5aa85c`, plus handoff updates `725fcd2` / `1811911` / `488a029`)
- **`qol-craft` baseline commit:** `27f6a8f7b1859576ae07e2787069653e80ce703e`
- **Target game & runtime:** *The Planet Crafter* `v2.104` (Steam Build `26411416`) → `v2.206`, Unity `6000.3.2` → `6000.3.27`, Mono `netstandard2.1`, Unity Netcode for GameObjects (`Unity.Netcode.Runtime`), Unity New Input System (`Unity.InputSystem`)
- **Test setup:** Arch Linux / Omarchy + Steam Proton Experimental + BepInEx `5.4.23.6` `win_x64` (`WINEDLLOVERRIDES="winhttp=n,b" %command%`, `HideManagerGameObject = true`)

Attempt #1 was the first greenfield build executed from `qol-craft`, intentionally isolated under `qol-craft-planet-crafter-try1-gemini` so the canonical `qol-craft-planet-crafter` repo name stays free for later multi-agent runs and graduation.

---

**Evidence boundary.** Pure-logic verification (32/32 linked NUnit tests in `35 ms`, zero game DLLs), `Release -warnaserror` compilation, POSIX zip packaging, and live solo host playtesting through game `v2.206` (`0.1.0+b9.a5aa85c`: `0.14–0.69 ms` warm execution at `20m` reach, scrollable **Options → QoL-Craft** tab, asymmetric Water Collector pull, `Alt+Click` gold border + top-left padlock badge surviving save + reload, food quality hierarchy pulling **Beans**, bare `private` locker exclusion, and open-inventory `G` refresh) are verified. **Still pending:** vanilla save/reload check (`DOORSTOP_DISABLE=1`) and the full multi-machine co-op verification matrix.

---

## 1. Commit & Verification Ledger (`1a649bf` → `a5aa85c`)

| Commit | Summary | Verification Level |
|---|---|---|
| `1a649bf` | Milestone 1 Quick Deposit (`STO-4` + `STO-6`), pure-logic NUnit suite, NGO co-op protocol, `Makefile` & packaging scripts | Pure-logic tests + `Release` build + solo live test |
| `c202d17` | Allow Quick Deposit in Inventory/Container UI (`InputGuard` allowlist) + automate `HideManagerGameObject = true` | Pure-logic tests + live solo (`v2.104` / `v2.206`) |
| `a183bdd` | Mark repo clearly as Attempt #1 experimental run (Gemini) | Docs |
| `fc9eb83` | Default `RequireLineOfSight = false` + record live solo playtest findings | Pure-logic tests + live solo (`v2.206`) |
| `3c4cdfe` | Document Run 1 decisions & learnings in `README` | Docs |
| `dc6bbf0` | Hot-path perf optimization (struct pre-cull, prefab cache, open delegate, hotkey cache, `Stopwatch` telemetry) + native Options tab with `STATUS` header | Pure-logic tests + live solo (`0.14–0.19 ms`) |
| `9443248` | Fix `TMP_Dropdown` hidden-`Toggle` & slider value label bugs in Options tab; match bare `private` locker labels | Pure-logic tests + live solo screenshot (`v2.206`) |
| `285c5b2` | Bidirectional Target-Stock Restock, Asymmetric Producer Pull (`MachineGenerator`/`MachineAutoCrafter`), Quality Hierarchy (`GetGroupValue()`), `Alt+Click` lock sidecar, `20m`/`100m` reach, Protocol v2 | 32/32 pure-logic tests + live solo (`0.14–0.69 ms`, Water Collector pull & Iron lock verified) |
| `a5aa85c` | Fix missing lock indicator via dedicated `QolCraftLockOverlay` (gold border + top-left padlock) surviving frame-1 `InventoryBlock.Start()` | 32/32 pure-logic tests + `Release` build + **live solo verified** (`0.1.0+b9.a5aa85c`: gold badge, save/reload persistence, food quality hierarchy pulling Beans; surfaced sidecar save-sync quirk) |

---

## 2. What Worked Really Well

### A. Single-Authority Server Inventory Model (Unity NGO)
- Direct assembly inspection of `SpaceCraft.InventoriesHandler` showed that **every inventory — including every guest's backpack and every constructed locker — lives authoritatively on the host** in `InventoriesHandler._allWorldInventories`.
- Because ownership is not split between guest backpack and host locker, Quick Deposit and Restock execute atomically in one server tick: no split-ownership reservations or Raft-style 3-second settle windows are needed.
- Open containers are tracked natively via `InventoriesHandler._clientInventoryWatchers` (any watcher `clientId != requesterClientId` marks a container busy).
- Calling `DirtyInventory(invId, 0uL, ignoreEditingClient: true)` once per touched inventory batches native `DirtyInventoryClientRpc` replication cleanly.
- `Unity.Netcode.CustomMessagingManager.InvokeNamedMessage` silently ignores unregistered message hashes with zero errors or disconnects, making client-initiated `Hello` → `HelloAck` vanilla-peer safe by construction.

### B. Linked Pure-Logic NUnit Suite & Two-Speed `Makefile`
- Keeping `Logic/` completely free of Unity/game DLL imports and linking production files straight into NUnit gave a **32-test, `35 ms` feedback loop** (`make verify-and-fix` ~2s after edits; `make verify` ~3s with `Release -warnaserror` and POSIX zip check before done).
- Evolving Milestone 1 Quick Deposit into Bidirectional Target-Stock Restock, Quality Hierarchy, `ItemLockSet`, and `ProtocolCodec` v2 required zero engine mocks and caused zero logic regressions.

### C. Sub-Millisecond Hot-Path Performance (`0.14–0.69 ms` Warm)
- Measured live at `20m` across `207` constructed objects on a 5.28 GTi base:
  - Struct-only squared-distance pre-cull (`WorldObject.GetPosition()`) and planet filter (`GetPlanetHash() == currentPlanetHash`) before touching `GameObject` / `Collider` / raycasts.
  - Prefab classification cached by `Group.stableHashCode` instead of repeating component traversals per container.
  - Private engine methods (`DirtyInventory`) bound once via typed open delegates (`Delegate.CreateDelegate`) instead of per-call `MethodInfo.Invoke`.
  - Skipping empty containers on deposit and non-consumable producer snapshots on restock, with opt-in `DebugLogging` + `Stopwatch` telemetry.

### D. Data-Driven Quality Hierarchy & Native Options `STATUS` Header
- `GroupItem.GetGroupValue()` exposes the exact restore value for every consumable (High Quality Food `90` > Beans `60` > Squash `40` > Eggplant `25`), enabling quality-first reserves and restocks with zero hardcoded item tables.
- Cloning vanilla `OptionsPanel` controls (`Scroll View Game`, Toggle, Slider) produced a native **Options → QoL-Craft** tab with a live `STATUS` header (`BuildMetadata` + `CoopSession` sync state) and zero IMGUI chrome.

---

## 3. What Bit Us (Concrete Traps for Future Runs)

1. **Unity 6 + BepInEx 5 black-screen hang (`HideManagerGameObject = true`):**
   - On Unity `6000.3.x` + BepInEx `5.4.23.6` (`win_x64` under Proton), default `HideManagerGameObject = false` in `BepInEx.cfg` caused a permanent black-screen freeze on `BootScene` → `Intro` (even ignoring Hyprland `SUPER+W` polite close).
   - Worse, headless `-batchmode -nographics` booted cleanly with `HideManagerGameObject = false` (Doorstop → BepInEx → Harmony attach → 0 errors), hiding the hang until interactive GUI launch.
   - **Fix:** Flip `HideManagerGameObject = true` automatically in install scripts and never treat headless boot as interactive GUI verification.
2. **Unity `TMP_Dropdown` hidden `Toggle` & slider cloning traps:**
   - Scanning `OptionsPanel.tabsContent` with `GetComponentInChildren<Toggle>()` matched the Language `TMP_Dropdown`'s internal template toggle, turning every mod checkbox into an `"English"` dropdown (`9443248`).
   - Cloned slider rows also kept vanilla `UiSliderFloat` helpers and a second value `TMP_Text` stuck at `"8"`.
   - **Fix:** Reject any `Toggle` with a `TMP_Dropdown`/`Dropdown` ancestor, prefer real native option-binder rows, strip `UiSliderFloat` helpers, and update both title and numeric value `TMP_Text`s.
3. **Unity `SetDisplay()`-before-`SetActive(true)` frame-1 `Start()` wipe:**
   - `InventoryDisplayer.SetInventoryBlocks` calls `InventoryBlock.SetDisplay()` on an inactive cloned slot and *then* calls `gameObject.SetActive(true)`. Unity runs `InventoryBlock.Start()` on frame 1 afterward, resetting `lockedImage.SetActive(false)`.
   - **Fix (`a5aa85c`):** Render custom slot indicators as dedicated non-raycast-blocking child GameObjects (`QolCraftLockOverlay`) synced from **both** `SetDisplay` and `Start`.
4. **Blanket UI blocking frustrated real play:**
   - Initially blocking `G` whenever `WindowsHandler.GetHasUiOpen()` was true prevented quick-depositing while viewing the backpack (`Tab`) or a locker.
   - **Fix (`c202d17`):** Use an explicit safe-UI allowlist (`World`, `Equipment`, `Container`) paired with a focused `TMP_InputField` guard so Chat, Rename, Pause, and Options stay blocked while Inventory/Container grids refresh live.
5. **Seed/input machine hazards during asymmetric pull:**
   - `MachineGrowerBase` / `MachineGrowerVegetationHarvestable` stores the **seed** in its primary `_inventory`, while `_secondInventory` holds growing world plants requiring `CreateNewGrowable()` on harvest; `MachineConvertRecipe` holds live recipe inputs; `MachineDestructInventoryIfFull` (Shredder) destroys contents when full.
   - **Fix (`285c5b2`):** Classify prefabs explicitly into `Excluded`, `CommunalStorage` (Push+Pull), and `ProducerOutput` (Pull-Only: `MachineGenerator`, `MachineAutoCrafter`).
6. **Progression-optional target stock defaults & sticky `.cfg` files:**
   - Defaulting `TargetPurifyStock = 1` on a non-toxic planet spammed `low stock: Purify x1` on every `G` press; optional/late-game categories must default to `0`.
   - Separately, bumping a BepInEx config default in code does **not** overwrite an existing `.cfg` file on disk during iterative testing (`10m` stayed `10m` until updated in the live `.cfg`).
7. **Save-clone display name collision:**
   - Cloning `Standard-1.json` → `QolTest-1.json` before live testing showed two identical `"Standard-1"` entries in Load Game until `"saveDisplayName"` inside the JSON was updated too.
8. **Missed pre-publish OSS hygiene gate:**
   - Starting locally (`git init`) and later pushing publicly with `gh repo create --public` ran a privacy scan (`gitleaks` / `git log -p`) but skipped the full `open-source-repo` / `oss-audit` profile pass (`SECURITY.md`, `.gitattributes`, `AGENTS.md` profile).
9. **Sidecar lock save-lifecycle desync (quit without saving):**
   - Writing `Alt+Click` locked `WorldObjectId`s immediately to a global sidecar file (`BepInEx/config/...locks.txt`) meant toggling a lock and quitting *without saving* still showed that item locked on reload (because the pre-existing item kept the same `WorldObjectId`).
   - **Fix for future runs (`INV-2`):** Scope sidecar lock files **per save** (keyed by save name/world ID) and **flush dirty sidecar state inside the game's Save hook** (staging changes in memory until save) so quitting without saving rolls back locks in sync with the save while keeping zero custom save data. Keep consumption-surviving rules in `STO-5` target stocks rather than instance locks.

---

## 4. Build Efficiency & Rework Harvested

Five of Attempt #1's nine commits (`c202d17`, `fc9eb83`, `dc6bbf0`, `9443248`, `a5aa85c`) were preventable rework loops caused by missing Day-1 checklists and undocumented Unity/BepInEx pitfalls. Those lessons have been folded back into [`catalog/qol-catalog.md`](../catalog/qol-catalog.md), [`playbook/engineering-playbook.md`](../playbook/engineering-playbook.md), and [`.agents/skills/qol-mod-engineering/references/game-onboarding.md`](../.agents/skills/qol-mod-engineering/references/game-onboarding.md) so Attempt #2 starts clean from commit #1.
