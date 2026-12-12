# Multiplayer Modding Architecture Patterns

Singleplayer QoL mods are easy to hack together. **Multiplayer-first QoL mods** fail in subtle, infuriating ways: ghost items, item duplication, silent overwrites, race conditions between two players crafting from the same chest, broken console/vanilla crossplay peers, and latency-induced double-spends.

This document compares how **eight real multiplayer modding ecosystems** solve these problems, evaluates the tradeoffs of each messaging and transaction architecture, and distills concrete invariants for `qol-craft` mods.

---

## 1. Cross-Ecosystem Comparison

| Ecosystem | Network Model | Native Mod Messaging | Container Authority & Locking | Vanilla-Peer Coexistence | Primary Failure Mode |
|---|---|---|---|---|---|
| **Raft** (`raft-qol`, Unity/Mono, PlayFab P2P) | Host-authoritative listen server over PlayFab P2P | **None natively** — custom `ModNet` packet type (`29401`) intercepted before game dispatch | Closed chests authoritative on host; open chest owned by opener. Remote close sends duplicate packets until host echo arrives → Raft uses a 3s settle window. | Designed for mixed peers (live vanilla/console coverage pending) via opt-in `Hello`/`HelloAck` (host never initiates custom traffic; broadcasts vanilla `Message_Storage_Close`). | Stale remote close echoes overwriting host chest edits; dual-loader (RML C# 7.3) API limits. |
| **Valheim** (Unity/Mono, BepInEx + `ZRoutedRpc` + `ServerSync`) | Hybrid P2P / Dedicated Server with **dynamic ZDO object ownership** | `ZRoutedRpc` (peer/server routed RPCs) + `ServerSync` for config parity | Each `Container` is a `ZDO` owned by one `ZNetView` peer at a time. Modifying requires claiming ownership (`ClaimOwnership()`). | Partial (client-only UI works; server-enforced `ServerSync` usually requires mod parity; crossplay PlayFab often disabled). | **Ownership-steal latency & last-write-wins overwrites** when two players pull from the same chest simultaneously. |
| **Stardew Valley** (C#/MonoGame, SMAPI) | Host-authoritative P2P | `IMultiplayerHelper.SendMessage` (high-level typed JSON/C# messages) | Built-in per-container **`NetMutex`** (`chest.GetMutex().RequestLock(...)`). | Good for host-only or opt-in message mods; native net fields sync automatically. | Deadlocks or rejected interactions if mods mutate chests without acquiring/releasing `NetMutex`. |
| **Minecraft** (Java, Fabric / NeoForge) | Strict Client-Server (integrated or dedicated) | `CustomPacketPayload` + `StreamCodec` (strongly typed) | **Strict server authority** on `BlockEntity` / `AbstractContainerMenu`. Client sends intent; server validates reach & mutates, then pushes vanilla slot sync. | Client-only UI mods work freely; nearby-chest mods require server + client (or server-only command/UI fallback). | Visual desync ("ghost items") if client predicts differently than server; self-heals on container resync. |
| **Terraria** (C#, tModLoader) | Strict Client-Server (`Main.netMode`: Single / Client / Server) | `ModPacket` (`BinaryWriter` stream) + `NetMessage.SendData` for vanilla tiles/chests | Vanilla chests track active opener index; **no automatic mutex for custom logic** — modder writes server checks & relays manually. | Requires mod parity (tModLoader syncs mod list on join). | Forgotten server-to-other-clients relay (`ignoreClient: whoAmI`) or forgetting `Main.netMode` guards. |
| **Don't Starve Together & Project Zomboid** (Lua) | Strict Server-Authoritative | DST: `SendModRPCToServer` / `AddModRPCHandler`. PZ: `sendClientCommand` / `OnClientCommand` | Server validates player proximity and mutates world inventory; replicates via native netvars or `sendServerCommand`. | Server-enforced mod list (Workshop sync on join). | Unsanitized client args on server; PZ `shared/` vs `client/` vs `server/` side confusion. |
| **The Planet Crafter** (`try1-gemini` & Attempt #2, Unity 6/Mono, BepInEx 5 + Unity NGO) | Host-authoritative listen server (`Unity.Netcode.Runtime`) | `CustomMessagingManager` named messages (`InvokeNamedMessage` silently drops unknown hashes) | **Single server authority:** host owns both backpacks and lockers in `InventoriesHandler._allWorldInventories`; `_clientInventoryWatchers` tracks watchers (note: Build `27285103` display behaviours register permanent per-client watches — see §3.3); batched `DirtyInventory(..., ignoreEditingClient: true)`. | Designed vanilla-peer safe via client-initiated `Hello`/`HelloAck` (live co-op matrix pending); vanilla guests receive standard `DirtyInventoryClientRpc` updates; host broadcasts `SaveNotice` only to acknowledged modded guests for sidecar flush sync. | Multi-planet dictionary lookups missing `GetPlanetHash()` filter (guests may see unresolved `_planetHash == 0`, so host must filter authoritatively); `GetSecondaryInventoriesId()` unpopulated on guests (proxy reconstruction needed if guests inspect secondary inventories); pulling from seed/input machines (`MachineGrowerBase`, `MachineConvertRecipe`) or dumping into Shredders; naive `watchers > 0` false-busy on display lockers. |
| **Factorio** (C++ / Lua) | **Deterministic Lockstep** (all peers simulate identically) | **None for state sync** — only tick-aligned player input actions are transmitted | No container race conditions or state sync code needed: every peer executes the same action on the same tick. | **None** — exact mod + checksum parity mandatory for all peers. | **Hard desync crash/pause** from non-deterministic code (unsorted table iteration, local clock, unseeded RNG). |

---

## 2. Messaging & Transaction Architectures: Pros, Cons & When to Use Each

Across our research and live `raft-qol` implementation, **four distinct patterns** emerge. A single mod should often mix them by feature rather than forcing one pattern everywhere:

### Pattern 1 — Zero-Custom-Packet Native Action Gating
*Example:* `raft-qol`'s `HoldToFill` ([field-notes/raft-qol.md](../field-notes/raft-qol.md)).
Repeat the vanilla input only after identifying the callback for the outstanding interaction. Check its player, target and action, including delayed echoes after release and re-press. Exercise two valid targets while holding the key and multiple input checks in one frame. Disarm on timeout. Raft demonstrated repeat input with one guest, but its shared local-player gate leaves callback identity unresolved.

### Pattern 2 — Authoritative inventory transfer

Prefer a native operation in which one authority validates access and updates both inventories together. Inspect the installed build to identify who can change each side. For a partial deposit, report the units actually committed.

Raft illustrates the risk of split ownership. The host can credit the chest before the guest receives the receipt and removes the backpack items. A timeout between those steps can duplicate the deposit. Other inventory actions can also spend the proposed inputs while the request is pending.

If ownership forces a split:

1. Reserve the exact source units and destination capacity at their respective authorities. Other actions, including vanilla inventory use, must respect those reservations.
2. Bind the operation ID to its player, world and intent. Record the authoritative outcome with the commit so a retry of the same request returns the same accepted quantities. Apply each side once, including on replay.
3. Treat a missing reply as an unknown outcome. On reconnect, query or retry the original operation, finish a committed transfer or release reservations on confirmed abort. Demonstrate recovery before enabling guest deposits.

### Pattern 3 — Optimistic build or refuel followed by a host drain

Raft's synchronous hooks let a guest place a block or add fuel immediately and ask the host to drain nearby chests afterward. This preserves input responsiveness. Two guests spending the last stock can both change the world while only one pays. The drain lacks an identifier tying it to the vanilla action, and an empty chest may yield no corrective snapshot.

Tier 1 requires full native payment before the world effect. Use a native paid action, reserve its full cost, or **pre-stage the exact shortfall from nearby chests into the player's own inventory *before* the unchanged vanilla action runs** (synchronously on host/solo; via host-authoritative withdraw on guests before confirming — returning unspent staged units cleanly if the action cancels or declines). If a hook cannot enforce that order, defer chest-funded placement or refueling.

### Pattern 4 — Native Object Locking / Distributed Ownership
*Example:* Stardew Valley `NetMutex`; Valheim `ZNetView.ClaimOwnership()`.
- **How it works:** Acquire an engine-provided distributed lock or ownership token on each target container before mutating it.
- **Pros:** Aligns directly with engine concurrency rules where the host/server doesn't automatically own every container.
- **Cons:** Multi-chest operations (crafting from 3 chests) risk lock-ordering deadlocks, partial-lock rollback complexity, or ownership-transfer latency spikes. **Prefer funneling multi-container transactions through the host/server via RPC** (Pattern 2) rather than acquiring distributed locks across N chests from a client.

---

## 3. Hard-Won Multiplayer Invariants (The "Don't Get Bitten" Checklist)

1. **Piggyback Native Snapshots for World State:**
   Use the game's authoritative replication path where possible. A native close snapshot can contain stale contents or race a reopen. Verify open, close, reopen, late join and save/reload on the installed build before relying on that message for replication.
2. **Opt-In Handshake + Build-Version Visibility:**
   When running over an open P2P/crossplay transport (like Raft's PlayFab), the **host must never initiate custom packets**. Modded clients send a single `Hello(protocolVersion, displayVersion)` (+ 1 retry) on world join; only after `HelloAck(protocolVersion, displayVersion)` does the client enable host-assisted features. Vanilla PC/console peers see zero unknown traffic.
   - **Never check `protocolVersion` alone:** two machines on the same wire protocol can still run different builds (e.g., an older guest silently ignoring new trailing payload fields). Exchange an auto-stamped `displayVersion` (`<semver>+b<commit-count>.<sha>`) in `Hello`/`HelloAck` with backward-safe EOF parsing, warn on mismatch, and show live build + sync/match state right at the top of the mod's in-game settings screen.
3. **Check ownership and watcher baselines at the point of mutation.** Raft samples open state once per frame and skips remotely closed chests for three seconds. Another peer can act before the next sample. A FIFO channel orders a closer's earlier sends, but a later close retry can still overwrite a transfer. Before bypassing the wait for the closer, verify that retries have stopped and that a reopen cannot invalidate the ownership check. Distinguish *another peer's* open chest from the **local player's own open chest** so a player pressing Quick Deposit while viewing a chest isn't falsely blocked by their own open/settle state.
   - **Permanent display-behaviour watcher trap:** Never assume `watcherCount > 0` means another player has a container UI open. In *The Planet Crafter* Build `27285103`, display behaviours (such as linked-item locker signs) register permanent per-client watches in `_clientInventoryWatchers`. Compare a guest's watch count against the host baseline (`hostCount - (hostHasUiOpen ? 1 : 0)`) rather than checking `count > 0` *(derived from static inspection and pure-logic tests in Attempt #2; live Stage D co-op verification still pending)*.
4. **Coalesce / Batch Multi-Action Snapshots:**
   Bulk craft (`Shift+Click` x10) or multi-ingredient pulls touching the same chest must batch dirtiness (`BeginBatch()` / `EndBatch()`) and emit **one snapshot per touched chest**, not one per ingredient iteration.
5. **Validate & Clamp Everything on the Host:**
   - Compute proximity around the **sender's host-known position** (`FindPlayer(sender).transform.position`), not a client-claimed coordinate. In multi-planet or multi-dimension games where constructed objects share one world dictionary, also filter by active planet/dimension (e.g., `WorldObject.GetPlanetHash() == currentPlanetHash`).
   - Enforce host feature availability, 3-role container classification (`Excluded` / `CommunalStorage` [Push+Pull] / `ProducerOutput` [Pull-Only], with `PullFromProducers` toggleable by host and player), vanilla access, maximum reach, and transfer limits at execution. Advertise effective capabilities and limits to guests. Players may shorten their range and choose keys and feedback. Reject invalid counts.
   - Carry client-local preferences that affect host-side planning (`Alt+Click` locked object IDs, per-category/item target stocks, `RestockEnabled`, `PullFromProducers`) inside the versioned, backward-safe `QuickDepositReq` payload, enforced with explicit hard bounds (e.g., `MaxLockedIdEntries = 256`, bounded target entries) and clamped against host policy.
   - Re-verify `CoversChests` on the host before draining (never assume client counts are still fresh).
6. **Guard Feature Cross-Talk (Suppression Counters):**
   Automated features trigger each other's hooks! Example: `QuickDeposit` emptying a hotbar slot will trigger `SmartInventory`'s auto-refill hook unless guarded by a re-entrant `Suppressed++` / `finally { Suppressed--; }` counter. Same for `removing++` during multi-slot removals.
7. **Separate session cleanup from transaction recovery.** Clear transient echo gates and negotiated peer capabilities on disconnect or unload. Retain enough transaction state to resolve outstanding reservations and deduplicate a late reply or retry when the player returns.
8. **Sync guest local sidecars to host saves (`SaveNotice`).** When a mod persists client-local per-world state outside game saves (such as `INV-2` locked item IDs or `HUD-5` pinned recipes), guests do not run the host's world-save hook directly. Have the host hook its primary save boundary (ignoring hidden backup autosaves) and send a lightweight `SaveNotice` / `WorldSavedNotice` message only to acknowledged modded guests so their dirty sidecars flush in step with host saves — rolling back cleanly if the host quits without saving *(live Stage D co-op verification pending)*.
9. **Never hijack vanilla saves with synthetic world entities (save-pollution anti-pattern).** Multiple community mod suites persist config, hotbars, or recipe pins by spawning hidden fake `WorldObject`/`Container` records inside the vanilla save file and storing JSON in their text fields. This violates `qol-craft`'s zero-custom-save-data invariant, leaves orphaned entities on uninstall, and breaks vanilla-peer expectations. Store per-save mod state in local per-save sidecars synced via `SaveNotice` instead.
10. **Keep world-object relocation host-authoritative (`BLD-4`).** Moving or rotating an already-placed container/station on the client alone breaks multiplayer sync and races open containers. Require a host-validated relocation RPC (verify active planet/dimension match, valid placement, and zero active watchers/editors via watcher baseline) before mutating the existing object's transform and broadcasting native updates so both vanilla and modded peers stay in sync.

---

## 4. Testing Multiplayer Mods Without Losing Your Mind

Inspired by Rolf's "match verification to the claim" principle, split multiplayer verification into **three explicit layers**:

| Layer | What Runs | What It Proves | What It Does *Not* Prove |
|---|---|---|---|
| **1. Pure-Logic Unit Tests** (`dotnet test` / `JUnit`, zero game DLLs) | Deposit planner, consumption solver, strict-match rules, settle-window clock, echo-gate state machine, `ModOp` binary serialization round-trips, in-flight request timeout/rejection handling, config clamping. | Conservation of items, determinism, edge cases (partial stacks, duplicate ingredients, concurrent rejection, malformed payloads). | Real game transport, Harmony hook firing order, UI updates, actual RTT. |
| **2. Single-Machine Host / Loopback Smoke** | Local host session (or local dedicated server + client where supported, e.g., Minecraft, Valheim, PZ, DST) + log inspection. | Patches attach cleanly, zero exceptions on load/unload, vanilla singleplayer/host paths unbroken. | Real guest latency, NAT/P2P relay jitter, cross-OS/Proton quirks, two-player races. |
| **3. Live co-op matrix** | Run a modded host and guest, a vanilla guest receiving native updates, and a modded guest on a vanilla host. For contention, run a host plus two guests racing for the last item or slot. Record balances, world effects and logs from all participants. | Behavior for the builds, roles and cases exercised. | Recovery or compatibility for untested scenarios. |

For asynchronous transfers, link the production planner and request state machine into a small test with a fake clock and scripted queue. Model one host and two guests. Race for the last unit or slot, delay a committed reply past timeout and retry, then disconnect after commit and reconnect. Preserve FIFO on each stream that promises it and vary interleaving across streams. Check total units across inventories and exactly one effect per committed operation ID. Claim contention safety only after the corresponding live three-player race passes.

## 5. Open Architecture Question

**Cross-Engine Pure Core:** How much of the pure transaction model (Inventory Snapshot → Deposit Plan / Drain Plan → Diff) is genuinely identical between C# (Unity/BepInEx) and Java (Minecraft Fabric/NeoForge)?
