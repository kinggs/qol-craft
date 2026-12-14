# Manual Playtest & Multi-Agent Evaluation Guide

A reusable, game-agnostic protocol for live-verifying a `qol-craft-<game>` mod before claiming readiness — and for comparing parallel agent builds cleanly without cross-contaminating a shared game installation.

> **Epistemic boundary:** Green builds, pure-logic tests, and headless `-batchmode -nographics` boots never replace this guide. Follow every applicable stage against a real interactive launch and record the exact build stamp, game build ID, and observed results in the mod repo's `docs/Testing.md`.

---

## Step 0 — Pre-Flight & Save Safety

Complete this before launching the game with a new build:

1. **Back up your real progression save offline** (outside the game's live save directory).
2. **Clone a dedicated test save** (for example, `QolTest-1`) and **update any internal display-name or world-name field** (such as `"saveDisplayName"` in Planet Crafter JSON saves or the embedded world name in Raft saves) — some games write saves back to the folder named *inside* the save file rather than the directory it was loaded from, so a folder-renamed copy alone can overwrite your real save!
3. **Verify loader prerequisites:**
   - Check Steam/Proton launch options (e.g., `WINEDLLOVERRIDES="winhttp=n,b" %command%` for BepInEx 5 on Linux/Proton).
   - On **Unity 6 + BepInEx 5**, verify `HideManagerGameObject = true` in `BepInEx/config/BepInEx.cfg` (default `false` can hang GUI launches permanently on `BootScene` → `Intro`).
4. **Ensure only one build under test is installed:**
   - Remove any previous attempt's plugin directory, `.cfg` file (when testing fresh defaults), and sidecar lock files before extracting the candidate zip into `BepInEx/plugins/`.
   - Keep BepInEx itself, `BepInEx.cfg` (`HideManagerGameObject = true`), Steam launch options, and your cloned test save intact between builds.

---

## Stage A — Boot, Native Options UI & Telemetry Smoke (1–2 min)

1. **Interactive launch & log check:** Launch the game normally (not `-batchmode`), load the test save, and inspect `BepInEx/LogOutput.log` (or engine log):
   - Exact auto-stamped `DisplayVersion` (`<semver>+b<N>.<sha>`) appears in the startup banner.
   - Zero Harmony patch errors, missing-method exceptions, or per-frame log spam.
2. **Native Options tab (`Options → QoL-Craft`):**
   - Tab opens cleanly using native fonts/controls (no foreign IMGUI chrome).
   - **Live `STATUS` header** shows the exact installed `DisplayVersion` and current solo/co-op sync state.
   - Checkboxes are real toggles (not accidentally cloned `TMP_Dropdown` controls), sliders update both their handle and numeric value readout live, and scrolling works smoothly if the tab has >8 controls.
   - Changing a setting persists across closing/reopening Options and updates live behavior (remember: if an older `.cfg` was kept on disk, verify the live values match expectations).

---

## Stage B — Solo Functional & Edge-Case Script (5–10 min)

Run through each check against the cloned test save and note pass/fail plus any UX friction:

1. **Safe-UI allowlist (`STO-4`, `INP-3`):**
   - Press the primary hotkey (`G`) in normal world gameplay → deposits matching items and prints a concise summary toast.
   - Open Inventory (`Tab`) and press `G` → deposits matching items and refreshes the open grid live.
   - Open a communal container and press `G` → deposits cleanly without corrupting the open view.
   - Open Chat, a container rename box (`TextInput`), Pause, and Options → pressing `G` is **blocked** and never leaks into gameplay.
2. **Partial-fit storage saturation feedback:**
   - Hold more matching units than remaining space across nearby matching lockers (e.g., 10 Iron with 7 free slots) → moves 7 and explicitly reports the 3 blocked by full storage (`Deposited 7 ... (full: Iron x3)`).
3. **Per-container exclusion (`STO-6`):**
   - Label one matching container `[private]` and another with bare whole-word `private` (e.g., `Private` or `Iron (private)`) → both are skipped for deposit **and** restock.
   - Confirm a non-matching substring (e.g., `Deprived`) is **not** falsely excluded.
4. **Base-scale reach & warm hot-path timing (5-press benchmark):**
   - Stand around a corner within the game's vanilla base-automation reach (e.g., `20m` sphere with `RequireLineOfSight = false`) → reaches matching lockers cleanly.
   - Enable `DebugLogging = true` and trigger `G` **5 times in sequence** (1 cold press to warm prefab/delegate caches + 4 warm presses) and inspect the standardized 1-line `[Perf]` log entries (`constructed=`, `inReach=`, `communal=`, `producers=`, `moved=`, `elapsed=`) → confirm warm median stays well under `< 2 ms` (target sub-millisecond on typical bases).
5. **Asymmetric Producer Pull (`ProducerOutput` vs. `Excluded`):**
   - Empty a target consumable (e.g., Water) and trigger `G` near an output-only producer (Water Collector, Auto-Crafter, Water Purifier) → pulls the consumable into the backpack (draining producers before equal-quality lockers).
   - Hold extra units of that consumable and press `G` → extras are **never** pushed back into producer machines.
   - Verify seed/grower slots, recipe converters, and shredders/destructors are completely untouched.
6. **Data-driven Quality / Tier Hierarchy (`STO-5`):**
   - Empty food/consumables near mixed-tier storage and press `G` → pulls the **highest-quality** tier first (e.g., High Quality Food > Beans > Squash > Eggplant).
   - Hold multiple tiers above the target stock and press `G` → keeps the highest-quality items and deposits lower-tier extras first.
7. **`Alt+Click` Item Locking (`INV-2`) & Save-Lifecycle Sync:**
   - `Alt+Click` a carried item → clear visual badge/border renders immediately (and survives frame-1 `Start()` lifecycle) while keeping the item icon full brightness and usable.
   - Press `G` with a locked item and an unlocked sibling of the same type → locked item stays, unlocked sibling deposits.
   - Unlock the item and press `G` → deposits cleanly.
   - Lock a consumable (e.g., Water) → counts toward the target stock so `G` does **not** pull an extra redundant bottle.
   - **Save + reload check:** Lock an item, save the game, reload → lock persists.
   - **Quit *without* saving check:** Toggle a lock, quit to menu **without saving**, reload → lock rolls back in sync with the save (verifies per-save sidecar flushed inside the game's Save hook, never written immediately on click).
8. **Shortfall & full-backpack ordering:**
   - Trigger `G` out of range of an essential item below target → reports `low stock: <Item> x<N>` clearly (and does not spam progression-optional categories defaulted to `0`).
   - Trigger `G` with a full backpack holding depositable loot plus a shortfall → Phase 1 deposits first to free slots, then Phase 2 restocks into the freed slots (or reports `backpack full for restock` when nothing could be deposited).

---

## Stage C — Vanilla Save Safety Check

1. Uninstall the mod (or launch with `DOORSTOP_DISABLE=1 %command%` on BepInEx).
2. Load the exact test save in pure vanilla.
3. Confirm zero load errors, zero missing/corrupted items, and exact item counts preserved across backpack and containers.

---

## Stage D — Live Co-op Matrix

Run with a real second machine (e.g., Windows host ↔ Linux/Proton guest) and inspect logs on **all** peers:

- [ ] **Modded Host + Modded Guest:** `Hello`/`HelloAck` exchanges `DisplayVersion`; Options `STATUS` shows parity; guest deposit, restock, producer pull, and `Alt+Click` locked IDs execute atomically on host and refresh guest UI cleanly.
- [ ] **Modded Host + Vanilla Guest:** Zero unknown-packet errors or disconnects; vanilla guest sees container updates via native snapshots.
- [ ] **Vanilla Host + Modded Guest:** Guest sees one clear fallback toast (`"Quick Deposit requires the host to have QoL-Craft"`); local state untouched.
- [ ] **Busy-locker contention:** Host holds a matching locker open while guest triggers `G` → open locker skipped cleanly (`busy`).
- [ ] **Close / immediate reopen & save / reload:** Compare actual container and backpack contents across peers.
- [ ] **Three-player contention & reconnect recovery (required before claiming contention safety):** Host + two guests race for the last slot/unit; verify conservation across all three peers and clean state after disconnect/reconnect.

---

## Stage E — Multi-Agent Parallel Evaluation Protocol

When running multiple coding agents in parallel against the same `qol-craft` commit to validate playbook ergonomics and compare implementations:

1. **Isolate every run in its own sibling repository** outside `qol-craft` (keeping the canonical `qol-craft-<game>` name reserved until a run graduates):
   - Example: `qol-craft-<game>-try2-codex`, `qol-craft-<game>-try2-gemini`, `qol-craft-<game>-try2-claude`.
2. **Pin the exact `qol-craft` commit SHA** in the shared kickoff prompt so every agent reads the same rules, catalog, and playbook revision.
3. **Prevent shared game-folder collisions (mandatory guardrail):**
   - Instruct all parallel agents to **build, run `make verify`, and produce an installable `dist/<zip>` only** — **do NOT install into the shared Steam `BepInEx/plugins/` folder or launch the game** while parallel runs are active.
   - Ask each agent to stamp a clear attempt/agent identifier in its README, `version.txt`, and zip filename (e.g., `try2-codex`, `try2-gemini`, `try2-claude`) so artifacts are unmistakable.
4. **Test one zip at a time against a frozen baseline save:**
   - Keep a **frozen read-only backup** of your cloned `QolTest-1` save (outside the live save directory) and copy it cleanly back into the live save slot before each candidate run so every build starts with identical world objects, lockers, and backpack contents.
   - Cleanly remove the previous candidate's plugin folder, `.cfg`, and sidecar lock files from the Steam directory (Step 0).
   - Extract Candidate #1's zip, run **Stages A–C** (including the 5-press `G` benchmark with standardized `[Perf]` telemetry for apples-to-apples timings), record scores and friction in the tracking issue (e.g., `kinggs/qol-craft#4`), then reset to Step 0 + restore the frozen save before testing Candidate #2 and Candidate #3.
5. **Harvest findings before graduating:** Fold cross-game lessons back into `qol-craft` before promoting the winning approach to the canonical `qol-craft-<game>` repository.
