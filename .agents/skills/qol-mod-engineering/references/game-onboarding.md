# Onboarding a New Game Mod Repo

Use this sequence when starting a fresh `qol-craft` mod repository for a new game.

## 1. Audit Before Scaffolding
1. **Verify engine, runtime & loader:** Mono vs. IL2CPP vs. JVM/Lua; active mod loader(s) and language/framework ceiling; Proton/Linux compatibility for co-op testing.
2. **Audit vanilla QoL & existing mods:** Check what vanilla already does well and where real co-op pain remains (don't rebuild solved vanilla mechanics). Record reference mods and their exact licenses in `docs/Research.md` without copying restricted code/assets.
3. **Inspect installed game assemblies/scripts locally:**
   - Locate inventory, container, crafting, building, input, UI, and network message classes.
   - Answer early: *How does vanilla sync a container change? Who owns a container when open vs. closed? Does the game have a native mod-message API or lock/mutex?*
   - Keep decompiled output outside the repo (e.g., `%TEMP%/<game>-inspect`).

## 2. Minimal Repo Skeleton
Create a dedicated game repo. Pin one onboarding link to the shared skill at a full commit and keep game-specific instructions local.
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
