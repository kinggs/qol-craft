# Multiplayer & Authority Decision Checklist

Use this quick checklist before implementing any feature that reads or mutates shared world state (chests, stations, vehicles, building blocks). Full ecosystem tradeoffs live in [`architecture/multiplayer-patterns.md`](../../../../architecture/multiplayer-patterns.md).

## 1. Pick the Lightest Safe Pattern

Ask in order:
1. **Can this be pure client UI / read-only telemetry?** (HUD look-at, tooltips, compass, local sort preview) → Keep it client-side; zero custom network traffic.
2. **Repeat input:** Prefer the native action. Verify the echo identifies the outstanding target and interaction across release, re-press and target switches. Disarm on timeout.
3. **Shared inventories:** Find the authority that can debit and credit together. If authority is split, reserve both sides, deduplicate each operation and recover its authoritative outcome after reconnect before enabling guest deposits.
4. **Chest-funded build or refuel:** Require full native payment before the effect. Defer the feature if a synchronous hook can only request payment afterward.

## 2. Mandatory Safety Checks

- [ ] **Vanilla-peer coexistence & build parity:** Does the host ever send custom packets before an opt-in `Hello`/`HelloAck`? Do `Hello`/`HelloAck` exchange an auto-stamped `DisplayVersion` (not just `ProtocolVersion`) and surface version/sync status in-game?
- [ ] **Host-side validation:** Does the host resolve proximity from the *sender's host-known position*, clamp client-supplied ranges/counts, and re-check item availability before mutating?
- [ ] **Open and settling containers:** Check ownership at mutation. Before bypassing a close delay, verify that close retries stopped, the tracker saw the transition and a reopen cannot overwrite the transfer.
- [ ] **Snapshot batching:** Do multi-step actions (bulk craft, multi-ingredient drains) coalesce into one native snapshot per modified container?
- [ ] **Recovery:** Clear transient session flags on exit. Can a guest reconcile an unknown outcome by operation ID after timeout or reconnect with each debit and credit applied once?
- [ ] **Cross-feature suppression:** Can this feature accidentally trigger another feature's Harmony hook (e.g., Quick Deposit triggering auto-refill)? Guard with a `try/finally` suppression counter.
- [ ] **Host policy:** Advertise and enforce feature availability, eligible containers, transfer limits and maximum reach. Keep shorter ranges, keys and feedback player-local.
- [ ] **Asymmetric container roles & dimension filter:** Classify prefabs explicitly into `Excluded`, `CommunalStorage` (Push+Pull), and `ProducerOutput` (Pull-Only, toggleable via `PullFromProducers`), and filter proximity by active planet/dimension when objects share one world dictionary.
- [ ] **Client-local preferences in guest RPCs:** Carry guest-local locks (`Alt+Click` object IDs), target stocks, `RestockEnabled`, and `PullFromProducers` in versioned, backward-safe request payloads with hard array bounds validated and clamped on the host.
