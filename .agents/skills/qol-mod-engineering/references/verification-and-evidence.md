# Verification Levels & Evidence Discipline

Adapted from Rolf Wessels' `upgrade-planner` verification model and extended for two-machine co-op testing.

## 1. Never Overstate What a Check Proves

When reporting work or updating `docs/Testing.md`, classify every claim accurately:

| Level | Command / Method | Proves | Does *Not* Prove |
|---|---|---|---|
| **Build** | `dotnet build` / `gradle build` | Referenced signatures & language ceiling (e.g., C# 7.3) compile. | Runtime loading, Harmony attach, UI, multiplayer. |
| **Pure Tests** | `dotnet test` / `JUnit` (linked source files, zero game DLLs) | Deterministic rules: deposit matching, consumption order, slot protection, settle clocks, echo-gate states, packet round-trips. | Engine lifecycle order, UI clipping, real transport. |
| **Static Inspection** | `ilspycmd` / reflection / IL check | Target methods, fields, and transpiler call sites exist in the inspected build. | Runtime execution or native side effects. |
| **Headless Boot** | `-batchmode -nographics` + log check | Loader injection, Harmony attach, and config generation succeed. | Interactive GUI scene transitions (`BootScene` → `Intro`), UI template cloning, or Unity frame-1 `Start()` lifecycle. |
| **Interactive GUI Solo / Host Smoke** | Launch game interactively + inspect log & UI | Real rendering, scene transitions, UI cloning, input delivery, host/solo behavior, save/reload. | Guest latency, packet races, cross-OS/Proton parity. |
| **Live Co-op Matrix** | Record builds, roles and logs from each participant. | Observed behavior of the exercised scenarios. A contention claim requires a host plus two guests racing for the last item or slot. | Other peer configurations or failure modes. |

## 2. Pure-Logic Test Design Rules

- Link the **actual production source files** into the test project rather than copying logic or mocking engine singletons.
- For asynchronous transfers, drive the production planner and request state machine with a fake clock and scripted host/two-guest queue. Preserve per-stream FIFO where guaranteed. Race for the last stock or slot, delay a committed reply past timeout and retry, then disconnect after commit and reconnect. Check total units and one effect per committed ID.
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
  - Exercise close and immediate reopen, late join and save/reload. Compare actual chest and backpack contents on each peer.
  - Race two guests for the last stock or slot and verify balances and effects on all three peers. Disconnect after commit and check the recovered balances after reconnect.
- **Explicit Verification Status:** Date, build version, confirmed items, and items still unverified.
- **Live Playtest & Parallel Evaluation Script:** Follow [`playbook/live-testing-guide.md`](../../../../playbook/live-testing-guide.md) (Stages 0 + A–E, including sidecar quit-without-saving rollback and isolated multi-agent zip testing).
