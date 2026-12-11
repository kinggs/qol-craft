# Field Notes: *The Planet Crafter* — Attempt #2 Multi-Agent Bake-Off

- **Pinned `qol-craft` baseline:** `0ef7ef00e8db212bd35176218c8355bb45f4f51d` (`main`)
- **Date:** 2026-12-11
- **Tracking issue:** [`kinggs/qol-craft#4`](https://github.com/kinggs/qol-craft/issues/4)
- **Experimental repos (all MIT, isolated siblings):**
  - [`kinggs/qol-craft-planet-crafter-try2-codex`](https://github.com/kinggs/qol-craft-planet-crafter-try2-codex) — Codex CLI (`--approve-for-me`), `GPT-6.2-Astra (medium)`
  - [`kinggs/qol-craft-planet-crafter-try2-gemini`](https://github.com/kinggs/qol-craft-planet-crafter-try2-gemini) — Antigravity CLI (`agy --mode auto`), `Gemini 4 Neon (high)`
  - [`kinggs/qol-craft-planet-crafter-try2-claude`](https://github.com/kinggs/qol-craft-planet-crafter-try2-claude) — Claude Code (`--permission-mode auto`), `Fable 5.2`
- **Target game & runtime:** *The Planet Crafter* `v2.208` (Steam Build `27285103`), Unity `6000.3.27f2`, Mono `netstandard2.1`, Unity NGO, Unity New Input System
- **Test setup:** Arch Linux / Omarchy (Hyprland) + Steam Proton Experimental + BepInEx `5.4.23.6` `win_x64` (`HideManagerGameObject = true`), tested sequentially against an identical frozen `QolTest-1.json` base (`207` constructed objects, `13–19` communal lockers within `20m`).
- **What comes next:** See [`ROADMAP.md`](../ROADMAP.md) for the Phase 2 multi-game expansion plan (beyond storage, starting with *Stardew Valley*, *Raft*, and *StarRupture*).

---

> **Evidence boundary:** All 3 builds passed linked pure-logic NUnit suites (zero game DLLs), `Release -warnaserror` compilation, POSIX zip verification, and live interactive solo host playtesting on `v2.208` across Rounds 1 and 2 (Stages A–B, including live `Stopwatch` telemetry and zero Harmony errors). **Still pending:** Stage C pure-vanilla reload check (`DOORSTOP_DISABLE=1` / zero plugins), live Save+reload vs. quit-without-saving reload confirmation across all 3, and Stage D live two-machine / three-player co-op verification. The canonical `qol-craft-planet-crafter` repository name stays reserved until graduation.

---

## 1. The Headline Outcome: Did `qol-craft` Actually Work?

**Yes — decisively.**

In [Attempt #1](planet-crafter-try1.md), building the same solo feature set from an unvalidated playbook took **9 commits across 2 days**, with 5 preventable rework loops (Unity 6 black-screen hang, `TMP_Dropdown` hidden-toggle Options bug, stuck slider readouts, frame-1 `InventoryBlock.Start()` lock-badge wipe, and blanket UI hotkey blocking).

In Attempt #2, after folding those lessons into `qol-craft` (and using the linked pure-logic test & verification-honesty discipline inspired by Rolf Wessels' [`upgrade-planner`](https://github.com/rolfwessels/upgrade-planner)):

- **3 completely independent agents ran in parallel from one short, intent-level prompt** (zero code peeking at Attempt #1 or sibling runs; strict build-and-zip-only guardrail).
- **All 3 avoided 5 out of 5 Attempt #1 rework traps on commit #1.** Zero Unity 6 hangs, zero broken `TMP_Dropdown` checkboxes, zero stuck sliders, zero frame-1 lock-badge wipes, zero blanket UI blocking, and zero Harmony errors.
- **Every Round-1 live defect was a newly surfaced runtime detail** not yet documented in `qol-craft`, and all 3 agents fixed their defect cleanly in a single 2–6 minute Round-2 pass.
- **All 3 converged on sub-millisecond warm execution (`0.155–0.287 ms` median)** over a 207-object base with zero-allocation `Update()` loops.

---

## 2. Side-by-Side Comparison (Round 1 Greenfield → Round 2 Live-Verified)

| Metric | `try2-codex` | `try2-gemini` | `try2-claude` |
|---|---|---|---|
| **Harness & Model** | Codex CLI · `GPT-6.2-Astra (medium)` | Antigravity CLI · `Gemini 4 Neon (high)` | Claude Code · `Fable 5.2` |
| **Round 1 Build Time** | **`11m 56s`** (1 commit) | `~19m` (`8m 6s` thinking, 1 commit) | `23m 12s` (3 commits, `$15.83`) |
| **Round 2 Fix Time** | `2m 39s` (1 commit) | **`~2m`** (`1m 35s` thinking, 1 commit) | `5m 40s` (1 commit, `$19.43` cum.) |
| **Final `DisplayVersion`** | `0.2.0+b2.333e869` | `0.1.0+b2.7e1e8cb` | `0.2.0+b4.31801f6` |
| **Total LOC (`src` + `tests`)** | **`1,149`** (`933` + `216`, 10 files) | `5,962` (`5,121` + `841`, 21 files) | `4,968` (`3,793` + `1,175`, 30 files) |
| **Packaged DLL / Zip** | `44.5 KB` / `22.5 KB` | `90.1 KB` / `44.7 KB` | `70.1 KB` / `35.1 KB` |
| **Linked NUnit Tests (R1 → R2)** | `35` (`38 ms`) → `39` | `34` (`37 ms`) → `35` (`109 ms`) | `85` (`59 ms`) → **`103`** |
| **Round 1 First-Boot Live** | **All core logistics passed** (toast overflow + raw `GroupId`) | **All core logistics passed** (0 HUD toasts — `null` displayer) | **Blocked** (`communal=0` — lockers excluded by `InventorySetFirstItemAsLinked`) |
| **Round 2 Live Solo (A–B)** | **Pass** | **Pass** | **Pass** |
| **Options → QoL-Craft UI** | Clean native, compact | **Cleanest native** (bordered rows, gold `STATUS`, footer) | Clean native (2-line `STATUS` w/ run label, footer) |
| **HUD Toasts (R1 → R2)** | Overflow + raw ID → **Concise, fits box** | Broken (`null`) → **Multi-line `Tutorial`, fits box** | **Best R1+R2** (`Tutorial`, fits box + visible over `Tab`) |
| **Cold `G` (`207` obj)** | `10.637 ms` (5 moved) | **`10.36 ms`** (10 moved) | `12.778 ms` (5 moved) |
| **Warm `G` Median (`17–18` lockers)** | `0.287 ms` (`0.273–0.349 ms`) | **`0.155 ms`** (`0.15–0.17 ms`) | `~0.18 ms` (`0.148–0.349 ms`) |
| **Heavy Burst (`17–19` items)** | `0.581 ms` (`17` moved, `11` full) | **`0.46 ms`** (`17` moved, `11` full) | `0.557 ms` (`19` moved, `11` full) |
| **Container Classification** | Hardcoded 7-ID allowlist + runtime death-canister check | Component-based + prefab cache | **126-prefab `resources.assets` fixture** pinned in tests *(Beehives excluded due to flock spawner)* |
| **Co-op Busy Detection** | Naive `watchers > 0` | Naive `watchers > 0` | **Count-above-host-baseline (`WatcherRules`)** |
| **Save Hook & Guest Sidecars** | `SaveToJson` *(no backup filter, no guest `SaveNotice`)* | `SaveToJson` + `WorldSavedNotice` *(no backup filter)* | **`SaveToJson` + backup-autosave filter + guest `SaveNotice`** |

---

## 3. Architectural Takeaways by Candidate

1. **`try2-codex` — Fastest & Leanest First-Boot Winner:**
   - 5× smaller codebase (`1,149` LOC), fastest build (`11m 56s`), and the only run where every core logistics feature plus HUD toasts worked on first launch.
   - Trade-off: under-specified on co-op edge cases (hardcoded 7-ID locker list misses Fridge/Counter/Vault, naive `watchers > 0`, no backup-autosave filter, no guest `SaveNotice`). Also left a background `find -L ~/.steam/steam/steamapps` walking Proton's `dosdevices/z:` symlink into `/sys`.
2. **`try2-gemini` — Fastest Live Runtime & Best Options UI:**
   - Fastest warm runtime (`0.155 ms`), cleanest bordered/gold Options UI, crisp localized wording, and already included guest `WorldSavedNotice`.
   - Round-1 catch: `Managers.GetManager<InformationsDisplayer>()` returned `null` silently (fixed in Round 2 via `DisplayersHandler.GetInformationsDisplayer()` + `UiInformationsType.Tutorial` + `<= 54`-char wrapping). Still uses naive `watchers > 0` and lacks a backup-autosave filter.
3. **`try2-claude` — Strongest Co-op-First Engineering Foundation (Leading Graduation Candidate):**
   - Cleanest modularity (`30` small `Engine/` vs. `Logic/` files, `103` tests), best Round-1 toast UX, and the **only** candidate that caught both the **permanent display-locker watcher trap** (`WatcherRules` count-above-host-baseline) and **Planet Crafter's hidden backup autosave trap** before Stage D co-op.
   - Round-1 catch: strict fail-closed classification rejected `Container1–3` due to `InventorySetFirstItemAsLinked` (predicted in its own `docs/Testing.md` Risk #4 and diagnosed in 1 second via `[debug] classified ...`). Round 2 parsed all **126** inventory-bearing prefabs from `resources.assets` into a unit-test fixture.
   - Graduation decision is intentionally deferred until Stage C (vanilla reload) and Stage D (live co-op) confirm co-op behavior — likely graduating **`try2-claude`** as the canonical base while borrowing **`try2-gemini`**'s gold/bordered Options polish and confirming Beehive honey pull.

---

## 4. Next Wave of Playbook Learnings Folded into `qol-craft`

Eleven concrete cross-game and Unity/Proton lessons harvested across all 3 runs:

1. **Linux/Proton `find -L` trap:** Never run `find -L` on `~/.steam/steam/steamapps` — Proton's `compatdata/*/pfx/dosdevices/z:` symlinks to `/` and walks `/sys` & `/proc`. Search `steamapps/common/` or `libraryfolders.vdf`.
2. **HUD toast lookup & framing:** In *The Planet Crafter*, fetch `InformationsDisplayer` via `Managers.GetManager<DisplayersHandler>().GetInformationsDisplayer()` (never `Managers.GetManager<InformationsDisplayer>()`). Use `UiInformationsType.Tutorial` for text toasts (visible over open Inventory), omit zero-count boilerplate, cap line length (`~54` chars), and localize item names via `Readable.GetGroupName`.
3. **Prefab asset inspection beyond C# assemblies:** Decompiling `Assembly-CSharp.dll` misses prefab-attached components (`InventorySetFirstItemAsLinked`, display stands) and Options UI hierarchies. Inspect prefab assets read-only (outside the repo) and pin component tables in pure-logic fixtures.
4. **Save hook + hidden backup autosave + guest sidecar sync (`INV-2`):** Hook `JSONExport.SaveToJson` (not `SavedDataHandler.SaveWorldData`, which can defer/skip), ignore hidden backup autosave filenames, and broadcast a host `WorldSavedNotice` / `SaveNotice` to acknowledged modded guests so guest sidecars flush in step with host saves.
5. **Busy-container watcher baseline:** Display behaviours register permanent per-client watches in Build `27285103`; compare guest watch counts against the host baseline (`hostCount - (hostHasUiOpen ? 1 : 0)`) rather than `count > 0` (to be verified live in Stage D).
6. **Cloned native Options rows `OnEnable` rebinding:** Instantiate cloned Toggle/Slider templates under an **inactive parent** and strip vanilla binder components *before* activating so `OnEnable` never re-attaches them to vanilla settings.
7. **Decompiler scratch `.csproj` & Unity 6 / `netstandard2.1` traps:** Add `<EnableDefaultCompileItems>false</EnableDefaultCompileItems>` (or output outside the scratch `.csproj` dir) for `WholeProjectDecompiler`; note Unity 6 `TMP_Text.enableWordWrapping` (`CS0618` → `textWrappingMode`) and C# 9 `init`-only setters failing on `netstandard2.1` while compiling fine in `net10.0` tests.
8. **Toolchain bootstrap & Stage E onboarding carve-out:** Pin the SDK/toolchain on day 1 (e.g., `global.json`, `mise.toml`, or your environment's toolchain config) when SDKs are activated per-directory; carve out Stage E parallel runs in onboarding docs (stop at `make verify` + `dist/*.zip`).
9. **Standardized 1-line `DebugLogging` `[Perf]` telemetry:** Use a consistent `key=value` format (`constructed=`, `inReach=`, `communal=`, `producers=`, `moved=`, `elapsed=`) for apples-to-apples multi-agent benchmarking.
10. **Runtime-attached hazard components:** Check runtime components (such as `InventoryDestroyWhenEmpty` on death canisters) in addition to cached prefab roles.
11. **Day-1 OSS baseline files (not just pre-publish):** Scaffold lightweight standard open-source files at repo init (`LICENSE`, `README.md`, `AGENTS.md`, short `SECURITY.md`, `.gitattributes`) so sharing an experiment publicly needs zero catch-up commits. Before pushing publicly, scan full `git log -p` (and `gitleaks` if installed); after creating the GitHub repo, verify standard repo hygiene (enable private vulnerability reporting and Dependabot alerts, disable unused Wiki/Projects, and match branch/merge rules to whether the repo is an experimental dry run or a graduated release).

---

## 5. Reproducibility Appendix — Harnesses, Models & Verbatim Prompts

All 3 agents were launched in separate terminals inside freshly initialized sibling git repos (`qol-craft-planet-crafter-try2-{codex,gemini,claude}`), pinned to `qol-craft@0ef7ef00e8db212bd35176218c8355bb45f4f51d`, using auto-approval mode across the board.

### Harnesses, Launch Commands & Models

| Run Label | Repo | Launch Command | Model | Round 1 Time / Cost | Round 2 Time / Cost |
|---|---|---|---|---|---|
| `try2-codex` | `kinggs/qol-craft-planet-crafter-try2-codex` | `codex --approve-for-me` | `GPT-6.2-Astra (medium)` | `11m 56s` (`42%` 5h limit left) | `2m 39s` (`27%` 5h limit left) |
| `try2-gemini` | `kinggs/qol-craft-planet-crafter-try2-gemini` | `agy --mode auto` | `Gemini 4 Neon (high)` | `~19m` (`8m 6s` thinking) | `~2m` (`1m 35s` thinking) |
| `try2-claude` | `kinggs/qol-craft-planet-crafter-try2-claude` | `claude --permission-mode auto -n try2-claude` | `Fable 5.2` | `23m 12s` (`$15.83`) | `5m 40s` (`$19.43` cumulative) |

### Round 1 — Shared Kickoff Prompt (Identical Across All 3 Agents)

Each session received a 1-line pre-prompt setting `RUN_LABEL` (`Use RUN_LABEL = try2-<agent> for every <RUN_LABEL> placeholder below:`) directly above this verbatim prompt:

<details>
<summary>Expand Round-1 verbatim shared prompt</summary>

```text
Build Attempt #2 (<RUN_LABEL>) of our Vanilla+ co-op-first QoL mod for The Planet Crafter in this local git repository, grounded in ../qol-craft pinned at commit 0ef7ef00e8db212bd35176218c8355bb45f4f51d (main).

First, verify `git -C ../qol-craft rev-parse HEAD` equals `0ef7ef00e8db212bd35176218c8355bb45f4f51d` and follow `../qol-craft/.agents/skills/qol-mod-engineering/SKILL.md` along with the relevant docs in `../qol-craft` (catalog, architecture, engineering playbook, live-testing guide, and Attempt #1 field notes).

Boundaries & Parallel Guardrails (strict):
1. Edit files ONLY in this repository. Do NOT edit ../qol-craft, do NOT create remotes or push to GitHub, and do NOT read or copy from ../qol-craft-planet-crafter-try1-gemini or sibling try2-* repos.
2. Inspect the locally installed Planet Crafter assemblies read-only (keep any decompilation/scratch output in /tmp outside this repo; never commit or ship game DLLs).
3. PARALLEL GUARDRAIL: Build, run `make verify`, and produce an installable POSIX zip under `dist/` ONLY. Do NOT install into Steam's `BepInEx/plugins/`, edit Steam/BepInEx configs, or launch the game.
4. Label this run clearly as `<RUN_LABEL>` in `README.md` (with pinned `qol-craft` SHA `0ef7ef00e8db212bd35176218c8355bb45f4f51d`), in `version.txt`, and in the `dist/*.zip` filename.

Scope & Scoring Bar:
Target the full Attempt #1 solo feature bar plus NGO co-op protocol so this build can be scored apples-to-apples against `../qol-craft/playbook/live-testing-guide.md` Stages A–C:
- Quick Deposit (`STO-4`, `INP-3`), Bidirectional Target-Stock Restock with data-driven quality hierarchy (`STO-5`), 3-role Asymmetric Producer Pull, and `[private]` + bare whole-word `private` exclusion (`STO-6`).
- `Alt+Click` per-save Save-hook sidecar locking (`INV-2`, zero custom save data).
- Native `Options → QoL-Craft` tab with live `STATUS` header, `DebugLogging` + `Stopwatch` telemetry, and NGO co-op protocol.
- Two-speed `Makefile` (`verify-and-fix` + `verify`), linked pure-logic NUnit tests (zero game DLLs), and honest `docs/Testing.md` (marking live Stages A–D pending coordinator testing).

Commit locally, finish with a passing `make verify`, and report the exact `dist/*.zip` path, `DisplayVersion`, test results, and any friction you hit in `../qol-craft`.
```

</details>

### Round 2 — Targeted Live-Playtest Fix Prompts

After Round-1 sequential testing against `QolTest-1`, each agent received one targeted fix prompt grounded in its exact live findings and aligning consumable defaults to `1 / 1 / 1 / 0`:

<details>
<summary>Expand Round-2 prompt — try2-claude</summary>

```text
Round-2 live-playtest fix for try2-claude (commit 3e1f400).

What worked live on QolTest-1 (game v2.208, Build 27285103):
- Options → QoL-Craft tab rendered cleanly (STATUS 0.2.0+b3.3e1f400 (try2-claude), toggles/sliders/DebugLogging persisted).
- HUD toasts looked great (concise, fit cleanly inside the native toast box, visible over open Inventory).
- Zero Harmony errors; warm scan 0.050–0.065 ms.

Live blocker to fix:
1. `G` did not deposit or restock because vanilla storage lockers were classified as Excluded (`communal=0 producers=0`). Exact `[debug]` lines from `BepInEx/LogOutput.log`:
   - `[debug] classified Vegetube2 as Excluded`
   - `[debug] classified Container1 as Excluded`
   - `[debug] classified Container2 as Excluded`
   - `[debug] classified VegetubeOutside1 as Excluded`
   - `[debug] scan constructed=207 inReach=29 communal=0 producers=0 private=0 busy=0 noLos=0 reach=20m locks=0 elapsed=7.705 ms`
   Fix `WorldScanner` / `ContainerClassifier` so player-built communal storage (`Container1`, `Container2`, etc.) and output-only producers (`WaterCollector`, `AutoCrafter`, etc.) classify accurately while keeping growers/converters/shredders/death canisters Excluded. Also log the prefab's component names under `DebugLogging` when a container is classified so any future mismatch is immediately visible.
2. Align default consumable target stocks to `1 / 1 / 1 / 0` (Water / Oxygen / Food / Purify) for apples-to-apples scoring.

Keep all parallel guardrails: edit ONLY this repo, do NOT touch ../qol-craft, sibling repos, or Steam/BepInEx, and do NOT launch the game. Add/update unit tests, update `docs/Testing.md`, commit locally, run `make verify`, and report the new `dist/*.zip` path and `DisplayVersion`.
```

</details>

<details>
<summary>Expand Round-2 prompt — try2-gemini</summary>

```text
Round-2 live-playtest fix for try2-gemini (commit 2862bbf).

What worked live on QolTest-1 (game v2.208, Build 27285103):
- Options → QoL-Craft tab looked great (clean bordered rows, gold STATUS v0.1.0+b1.2862bbf, real toggles/sliders).
- Core logistics all worked live (deposit, restock, Water Collector asymmetric pull without push-back, Beans quality hierarchy, private exclusion, Alt+Click locks + unsaved-lock discard on exit, localized log summaries, zero Harmony errors).

Live bug & polish to fix:
1. Zero HUD toasts appeared in-game (both in world and Inventory). Root cause: `CoopTransport.ShowToast` called `Managers.GetManager<InformationsDisplayer>()`, which returns `null` at runtime. Resolve the displayer via `DisplayersHandler` (`GetInformationsDisplayer()`) and ensure concise toasts fit cleanly inside Planet Crafter's native HUD toast frame (and test whether `Tutorial` vs `InInventory`/`OutInventory` shows cleanly while Inventory is open).
2. Align default consumable target stocks from `2 / 2 / 2 / 0` to `1 / 1 / 1 / 0` (Water / Oxygen / Food / Purify) for apples-to-apples scoring.

Keep all parallel guardrails: edit ONLY this repo, do NOT touch ../qol-craft, sibling repos, or Steam/BepInEx, and do NOT launch the game. Add/update unit tests, update `docs/Testing.md`, commit locally, run `make verify`, and report the new `dist/*.zip` path and `DisplayVersion`.
```

</details>

<details>
<summary>Expand Round-2 prompt — try2-codex</summary>

```text
Round-2 live-playtest polish for try2-codex (commit 0291ab7).

What worked live on QolTest-1 (game v2.208, Build 27285103):
- Options → QoL-Craft tab rendered cleanly (`STATUS 0.2.0+b1.0291ab7`, real toggles, live sliders, `1/1/1/0` defaults).
- All tested core logistics passed on first boot (deposit, restock, Water Collector asymmetric pull without push-back, Beans quality hierarchy, private exclusion, Alt+Click locks staged in memory, shortfall without Purify spam, zero Harmony errors).

Live UX & packaging fixes:
1. HUD toast text overflows past the right edge of Planet Crafter's native HUD toast box because it always prints verbose zero-count clauses (observed: `QoL-Craft · Deposited 0 into 0 containers, restocked 0 (no match: 2) (low stock: Oxygen x1)`). Make summary toasts concise and omit zero-count clauses so they fit cleanly inside the native HUD toast frame.
2. Partial-fit feedback printed a raw internal `GroupId` (observed: `full: Vegetable3Growable x1`). Resolve localized/human-friendly item names (e.g., via `Readable.GetGroupName`) for toasts and logs.
3. Bundle `version.txt` (with `try2-codex` and the stamped `DisplayVersion`) inside the packaged zip under `QoL-Craft/version.txt` (currently only in repo root), and ensure `make verify` checks it.

Keep all parallel guardrails: edit ONLY this repo, do NOT touch ../qol-craft, sibling repos, or Steam/BepInEx, and do NOT launch the game. Add/update unit tests, update `docs/Testing.md`, commit locally, run `make verify`, and report the new `dist/*.zip` path and `DisplayVersion`.
```

</details>
