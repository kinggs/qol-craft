# Onboarding a New Game Mod Repo

Use this sequence when starting a fresh `qol-craft-<game>` mod repository for a new game.

## 0. Verify the Destination Repository

1. **Confirm you are NOT inside `qol-craft`.** If the current working directory is the `qol-craft` knowledge-base repo, stop immediately before creating any files and instruct the user to create and open a dedicated `qol-craft-<game>` git repository outside `qol-craft`.
2. **Use the isolated naming convention.** Greenfield mods use `qol-craft-<game>` (for example, `qol-craft-planet-crafter`) so they do not collide with existing `<game>-qol` mods. Upstream forks keep their upstream name.
3. **Work locally first.** Ensure the destination directory is initialized as a local git repository (`git init` if needed). Do not create a GitHub repo or push to a remote until the user asks to publish — and before any first public push, run the Pre-Publish OSS Gate (`gitleaks` / `git log -p` path & secret scan + `LICENSE`, `SECURITY.md`, `.gitattributes`, `AGENTS.md` profile audit; see [`playbook/engineering-playbook.md`](../../../../playbook/engineering-playbook.md)).

## Choose the first playable action

Read the destination repo's instructions and the [shared roadmap](../../../../README.md). Use the recorded milestone if one exists. Otherwise identify one recurring chore, check the game's existing controls and mods, and choose one rule-preserving improvement from the [catalog](../../../../catalog/qol-catalog.md). If the choice hinges on play style, ask a short question with a recommended default. Discover the loader, installed build and available tools locally.

Write down one player action, its visible result and the vanilla rule it must preserve. For Quick Deposit, pressing the key with ten eligible units and room for seven should move seven, explain the remaining three and leave protected slots untouched.

## 1. Audit Before Scaffolding
1. **Verify engine, runtime & loader:** Mono vs. IL2CPP vs. JVM/Lua; active mod loader(s) and language/framework ceiling; Proton/Linux compatibility and known loader quirks (e.g., Unity 6 + BepInEx 5 requires `HideManagerGameObject = true` — automate it in install scripts).
2. **Audit vanilla QoL & existing mods:** Check what vanilla already does well (including vanilla base-automation reach/LOS scale) and where real co-op pain remains. Cross-check [`catalog/reference-implementations.md`](../../../../catalog/reference-implementations.md) and record reference mods with exact licenses in `docs/Research.md` without copying restricted code/assets.
3. **Inspect installed game assemblies/scripts locally:**
   - Inspect the 6 core class families upfront: inventory/containers, player/input backend (legacy vs. Unity New Input System), UI/Options screens, network/RPC transport, machines/producers (separate `Excluded` shredder/seed/input hazards from `CommunalStorage` and `ProducerOutput`), and save format.
   - Answer early: *How does vanilla sync a container change? Who owns a container when open vs. closed? Does the game have a native mod-message API or lock/mutex?*
   - Keep decompiled output outside the repo (e.g., `%TEMP%/<game>-inspect` or `/tmp/<game>-inspect`).

## Day-1 Milestone 1 Non-Negotiables
Include these from commit #1 so Milestone 1 avoids preventable rework (full recipes live in [`playbook/engineering-playbook.md`](../../../../playbook/engineering-playbook.md)):
- [ ] Auto-stamped build version (`b<N>.<sha>`) exchanged in co-op handshake
- [ ] Live `STATUS` header (version + sync state) inside a native **Options → QoL-Craft** tab when feasible
- [ ] Opt-in `DebugLogging` + `Stopwatch` hot-path telemetry (plus concise 1-line host/guest outcomes)
- [ ] Two-speed `Makefile` (`verify-and-fix` after edits; `verify` with `Release -warnaserror` & POSIX zip check before done)
- [ ] Dedicated test-save backup & clone (updating any internal display-name field) before first live launch
- [ ] Engine/loader quirk & input-backend check (e.g., Unity 6 `HideManagerGameObject = true` in install script)
- [ ] Explicit safe-UI allowlist (world + Inventory + Container) + focused text-input guard
- [ ] Reference & license audit logged in `docs/Research.md` against [`catalog/reference-implementations.md`](../../../../catalog/reference-implementations.md)

## 2. Minimal Repo Skeleton
In the dedicated `qol-craft-<game>` repo, pin one onboarding link to the shared skill at a full commit and keep game-specific instructions local.
- `src/` — Mod code, split cleanly between pure logic and thin engine/Harmony/loader integration.
- `tests/` — Independent pure-logic test project linking production pure-C#/Java files with zero game DLLs.
- `docs/` — Product scope/brief, `Development.md` (build/override/install/log paths), `Testing.md` (checklist + explicit verification status), and `Research.md` (reference mods + license notes).
- `scripts/` — Local install script (`Install-Mod.ps1`) + rolling co-op dev publisher (e.g., GitHub prerelease `dev-latest` for quick Windows ↔ Linux/Proton updates).
- `.agents/skills/<game>-mod-development/` — Repo-local skill recording **only verified, non-obvious, build-stamped quirks** for that specific game (never duplicating versions, test counts, or code snippets).

## 3. First Milestone Sequence (Rolf's Incremental Discipline)
1. **Bootstrap:** Minimal mod that loads, logs its version + game build, and installs cleanly via script.
2. **Prove one native path:** For shared storage, identify who owns the backpack and locker on the installed build. Trace both mutations and what the guest sees if the reply is lost. Follow the [authority checklist](architecture-checklist.md) before enabling guest transfers.
3. **Prove co-op sync early:** Validate the two-machine co-op loop (handshake/native snapshot sync/logs on both machines) *before* scaling to 10 features.
4. **Expand from [`catalog/qol-catalog.md`](../../../../catalog/qol-catalog.md):** Add only features that solve real friction in that specific game, keeping Tier 1 (Vanilla+) strictly separated from any optional Tier 2 (Comfort).

For the first delivery, build the installable package, inspect its contents, and exercise the chosen action from that package on an available game installation. Record the input, observed result and build alongside the exact install, trigger and removal instructions. Keep the first delivery to that feature.

If the game, loader or peers are unavailable, finish the independent work that can run locally, including linked planner tests where applicable. Identify the missing prerequisite, the exact remaining playtest and its expected result. Record that scenario as pending in the game repo so the next session can resume there.
