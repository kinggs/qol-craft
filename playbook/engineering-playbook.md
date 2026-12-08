# Cross-Game Mod Engineering Playbook

This playbook synthesizes two real sources:
1. **Rolf Wessels' [`upgrade-planner`](https://github.com/rolfwessels/upgrade-planner)** (*Oxygen Not Included*) — the benchmark for testable, agent-friendly, singleplayer C#/Unity mod craft.
2. **Our live co-op work on [`kinggs/raft-qol`](https://github.com/kinggs/raft-qol)** (*Raft*) — Windows host ↔ Arch Linux/Proton guest multiplayer engineering, dual-loader constraints, and upstream PR boundaries.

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

---

## 3. Match Verification to the Claim

Borrowing Rolf's epistemic discipline verbatim: **never confuse a green build or green unit test with in-game proof.**

| Check Performed | What It Actually Proves |
|---|---|
| `dotnet build` / `gradle build` | Referenced API signatures and language ceiling compile cleanly. |
| `dotnet test` / `JUnit` (pure logic) | Deterministic rules, item conservation, edge cases, and protocol framing. |
| Reflection / IL inspection | Patch target methods and transpiler call sites exist in the inspected game build. |
| Single-machine smoke + log check | Mod loads cleanly, patches attach without errors, solo/host happy path works. |
| Live two-machine co-op checklist | Real RTT, packet ordering, echo timing, vanilla-peer coexistence, cross-OS/Proton parity. |

Every game mod repo should carry a concise `docs/Testing.md` with an explicit **Verification status** section stating *which mod version, game build, and scenarios were confirmed vs. still untested*.

---

## 4. UI, Input & License Hygiene

- **Prototype non-trivial UI in plain HTML first:** As Rolf proved with `docs/ui-options.html`, comparing layout options in a browser takes minutes and saves hours of painful Unity `LayoutGroup` / `RectTransform` thrashing.
- **Guard the UI/world input boundary:** UI clicks dragged into the world must not trigger world actions; world drags released over UI must cancel cleanly; avoid text-search fields unless game shortcut suppression is verified in-game.
- **Check licenses before reusing code or assets:** "Public on GitHub" ≠ open source ("source-available" licenses often forbid redistributing compiled binaries derived from helper libraries). Document reference mods studied in `docs/Research.md`, separate inspiration from copied code, and verify file-specific notices.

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
3. **One-command rolling dev publish (lives inside each `qol-craft-<game>` repo):** Build locally (staging outside the live plugins folder if the game is currently open so Windows file locks don't fail the build), stamp `version.txt`, zip the plugin folder **using explicit POSIX forward-slash (`/`) zip entry paths** (Windows `Compress-Archive` / `CreateFromDirectory` can emit `\` separators that make Linux `unzip` warn and exit `1`, breaking `&&` chains), and clobber-upload to a rolling GitHub prerelease tag (`dev-latest`) via `gh release upload --clobber`.
4. **One-command partner pull:** The Linux/Proton co-op machine pulls the rolling `dev-latest` zip straight into `BepInEx/plugins/` and prints `version.txt` so both machines verify build parity before launching.
5. **Always inspect both logs:** Check `BepInEx/LogOutput.log` (or `Player.log`) on *both* host and guest after every co-op test pass.

---

## 6. Repo-Local Agent Skills Without Rot

Follow `upgrade-planner`'s split:
- **Product scope, feature matrix, and acceptance checklists** live in `docs/`.
- **Verified, non-obvious engine integration lessons** live in `.agents/skills/<game>-mod-development/SKILL.md` + focused `references/` docs.
- **Never duplicate volatile info** (current version numbers, test counts, full source listings, or a second starter project) inside the skill — point to the live files instead.

---

## 7. Upstream Contribution Boundary

When improving someone else's mod (like `red-socket/raft-qol`):
- Respect the maintainer's repo layout, style, and loader constraints.
- Ship tight, reviewable, idiomatic PRs — don't drop a giant test harness or meta-framework into an upstream repo uninvited.
- Bank cross-game patterns, multiplayer tradeoffs, and reusable skills here in `qol-craft`, and apply the full playbook cleanly to our own greenfield mod repos.
