# Verification Levels & Evidence Discipline

Adapted from Rolf Wessels' `upgrade-planner` verification model and extended for two-machine co-op testing.

## 1. Never Overstate What a Check Proves

When reporting work or updating `docs/Testing.md`, classify every claim accurately:

| Level | Command / Method | Proves | Does *Not* Prove |
|---|---|---|---|
| **Build** | `dotnet build` / `gradle build` | Referenced signatures & language ceiling (e.g., C# 7.3) compile. | Runtime loading, Harmony attach, UI, multiplayer. |
| **Pure Tests** | `dotnet test` / `JUnit` (linked source files, zero game DLLs) | Deterministic rules: deposit matching, consumption order, slot protection, settle clocks, echo-gate states, packet round-trips. | Engine lifecycle order, UI clipping, real transport. |
| **Static Inspection** | `ilspycmd` / reflection / IL check | Target methods, fields, and transpiler call sites exist in the inspected build. | Runtime execution or native side effects. |
| **Solo / Host Smoke** | Launch game locally + inspect log | Clean load, zero Harmony exceptions, host/solo behavior, save/reload. | Guest latency, packet races, cross-OS/Proton parity. |
| **Live Co-op Matrix** | Two machines (e.g., Windows host ↔ Arch/Proton guest) + inspect *both* logs | Real RTT, handshake, vanilla-peer coexistence, contention safety. | Scenarios not explicitly executed in that session. |

## 2. Pure-Logic Test Design Rules

- Link the **actual production source files** into the test project rather than copying logic or mocking engine singletons.
- Test real invariants and regressions (e.g., "repeated ingredient across two cost entries never double-counts chest stock", "remote close echo resets settle timer", "stale `requestId` response is ignored after timeout").
- Do not write fake tests that mirror engine calls just to pad coverage.

## 3. Standard Co-op Verification Checklist Template

For every game mod repo's `docs/Testing.md`, track:
- **Build & runtime snapshot:** Mod version, exact game build ID, loader version (host + guest OS/Proton).
- **Handshake & coexistence:**
  - Modded Host + Modded Guest → sync active toast & logs clean on both ends.
  - Modded Host + Vanilla Guest → zero unknown-packet errors/disconnects; guest sees chest updates via native snapshots.
  - Vanilla Host + Modded Guest → guest gets clean fallback toast on host-only features; zero-packet features (e.g., echo-gated hold-to-repeat) still work.
- **Contention & edge cases:**
  - Guest crafts/deposits while host has a chest open (open chest skipped cleanly).
  - Guest crafts/deposits right after host closes a chest (settle window prevents rollback).
  - Rapid bulk craft / rapid consecutive builds / disconnect & rejoin world.
- **Explicit Verification Status:** Date, build version, confirmed items, and items still unverified.
