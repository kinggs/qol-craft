# Multiplayer Modding Architecture Patterns

Singleplayer QoL mods are easy to hack together. **Multiplayer-first QoL mods** fail in subtle, infuriating ways: ghost items, item duplication, silent overwrites, race conditions between two players crafting from the same chest, broken console/vanilla crossplay peers, and latency-induced double-spends.

This document compares how **seven real multiplayer modding ecosystems** solve these problems, evaluates the tradeoffs of each messaging and transaction architecture, and distills concrete invariants for `qol-craft` mods.

---

## 1. Cross-Ecosystem Comparison

| Ecosystem | Network Model | Native Mod Messaging | Container Authority & Locking | Vanilla-Peer Coexistence | Primary Failure Mode |
|---|---|---|---|---|---|
| **Raft** (`raft-qol`, Unity/Mono, PlayFab P2P) | Host-authoritative listen server over PlayFab P2P | **None natively** — custom `ModNet` packet type (`29401`) intercepted before game dispatch | Closed chests authoritative on host; open chest owned by opener. Remote close sends duplicate packets until host echo arrives → requires **settle window** (`3s`). | **Full** via opt-in `Hello`/`HelloAck` (host never initiates custom traffic; broadcasts vanilla `Message_Storage_Close`). | Stale remote close echoes overwriting host chest edits; dual-loader (RML C# 7.3) API limits. |
| **Valheim** (Unity/Mono, BepInEx + `ZRoutedRpc` + `ServerSync`) | Hybrid P2P / Dedicated Server with **dynamic ZDO object ownership** | `ZRoutedRpc` (peer/server routed RPCs) + `ServerSync` for config parity | Each `Container` is a `ZDO` owned by one `ZNetView` peer at a time. Modifying requires claiming ownership (`ClaimOwnership()`). | Partial (client-only UI works; server-enforced `ServerSync` usually requires mod parity; crossplay PlayFab often disabled). | **Ownership-steal latency & last-write-wins overwrites** when two players pull from the same chest simultaneously. |
| **Stardew Valley** (C#/MonoGame, SMAPI) | Host-authoritative P2P | `IMultiplayerHelper.SendMessage` (high-level typed JSON/C# messages) | Built-in per-container **`NetMutex`** (`chest.GetMutex().RequestLock(...)`). | Good for host-only or opt-in message mods; native net fields sync automatically. | Deadlocks or rejected interactions if mods mutate chests without acquiring/releasing `NetMutex`. |
| **Minecraft** (Java, Fabric / NeoForge) | Strict Client-Server (integrated or dedicated) | `CustomPacketPayload` + `StreamCodec` (strongly typed) | **Strict server authority** on `BlockEntity` / `AbstractContainerMenu`. Client sends intent; server validates reach & mutates, then pushes vanilla slot sync. | Client-only UI mods work freely; nearby-chest mods require server + client (or server-only command/UI fallback). | Visual desync ("ghost items") if client predicts differently than server; self-heals on container resync. |
| **Terraria** (C#, tModLoader) | Strict Client-Server (`Main.netMode`: Single / Client / Server) | `ModPacket` (`BinaryWriter` stream) + `NetMessage.SendData` for vanilla tiles/chests | Vanilla chests track active opener index; **no automatic mutex for custom logic** — modder writes server checks & relays manually. | Requires mod parity (tModLoader syncs mod list on join). | Forgotten server-to-other-clients relay (`ignoreClient: whoAmI`) or forgetting `Main.netMode` guards. |
| **Don't Starve Together & Project Zomboid** (Lua) | Strict Server-Authoritative | DST: `SendModRPCToServer` / `AddModRPCHandler`. PZ: `sendClientCommand` / `OnClientCommand` | Server validates player proximity and mutates world inventory; replicates via native netvars or `sendServerCommand`. | Server-enforced mod list (Workshop sync on join). | Unsanitized client args on server; PZ `shared/` vs `client/` vs `server/` side confusion. |
| **Factorio** (C++ / Lua) | **Deterministic Lockstep** (all peers simulate identically) | **None for state sync** — only tick-aligned player input actions are transmitted | No container race conditions or state sync code needed: every peer executes the same action on the same tick. | **None** — exact mod + checksum parity mandatory for all peers. | **Hard desync crash/pause** from non-deterministic code (unsorted table iteration, local clock, unseeded RNG). |

---

## 2. Messaging & Transaction Architectures: Pros, Cons & When to Use Each

Across our research and live `raft-qol` implementation, **four distinct patterns** emerge. A single mod should often mix them by feature rather than forcing one pattern everywhere:

### Pattern 1 — Zero-Custom-Packet Native Action Gating
*Example:* `raft-qol`'s `HoldToFill` ([field-notes/raft-qol.md](../field-notes/raft-qol.md)).
- **How it works:** Intercept local input/UI triggers and emit the game's **exact vanilla actions/messages**. On multiplayer clients, gate repeat actions until the host's vanilla echo callback confirms the previous action applied (with a timeout disarm).
- **Pros:** Works even on **unmodded vanilla hosts**; zero custom network protocol; zero maintenance risk on transport changes; impossible to corrupt vanilla peers.
- **Cons:** Limited to actions the game already exposes as atomic vanilla messages (can't express "craft from 4 closed chests at once" if vanilla only crafts from personal inventory).
- **Best for:** Hold-to-repeat interact, client-side UI/HUD telemetry, inventory sort (when expressible via vanilla slot swaps), local input guards.

### Pattern 2 — Host-Authoritative Two-Phase Request / Commit
*Example:* `raft-qol`'s `CraftFromChests`, `QuickDeposit`, `SmartInventory` chest refill; Minecraft `CustomPacketPayload` container actions; DST/PZ server commands.
- **How it works:**
  1. Guest evaluates local feasibility (for responsive UI enablement) and sends a compact **intent request** with `requestId`, clamped parameters, and desired items/costs.
  2. Host validates against the **guest's authoritative position** and current closed/settled containers, applies mutations **atomically in one tick**, broadcasts **native container snapshots** to all peers, and sends a tiny `Response(requestId, ok / acceptedMap)` back to the guest.
  3. Only on `ok` does the guest mutate its local player inventory (consume local remainder + grant crafted output, or remove only the `accepted` deposited items).
  4. In-flight guard (`pendingRequestId` + 3s timeout) prevents double-clicking from queuing overlapping transactions.
- **Pros:** **Zero item duplication and zero item loss** under concurrent multi-player contention; clean failure UX (`"Nearby chest items changed — try again"`); vanilla peers still stay synced because host broadcasts native snapshots.
- **Cons:** Adds 1 RTT (~20–100 ms) between click and completion; slightly more state-machine code (in-flight tracking, timeout cleanup, world-unload reset).
- **Best for:** Crafting from chests, bulk crafting, quick deposit, restocking, hand refills — anywhere item conservation is non-negotiable.

### Pattern 3 — Optimistic Local Mutation + Fire-and-Forget Host Reconciliation
*Example:* `raft-qol`'s `BuildFromChests` and `RefuelFromChests`.
- **How it works:** When a vanilla client hook is strictly synchronous (e.g., Raft's `BlockCreator.CreateBlock` or `Tank.ModifyTank` has already placed the block or added fuel locally), the client deducts its own inventory, performs an **optimistic local-only deduction** on its local chest copies (no network push, so rapid consecutive clicks see decremented counts immediately), and fires a `DrainReq` to the host. The host drains authoritatively around the guest's position and broadcasts native chest snapshots to reconcile every peer.
- **Pros:** Zero perceived latency; integrates cleanly into synchronous vanilla hooks that cannot easily be paused for an async round-trip.
- **Cons:** Small race window if two guests spend the *exact last* 2 planks in the same RTT (the second block might still place while the chest hits 0 — minor free-material edge case, never crashes or corrupts saves).
- **Best for:** High-frequency synchronous placement/refueling hooks where pausing vanilla execution would break animation/sound/placement feel, and a rare 1-item race is an acceptable tradeoff.

### Pattern 4 — Native Object Locking / Distributed Ownership
*Example:* Stardew Valley `NetMutex`; Valheim `ZNetView.ClaimOwnership()`.
- **How it works:** Acquire an engine-provided distributed lock or ownership token on each target container before mutating it.
- **Pros:** Aligns directly with engine concurrency rules where the host/server doesn't automatically own every container.
- **Cons:** Multi-chest operations (crafting from 3 chests) risk lock-ordering deadlocks, partial-lock rollback complexity, or ownership-transfer latency spikes. **Prefer funneling multi-container transactions through the host/server via RPC** (Pattern 2) rather than acquiring distributed locks across N chests from a client.

---

## 3. Hard-Won Multiplayer Invariants (The "Don't Get Bitten" Checklist)

1. **Piggyback Native Snapshots for World State:**
   Never invent a parallel chest-sync format when the game already has one (`Message_Storage_Close` in Raft, `NetMessage.SendData` in Terraria, vanilla `Container` sync in Minecraft). Custom packets should carry *mod intent* (tiny request/ack); **native messages should carry authoritative world state** so vanilla peers, late joiners, and game saves stay 100% consistent.
2. **Opt-In Handshake + Build-Version Visibility:**
   When running over an open P2P/crossplay transport (like Raft's PlayFab), the **host must never initiate custom packets**. Modded clients send a single `Hello(protocolVersion, displayVersion)` (+ 1 retry) on world join; only after `HelloAck(protocolVersion, displayVersion)` does the client enable host-assisted features. Vanilla PC/console peers see zero unknown traffic.
   - **Never check `protocolVersion` alone:** two machines on the same wire protocol can still run different builds (e.g., an older guest silently ignoring new trailing payload fields). Exchange an auto-stamped `displayVersion` (`<semver>+b<commit-count>.<sha>`) in `Hello`/`HelloAck` with backward-safe EOF parsing, warn on mismatch, and show live build + sync/match state right at the top of the mod's in-game settings screen.
3. **Never Touch Open or Recently-Closed ("Settling") Containers — With Causal Bypass for the Closer:**
   - An open chest's authoritative state often lives on the opener's machine until close. Skip it.
   - Watch for **duplicate close-packet storms** (e.g., Raft clients walking away from an open chest emit `Close` every frame until the host echoes back). Track remote opens and enforce a short **settle window** (e.g., `3s` after close) before automated chest drains/deposits touch that container.
   - **Avoid self-inflicted lag via FIFO causal ordering:** if a mod's requests travel on the *same reliable, ordered channel* as vanilla `Close` packets and the client cannot invoke chest actions while the chest UI is open, receiving a request from the player who closed a container causally proves all of their earlier `Close` packets have already been applied on the host. Clearing the settle window *only for chests closed by that requester* (`SettleFor(requester)`) eliminates the 3s post-close lag for the closer while keeping other peers safely guarded.
4. **Coalesce / Batch Multi-Action Snapshots:**
   Bulk craft (`Shift+Click` x10) or multi-ingredient pulls touching the same chest must batch dirtiness (`BeginBatch()` / `EndBatch()`) and emit **one snapshot per touched chest**, not one per ingredient iteration.
5. **Validate & Clamp Everything on the Host:**
   - Compute proximity around the **sender's host-known position** (`FindPlayer(sender).transform.position`), not a client-claimed coordinate.
   - Clamp client-supplied ranges (`radius`) and reject invalid/negative counts.
   - Re-verify `CoversChests` on the host before draining (never assume client counts are still fresh).
6. **Guard Feature Cross-Talk (Suppression Counters):**
   Automated features trigger each other's hooks! Example: `QuickDeposit` emptying a hotbar slot will trigger `SmartInventory`'s auto-refill hook unless guarded by a re-entrant `Suppressed++` / `finally { Suppressed--; }` counter. Same for `removing++` during multi-slot removals.
7. **Always Reset Session & In-Flight State on World Unload / Disable / Timeout:**
   Every pending `requestId`, `HostSupported` flag, `knownClients` set, `wasOpen`/`closedAt` settle map, and `awaitingEcho` flag must reset cleanly on disconnect, world unload, mod disable, and request timeout (~3s).

---

## 4. Testing Multiplayer Mods Without Losing Your Mind

Inspired by Rolf's "match verification to the claim" principle, split multiplayer verification into **three explicit layers**:

| Layer | What Runs | What It Proves | What It Does *Not* Prove |
|---|---|---|---|
| **1. Pure-Logic Unit Tests** (`dotnet test` / `JUnit`, zero game DLLs) | Deposit planner, consumption solver, strict-match rules, settle-window clock, echo-gate state machine, `ModOp` binary serialization round-trips, in-flight request timeout/rejection handling, config clamping. | Conservation of items, determinism, edge cases (partial stacks, duplicate ingredients, concurrent rejection, malformed payloads). | Real game transport, Harmony hook firing order, UI updates, actual RTT. |
| **2. Single-Machine Host / Loopback Smoke** | Local host session (or local dedicated server + client where supported, e.g., Minecraft, Valheim, PZ, DST) + log inspection. | Patches attach cleanly, zero exceptions on load/unload, vanilla singleplayer/host paths unbroken. | Real guest latency, NAT/P2P relay jitter, cross-OS/Proton quirks, two-player races. |
| **3. Live Two-Machine Co-op Matrix** (e.g., Windows Host ↔ Arch Linux/Proton Guest) | Explicit checklist: Host+Modded Guest, Host+Vanilla Guest (zero spam/errors), Modded Guest+Vanilla Host (clean graceful fallback toast), simultaneous chest open + quick deposit, rapid bulk craft, disconnect/reconnect. | Real-world co-op correctness, echo timing, cross-OS path/encoding/loader parity. | Unchecked scenarios (record explicitly what was tested vs. still unverified!). |

---

## 5. Open Architecture Questions Worth Debating

1. **Config Authority (`ServerSync` vs. Host Clamping):** Should the host enforce a single shared `radius` and feature enablement policy (Valheim `ServerSync` style), or let each player keep local UX preferences while the host merely clamps bounds (Raft `ModNet` style)?
2. **Protocol Simulation Harness:** Is it worth building a tiny in-memory fake transport (Host ↔ Client A ↔ Client B with configurable latency and packet reordering) inside pure unit tests to deterministically reproduce dual-pull races before touching live co-op?
3. **Cross-Engine Pure Core:** How much of the pure transaction model (Inventory Snapshot → Deposit Plan / Drain Plan → Diff) is genuinely identical between C# (Unity/BepInEx) and Java (Minecraft Fabric/NeoForge)?
