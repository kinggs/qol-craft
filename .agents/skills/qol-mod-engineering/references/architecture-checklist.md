# Multiplayer & Authority Decision Checklist

Use this quick checklist before implementing any feature that reads or mutates shared world state (chests, stations, vehicles, building blocks). Full ecosystem tradeoffs live in [`architecture/multiplayer-patterns.md`](../../../../architecture/multiplayer-patterns.md).

## 1. Pick the Lightest Safe Pattern

Ask in order:
1. **Can this be pure client UI / read-only telemetry?** (HUD look-at, tooltips, compass, local sort preview) → Keep it client-side; zero custom network traffic.
2. **Can this emit exact vanilla actions gated by vanilla host echoes?** (e.g., `HoldToFill`) → Do that! Works even on unmodded vanilla hosts. Always include a timeout disarm (`~1.5s`).
3. **Does it mutate shared containers where item conservation matters?** (Craft from chests, Quick Deposit, Restock, hand refill from chest) → Use **two-phase host/server-authoritative request/commit** (`requestId`, host validates around sender's position, mutates atomically, broadcasts native snapshots, replies `ok`/accepted map; client applies local half only on `ok`).
4. **Is the vanilla client hook strictly synchronous and impossible to defer for 1 RTT?** (e.g., synchronous block placement or fuel insertion) → Consider **optimistic local-only deduction + fire-and-forget host drain** with authoritative native snapshot reconciliation. Document the rare dual-pull race tradeoff honestly.

## 2. Mandatory Safety Checks

- [ ] **Vanilla-peer coexistence & build parity:** Does the host ever send custom packets before an opt-in `Hello`/`HelloAck`? Do `Hello`/`HelloAck` exchange an auto-stamped `DisplayVersion` (not just `ProtocolVersion`) and surface version/sync status in-game?
- [ ] **Host-side validation:** Does the host resolve proximity from the *sender's host-known position*, clamp client-supplied ranges/counts, and re-check item availability before mutating?
- [ ] **Open & settling containers:** Are open chests skipped? If a remote-close settle window is enforced, does a reliable FIFO request from the closer clear the settle wait for their *own* closed chests so guests don't hit multi-second lag after editing a chest?
- [ ] **Snapshot batching:** Do multi-step actions (bulk craft, multi-ingredient drains) coalesce into one native snapshot per modified container?
- [ ] **In-flight & lifecycle resets:** Are pending request IDs, echo gates, settle maps, and `HostSupported` flags cleared on world unload, disconnect, mod disable, and request timeout (`~3s`)?
- [ ] **Cross-feature suppression:** Can this feature accidentally trigger another feature's Harmony hook (e.g., Quick Deposit triggering auto-refill)? Guard with a `try/finally` suppression counter.
- [ ] **Config/rule parity:** Decide explicitly whether a setting is host-enforced (e.g., `ServerSync` / host bounds clamp) or client-local (e.g., toast visibility, keybind).
