# Cross-Game Mod Engineering Playbook

This playbook synthesizes three real sources:
1. **Rolf Wessels' [`upgrade-planner`](https://github.com/rolfwessels/upgrade-planner)** (*Oxygen Not Included*) — the benchmark for testable, agent-friendly, singleplayer C#/Unity mod craft.
2. **Live co-op work on [`kinggs/raft-qol`](https://github.com/kinggs/raft-qol)** (*Raft*) — Windows host ↔ Arch Linux/Proton guest multiplayer engineering, dual-loader constraints, and upstream PR boundaries.
3. **Greenfield dry runs on *The Planet Crafter*** ([Attempt #1](../field-notes/planet-crafter-try1.md) & [Attempt #2](../field-notes/planet-crafter-try2.md)) — Unity 6 / BepInEx 5 / NGO lessons, prefab asset inspection, native Options tab cloning, HUD toast framing, hot-path optimization, and rework prevention.

---

## 1. Architecture: Keep Pure Logic Untangled from the Game Engine

The highest-leverage habit from `upgrade-planner`: **keep deterministic rules in plain language-native classes with zero engine or game-assembly imports**, and compile those *exact* source files directly into an independent test project.

In C# / .NET (`tests/<Mod>.Tests/<Mod>.Tests.csproj`), link files directly instead of building a heavy abstraction layer or mocking Unity:
```xml
<ItemGroup>
  <Compile Include="../../src/<Mod>/Logic/DepositPlanner.cs" Link="DepositPlanner.cs" />
  <Compile Include="../../src/<Mod>/Logic/CostSolver.cs" Link="CostSolver.cs" />
  <Compile Include="../../src/<Mod>/Logic/SettleWindow.cs" Link="SettleWindow.cs" />
  <Compile Include="../../src/<Mod>/Logic/EchoGate.cs" Link="EchoGate.cs" />
</ItemGroup>
```

**What belongs in pure logic:**
- Inventory matching, strict-match deposit plans returning explicit `{ Deposited, BlockedByFull, Unmatched }` outcomes, partial-stack-first consumption order, hotbar/locked-slot filters.
- Multi-ingredient cost solvers (handling repeated items across cost entries, bulk-craft caps).
- Input guards (pointer capture boundaries, hold-to-repeat timers, echo-gate state machines, no-shortcut sentinels).
- Multiplayer protocol framing (`BinaryWriter`/`BinaryReader` round-trips), settle-window clocks, request-ID timeout/rejection state machines, and host-side parameter clamping.

**What stays thin in engine integration:**
- Harmony patches, Unity MonoBehaviours / UI screens, native transport hooks, and save/world lifecycle bridges.

---

## 2. Inspect Real Installed Assemblies — Never Guess Signatures

- Reference local game DLLs with `Private="false"` (and `ExternallyResolved="true"` where supported). Never commit game DLLs or ship them in release zips.
- Add an MSBuild pre-check target (like `ValidateGameReferences` in `upgrade-planner`) that fails loudly with a helpful override hint (`-p:<Game>Path=...` or env var) if references are missing.
- Inspect installed assemblies directly with `ilspycmd` / ILSpy / reflection **before** writing a Harmony patch. Trace the full lifecycle: caller → mutation → completion → cleanup → network broadcast → save/reload.
- **Record the exact game build ID** alongside every engine-specific finding, and store decompiled output in a temporary directory outside the repository.
- **Assembly publicizers (`BepInEx.AssemblyPublicizer.MSBuild`):** Useful for readability in BepInEx-only mods, but dangerous if a second loader (like Raft's RML) compiles raw source at runtime without publicizing. Prefer public APIs or explicit cached `Reflection` when multi-loader compatibility matters.

### Fast Assembly & Prefab Inspection Recipe (Zero Global Installs)
When `ilspycmd` is not installed, drop a tiny scratch `.csproj` in `/tmp/<game>-inspect` referencing `ICSharpCode.Decompiler` from NuGet (`CSharpDecompiler` / `WholeProjectDecompiler`) to decompile `Assembly-CSharp.dll` cleanly in seconds without installing global tools outside your toolchain manager. Add `<EnableDefaultCompileItems>false</EnableDefaultCompileItems>` to the scratch `.csproj` (or write decompiled `.cs` files outside the scratch project directory) so `dotnet run` does not try to compile the decompiled output.

**Inspect prefab assets beyond C# assemblies:** Decompiling `Assembly-CSharp.dll` alone misses prefab-attached MonoBehaviours (for example, linked-item display behaviours such as `InventorySetFirstItemAsLinked` on lockers) and native Options UI hierarchies. Inspect prefab asset files (such as `resources.assets`) read-only outside the repo and pin the extracted prefab-component table in a pure-logic unit-test fixture. *(Optional dev-only runtime dumpers hooking `LoadStaticData` to export `GroupData` JSON are useful complements for recipe/item tables, but hardcoded script dumpers miss unreferenced prefab components and UI templates — never use them as a replacement for `resources.assets` inspection.)*

Inspect these **6 class families first**:
1. **Inventory & containers:** storage backing lists, stacking rules, native transfer RPCs, open-container watchers.
2. **Player & input backend:** check whether the game uses legacy `UnityEngine.Input` or Unity's New Input System (`Unity.InputSystem` / `Keyboard.current`) exclusively before writing hotkey code.
3. **UI & Options screens:** active-window guards, focused text fields (`TMP_InputField`), HUD toast displayer handlers, and native Settings/Options panel hierarchies for cloning.
4. **Network & RPC transport:** authority model (single server vs. split ownership), native snapshot broadcast calls, and custom message safety for vanilla peers.
5. **Machines & producers:** classify every container-bearing prefab explicitly into `Excluded` (shredders, seed/grower slots, recipe inputs, death crates), `CommunalStorage` (Push+Pull), or `ProducerOutput` (Pull-Only), and check **runtime-attached hazard components** (such as `InventoryDestroyWhenEmpty` on spawned death canisters) in addition to prefab roles.
6. **Save format & display names:** confirm zero-custom-save safety, locate save files for test cloning, and check whether the game writes hidden backup autosaves alongside primary saves.

**Step 0 before first live launch — back up and clone a test save:** Never playtest an unproven mod directly on a main progression save. Copy the save to a dedicated test slot **and update any internal display-name or world-name field** (e.g., `"saveDisplayName"` in Planet Crafter JSON saves, or the internal world name in Raft saves — some games save back to the folder named *inside* the save file rather than the directory it was loaded from, so a folder-renamed copy alone can silently overwrite your original save!).

---

## 3. Match Verification to the Claim

Borrowing Rolf's epistemic discipline verbatim: **never confuse a green build or green unit test with in-game proof.**

| Check Performed | What It Actually Proves |
|---|---|
| `dotnet build` / `gradle build` | Referenced API signatures and language ceiling compile cleanly. |
| `dotnet test` / `JUnit` (pure logic) | Deterministic rules, item conservation, edge cases, and protocol framing. |
| Reflection / IL inspection | Patch target methods and transpiler call sites exist in the inspected game build. |
| Headless / batchmode boot (`-batchmode -nographics`) | Loader injection, Harmony patch attach, and config generation succeed — **not** GUI scene transitions, UI template cloning, or Unity frame-1 `Start()` lifecycle. |
| Interactive GUI solo/host smoke + log check | Real rendering, scene transitions, UI layout/cloning, input delivery, host/solo happy path, and save/reload. |
| Live two-machine co-op checklist | Real RTT, packet ordering, echo timing, vanilla-peer coexistence, cross-OS/Proton parity. |

### Two-Speed Verification Gates (`Makefile`)

Use a deliberate bad-target fixture to demonstrate that the offline patch check can fail and names the failing target. Record the inspected game assembly inputs. Keep a separate record for runtime attachment and for exercising hooks through a menu or world reload.

For release acceptance, keep the exact candidate archive and record its source commit, ZIP and DLL checksums, game build, loader and multiplayer roles. If the binary changes, start a new artifact record and rerun the affected checks. See the [live launch plan](mod-launch-plan.md) for an example across both mods.
Keep a clean `Makefile` (using `set -euo pipefail` in shell recipes) with two distinct gates:
- **After every edit — `make verify-and-fix` (~2s):** fast formatter (`dotnet format`) + linked pure-logic unit tests (`dotnet test`, zero game DLLs).
- **Once before PR or "done" — `make verify` (~3s+):** format check (`--verify-no-changes`) + pure-logic tests + `Release -warnaserror` build + optional **build-time static Harmony patch-target check** (`make patch-targets`, validating every `[HarmonyPatch]` target & parameter signature against local game assemblies before ever launching the game) + POSIX zip entry-path hygiene check.

> **Sticky `.cfg` testing gotcha:** Bumping a BepInEx config default in C# does **not** overwrite an existing `.cfg` file on disk. When changing defaults during iterative testing (e.g., reach `10m` → `20m` or `RequireLineOfSight` → `false`), update or reset the live `.cfg` file before re-testing.

Every game mod repo should carry a concise `docs/Testing.md` with an explicit **Verification status** section stating *which mod version, game build, and scenarios were confirmed vs. still untested*. For interactive playtesting and comparing parallel agent builds cleanly, follow [`playbook/live-testing-guide.md`](live-testing-guide.md).

---

## 4. UI, Input, Performance & License Hygiene

- **Prototype non-trivial UI in plain HTML first:** As Rolf proved with `docs/ui-options.html`, comparing layout options in a browser takes minutes and saves hours of painful Unity `LayoutGroup` / `RectTransform` thrashing.
- **Explicit safe-UI allowlist (not blanket blocking):** Allow base-chore hotkeys like Quick Deposit in normal gameplay **and** while Inventory or Container screens are open (so players watch items vanish from open grids live), paired with a focused text-input guard (`TMP_InputField` / `InputField`) that keeps Chat, Rename, Pause, Options, and modal dialogs blocked. UI clicks dragged into the world must not trigger world actions; world drags released over UI must cancel cleanly.
- **Native Options tab + live `STATUS` header from Milestone 1:** Follow the [`raft-qol`](../field-notes/raft-qol.md) (`fa9f1c1`) and [Planet Crafter](../field-notes/planet-crafter-try1.md) pattern from day one — auto-stamped `b<count>.<sha>`, live `STATUS` header (`BuildMetadata` + `CoopSession` sync state) at the top of a native **Options → QoL-Craft** tab built from cloned Toggle/Slider controls, wrapped in a `ScrollRect` once the tab exceeds ~8 controls, and grouped under clear **visual section headers** (e.g., `STORAGE & RESTOCK`, `CRAFTING & RELOCATION`, `HUD & SAFEGUARDS`, `DIAGNOSTICS`) once the tab grows past ~12 controls so it stays scannable. Standardize user-facing tab/toast branding on **`QoL-Craft`** (repo slugs stay `qol-craft-<game>`).
- **Check licenses before reusing code or assets:** "Public on GitHub" ≠ open source ("source-available" licenses often forbid redistributing compiled binaries derived from helper libraries). Cross-check [`catalog/reference-implementations.md`](../catalog/reference-implementations.md), document reference mods studied in `docs/Research.md`, separate clean-room inspiration from copied code, and verify file-specific notices.

> **Unity 6, UI Cloning, `netstandard2.1` & Proton Pitfalls**
> - **Unity 6 + BepInEx 5 black-screen hang & manager-object destruction:** Set `HideManagerGameObject = true` in `BepInEx/config/BepInEx.cfg` — default `false` can hang Unity 6 GUI launches permanently on `BootScene` → `Intro` while headless `-batchmode -nographics` passes. Automate flipping `false` → `true` in your install scripts. Separately, some Unity games (observed live in *Raft*) destroy BepInEx's default manager `GameObject` on scene transitions, firing `Plugin.OnDestroy()` and silently unpatching everything — host runtime ticks on a dedicated `DontDestroyOnLoad` runner `GameObject` so the mod survives scene cleanup.
> - **`TMP_Dropdown` hidden `Toggle`, slider cloning & `OnEnable` rebinding traps:** Never grab the first `GetComponentInChildren<Toggle>()` inside an `OptionsPanel` — `TMP_Dropdown` embeds a hidden template `Toggle` (turning mod checkboxes into dropdowns). Reject `TMP_Dropdown`/`Dropdown` ancestors, prefer real native option-binder rows, **instantiate cloned Toggle/Slider rows under an inactive parent and strip vanilla binder components *before* activating** (so `OnEnable` never re-attaches them to vanilla settings), strip `UiSliderFloat` helpers, and update both title and numeric value `TMP_Text`s on cloned sliders.
> - **HUD toast lookup, channel & framing:** Verify how the game resolves its HUD toast displayer — do not assume top-level manager lookup succeeds (for example, in *The Planet Crafter*, `Managers.GetManager<InformationsDisplayer>()` returns `null` silently; resolve via `Managers.GetManager<DisplayersHandler>().GetInformationsDisplayer()`). Choose a toast channel that stays visible over open Inventory (e.g., `UiInformationsType.Tutorial`), omit zero-count boilerplate, cap/wrap lines (`~54` chars) so text fits native HUD toast frames, and localize item names via the game's display-name API (e.g., `Readable.GetGroupName`) rather than printing raw internal IDs.
> - **`SetDisplay()`-before-`SetActive(true)` frame-1 `Start()` wipe:** Some inventory UIs configure an inactive slot prefab via `SetDisplay()` and then call `SetActive(true)`, causing Unity to invoke `Start()` on frame 1 and reset native overlay icons. Render custom slot badges/borders as dedicated non-raycast-blocking child GameObjects synced from **both** `SetDisplay` and `Start`.
> - **Unity 6 API deprecations & `netstandard2.1` C# ceiling:** Under `-warnaserror`, Unity 6 deprecates `TMP_Text.enableWordWrapping` (`CS0618` → use `textWrappingMode`). Likewise, C# 9 `init`-only setters compile cleanly in modern linked test targets (`net8+`/`net10.0`) but fail on `netstandard2.1` unless avoided or polyfilled (`IsExternalInit`). Keep shared pure-logic files within the mod target's runtime ceiling.
> - **Startup `HarmonyIntegrityCheck`:** Harmony does not validate every non-`__` patch parameter type against target method signatures on attach, and signature drift across game patches can silently corrupt Unity memory. Run a tiny startup reflection check comparing declared `[HarmonyPatch]` parameter types against `AccessTools.GetDeclaredMethods` so broken patches fail loudly on boot.
> - **Unity destroyed-object fake-null & input-dispatcher leaks:** Never rely on C# `?.` / `??` directly on `UnityEngine.Object` subclasses (destroyed objects look non-null to C#; use an `AsNullable()` helper or explicit `if (obj)`). Beyond focused text inputs, audit dedicated input dispatchers (auto-walk, object rotation, build/inventory hotkeys) so keybinds never fire while Options or hover panels are active.
> - **Local sidecar save-lifecycle sync (`INV-2`, `HUD-5`):** When persisting item locks, recipe pins, or per-world preferences in a local sidecar outside game saves, scope files **per save** and **flush dirty state inside the actual serialization Save hook** (e.g., `JSONExport.SaveToJson`, not higher-level wrappers that may defer or skip), ignoring hidden backup-autosave filenames. **Never** persist mod state by spawning hidden fake `WorldObject`/`Container` records inside vanilla saves. In co-op, broadcast a host `SaveNotice` / `WorldSavedNotice` to acknowledged modded guests so guest sidecars flush in step with host saves while quitting without saving rolls back cleanly.

### Hot-Path Performance & Structured Logging Hygiene
- **Zero per-frame parsing or HUD scans:** Cache parsed hotkeys (`Enum.TryParse`) and invalidate via `ConfigEntry.SettingChanged` rather than parsing inside `Update()`. Likewise, drive HUD counters (`HUD-4`, `HUD-1`) from inventory-change events or dirty flags — never scan inventories or allocate `Dictionary`s every frame in `Update()`.
- **Debounce live config re-apply:** When `ConfigEntry.SettingChanged` (such as a slider drag) triggers live world or UI refreshes, debounce with a short coroutine (~`0.25s`) and cleanly revert to `DefaultValue` when disabled so dragging a slider never thrashes the scene.
- **Struct-only distance pre-cull:** Filter by planet/dimension and squared distance (`(reach + margin)^2`) on plain data structs and skip empty containers before touching Unity `GameObject`, `Collider`, or `Physics.Raycast`.
- **Cache prefab classification + check runtime hazards:** Cache container roles (`Excluded` / `CommunalStorage` / `ProducerOutput`) by stable group hash (`Group.stableHashCode`) instead of repeating `GetComponentInChildren<T>` traversals per container, while still checking **runtime-attached hazard components** (such as `InventoryDestroyWhenEmpty` on death canisters). Under `DebugLogging`, log the prefab's inspected component names on first classification so any mismatch is diagnosed in seconds.
- **Typed open delegates over `MethodInfo.Invoke`:** Bind private engine methods once via `Delegate.CreateDelegate` to eliminate per-call `object[]` allocations and boxing.
- **Index matching containers by item group** in pure planners (`Dictionary<groupHash, List<Container>>`) so planning stays `O(backpack + items)` rather than `O(backpack × containers)` in megabases.
- **Structured logging checklist:** Emit a startup banner (`DisplayVersion`, game version, keybind, active host policy), co-op lifecycle events (handshake sent/retry/ack/timeout, version mismatch warning, peer connect/disconnect), concise 1-line feature outcomes on both host and guest (no per-frame spam), and standardized 1-line `DebugLogging` `[Perf]` telemetry (`constructed=`, `inReach=`, `communal=`, `producers=`, `moved=`, `elapsed=`) with `Stopwatch` elapsed milliseconds for apples-to-apples benchmarking across builds.

---

## 5. Multi-Loader & Dual-OS Co-op Dev Ergonomics

### Dual-Loader Ceilings
If a game ecosystem has more than one mod loader (e.g., Raft's BepInEx 5 + RML runtime Roslyn compiler, or Minecraft's Fabric + NeoForge):
- Identify the lowest common language/runtime ceiling upfront (e.g., RML's Roslyn 2.10 enforces **C# 7.3**, no `unsafe` blocks, and restricted compile-time references).
- Isolate loader entry points, config binding, and logging behind thin shims so feature code compiles identically across loaders.

### Windows Host ↔ Linux/Proton Co-op Dev Loop
Real co-op testing dies if shipping a test build to a second machine takes 10 manual steps:
1. **Linux/Proton BepInEx setup (one-time):** Extract `win_x64` BepInEx into the game's Steam folder and set Steam launch options to:
   ```text
   WINEDLLOVERRIDES="winhttp=n,b" %command%
   ```
2. **Auto-stamp build numbers into the binary (zero manual bumps):** Emit a monotonic commit-count + short SHA (`b<count>.<sha>`) into an `obj/`-generated `AssemblyMetadata` attribute during build (excluded from git and runtime-source loaders, which fall back cleanly to semver). Exchange that exact `DisplayVersion` in the co-op handshake and surface both installed version and live host-match status at the top of the mod's in-game settings tab.
3. **One-command rolling dev publish (lives inside each `qol-craft-<game>` repo):** Build locally (staging outside the live plugins folder if the game is currently open so Windows file locks don't fail the build), stamp `version.txt` (using `git symbolic-ref --short HEAD 2>/dev/null || echo local` so unborn branches before commit #1 don't fail), zip the plugin folder **using explicit POSIX forward-slash (`/`) zip entry paths** (Windows `Compress-Archive` / `CreateFromDirectory` can emit `\` separators that make Linux `unzip` warn and exit `1`, breaking `&&` chains), and clobber-upload to a rolling GitHub prerelease tag (`dev-latest`) via `gh release upload --clobber`.
4. **One-command partner pull:** The Linux/Proton co-op machine pulls the rolling `dev-latest` zip straight into `BepInEx/plugins/` and prints `version.txt` so both machines verify build parity before launching.
5. **Always inspect both logs:** Check `BepInEx/LogOutput.log` (or `Player.log`) on *both* host and guest after every co-op test pass.

---

## 6. Repo-Local Agent Skills Without Rot

Follow `upgrade-planner`'s split:
- **Product scope, feature matrix, and acceptance checklists** live in `docs/`.
- **Verified, non-obvious engine integration lessons** live in `.agents/skills/<game>-mod-development/SKILL.md` + focused `references/` docs.
- **Never duplicate volatile info** (current version numbers, test counts, full source listings, or a second starter project) inside the skill — point to the live files instead.

---

## 7. Day-1 OSS Baseline, Pre-Publish Gate & Upstream Boundary

### Day-1 Baseline & Publishing a `qol-craft-<game>` Repo to Public GitHub
1. **Scaffold standard OSS baseline files on day 1 (not as an afterthought):** Include a lightweight `LICENSE`, `README.md`, `AGENTS.md`, short `SECURITY.md`, `.gitignore`, and `.gitattributes` from the initial commit so sharing an experiment publicly needs zero catch-up commits.
2. **Pre-publish privacy & secret gate (before first public push):** Scan full `git log -p` (and run `gitleaks` if installed) for personal home paths, Steam/machine IDs, credentials, or accidentally committed game binaries, and verify license notes in `docs/Research.md`.
3. **Post-create GitHub repository hygiene (after creating the public remote):** Enable private vulnerability reporting and Dependabot alerts, disable unused Wiki/Projects tabs, and match branch/merge rules to whether the repo is an experimental dry run or a graduated release.

### Upstream Contribution Boundary
When improving someone else's mod (like `red-socket/raft-qol`):
- Respect the maintainer's repo layout, style, and loader constraints.
- Ship tight, reviewable, idiomatic PRs — don't drop a giant test harness or meta-framework into an upstream repo uninvited.
- Bank cross-game patterns, multiplayer tradeoffs, and reusable skills here in `qol-craft`, and apply the full playbook cleanly to our own greenfield mod repos.
