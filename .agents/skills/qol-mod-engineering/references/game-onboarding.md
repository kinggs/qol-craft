# Onboarding a New Game Mod Repo

Use this sequence when starting a fresh `qol-craft-<game>` mod repository for a new game.

## 0. Verify the Destination Repository

1. **Confirm you are NOT inside `qol-craft`.** If the current working directory is the `qol-craft` knowledge-base repo, stop immediately before creating any files and instruct the user to create and open a dedicated `qol-craft-<game>` git repository outside `qol-craft`.
2. **Use the isolated naming convention.** Greenfield mods use `qol-craft-<game>` (for example, `qol-craft-planet-crafter`) so they do not collide with existing `<game>-qol` mods. Upstream forks keep their upstream name.
3. **Work locally first.** Ensure the destination directory is initialized as a local git repository (`git init` if needed). Do not create a GitHub repo or push to a remote until the user asks to publish to their own account.

## Choose the first playable action

Read the destination repo's instructions and the [shared roadmap](../../../../README.md). Use the recorded milestone if one exists. Otherwise identify one recurring chore, check the game's existing controls and mods, and choose one rule-preserving improvement from the [catalog](../../../../catalog/qol-catalog.md). If the choice hinges on play style, ask a short question with a recommended default. Discover the loader, installed build and available tools locally.

Write down one player action, its visible result and the vanilla rule it must preserve. For Quick Deposit, pressing the key with ten eligible units and room for seven should move seven, explain the remaining three and leave protected slots untouched.

## 1. Audit Before Scaffolding
1. **Verify engine, runtime & loader:** Mono vs. IL2CPP vs. JVM/Lua; active mod loader(s) and language/framework ceiling; Proton/Linux compatibility for co-op testing.
2. **Audit vanilla QoL & existing mods:** Check what vanilla already does well and where real co-op pain remains (don't rebuild solved vanilla mechanics). Record reference mods and their exact licenses in `docs/Research.md` without copying restricted code/assets.
3. **Inspect installed game assemblies/scripts locally:**
   - Locate inventory, container, crafting, building, input, UI, and network message classes.
   - Answer early: *How does vanilla sync a container change? Who owns a container when open vs. closed? Does the game have a native mod-message API or lock/mutex?*
   - Keep decompiled output outside the repo (e.g., `%TEMP%/<game>-inspect`).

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
