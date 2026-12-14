---
name: qol-mod-engineering
description: "Design, implement, audit, and verify Vanilla+ co-op-first QoL game mods across Unity/C# and other engines: feature scoping, pure-logic test separation, assembly inspection, multiplayer authority & messaging patterns, and honest verification checklists."
---

# QoL Mod Engineering

Use this skill when designing, auditing, or building a QoL mod grounded in the `qol-craft` knowledge base. Keep game-specific build findings in the target mod's own repo-local skill; use this skill for durable cross-game architecture and engineering discipline.

## Workflow

1. **Verify the destination repository first.**
   - Confirm the session is opened inside a dedicated local git repository for the target game (conventionally `qol-craft-<game>`, outside `qol-craft`).
   - Use `qol-craft` for cross-game audits, catalog and playbook work. Make game-specific changes in a dedicated mod session.
   - Verify which git and publishing methods are available before planning a handoff. Record the mod branch, commit and pinned `qol-craft` baseline.
2. **Classify scope first (Two-Tier Boundary).**
   - Check [`catalog/qol-catalog.md`](../../../catalog/qol-catalog.md).
   - Keep **Tier 1 (Vanilla+ Core)** strictly rule-preserving (zero balance/cost/speed/save-format changes).
   - Wall off any **Tier 2 (Comfort / Relaxed)** feature behind explicit opt-in settings, off by default.
3. **Inspect the real game runtime before writing code.**
   - Follow [`references/game-onboarding.md`](references/game-onboarding.md).
   - Decompile/inspect actual installed assemblies or scripts (keep inspection artifacts outside the repo). Record the exact game build ID.
   - Trace the full vanilla lifecycle: input/UI check → state mutation → network broadcast → cleanup → save/reload.
4. **Choose the lightest safe multiplayer architecture.**
   - Follow [`references/architecture-checklist.md`](references/architecture-checklist.md) and [`architecture/multiplayer-patterns.md`](../../../architecture/multiplayer-patterns.md).
   - Trace both sides of a native inventory transfer. Where ownership is split, require reservations, replay-safe operation IDs and reconnect recovery before enabling guest transfers. Require full payment before a Tier 1 build or refuel takes effect.
   - Verify native snapshot ordering across close and reopen. Keep custom messages opt-in and verify vanilla-peer coexistence in a mixed session.
5. **Separate pure logic from engine integration.**
   - Place deterministic planners, matchers, cost solvers, input/echo state machines, settle-window clocks, and binary serializers in plain source files with zero engine imports.
   - Link those exact source files into an independent test project (`dotnet test` / `JUnit`) that runs in milliseconds without game binaries.
6. **Match verification to the claim.**
   - Follow [`references/verification-and-evidence.md`](references/verification-and-evidence.md).
   - Record the build, roles and scenarios exercised. A contention-safety claim requires a live host plus two guests competing for the last item or slot.

## Non-Negotiable Invariants

- **Repository boundary:** Never scaffold or write game-specific mod code inside `qol-craft`. Build in a dedicated local `qol-craft-<game>` git repository and publish to a remote only when the author asks.
- **Save safety:** Never write custom serialized data into game saves unless explicitly designed and versioned; removing the mod should leave worlds loadable in vanilla.
- **Container contention safety:** Never mutate containers currently open by another peer or within a remote-close settle window. Batch multi-action snapshots.
- **Cross-feature guard rails:** Guard automated inventory changes (Quick Deposit, bulk removals) against re-entering other hooks (auto-refill, sort).
- **Minimal UI & input hygiene:** Reuse native fonts/sprites/settings screens; prototype complex layouts in HTML before engine UI work; never leak UI text input into game shortcuts.
- **Reference & license hygiene:** Public source ≠ open source. Check exact repo/file licenses before reusing reference mod code or assets; keep game DLLs out of git and release packages.
- **Upstream PR etiquette:** When contributing to an external mod repo, match the maintainer's conventions and keep PRs tightly scoped; bank broader specs and meta-tooling in `qol-craft`.

## Load References as Needed

- [Multiplayer & authority decision checklist](references/architecture-checklist.md)
- [Verification levels, pure-logic tests & co-op checklists](references/verification-and-evidence.md)
- [New-game onboarding & assembly inspection protocol](references/game-onboarding.md)

## Existing mod integrations

- Start with the [engineering playbook](../../../playbook/engineering-playbook.md) and [live-testing guide](../../../playbook/live-testing-guide.md). Run the existing verification gate before edits and distinguish source checks, offline patch-target checks, interactive smoke and live co-op evidence.
- For Unity/Harmony, verify exact signatures against the installed build where the game repo supports offline checks. At startup confirm patches attach, and exercise representative hooks after a scene transition. Match the package, runtime banner and handshake stamps before co-op.
- Confirm fresh config, native Options visibility, contextual input, cancellation and recovery before releases. Use the [roadmap](../../../ROADMAP.md) for current integration order and release gates.
