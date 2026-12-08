# Field Notes: `raft-qol` Co-op Hardening (Phase 1)

- **Fork & active branch:** [`kinggs/raft-qol`](https://github.com/kinggs/raft-qol) — branch `fix/mp-correctness`
- **Upstream:** [`red-socket/raft-qol`](https://github.com/red-socket/raft-qol) (v0.1.1 beta, GPLv3)
- **Test setup:** Windows 11 host (Steam Raft + BepInEx 5.4.23.6 `win_x64`) ↔ Arch Linux / Omarchy guest (Steam Proton + BepInEx 5 `win_x64` + `WINEDLLOVERRIDES="winhttp=n,b" %command%`)

Upstream `raft-qol` had an awesome 17-feature foundation, but almost every storage/chest feature was **host-only** and multiplayer was untested. Getting real two-machine co-op working surfaced concrete lessons that directly shaped [`architecture/multiplayer-patterns.md`](../architecture/multiplayer-patterns.md).

---

**Evidence boundary.** Live testing covered guest chest operations and echo-gated repeats with the host and one guest above. Rolf’s agent reviewed the fork at `b2677b1`. The failure paths below come from that source review. Two guests competing for the last stock, recovery after disconnect, and vanilla or console peer coexistence still need live runs.

## 1. Key Commits to Inspect (`kinggs/raft-qol`, `fix/mp-correctness`)

| Commit | Summary | Key Technical Pattern |
|---|---|---|
| `88ad7be` | *Fix multiplayer correctness and chest sync hygiene* | Added `NearbyChests.Track()` + 3s `SettleSeconds` window, `BeginBatch`/`EndBatch` coalescing, and host/guest guard fixes across 7 features. |
| `2dd27ad` | *Support CraftFromChests in sub-ingredient quick-craft* | Extended `BuildingUI_Costbox_Sub_Crafting` so crafting nested ingredients (e.g., Rope inside Storage) also counts & drains nearby chests. |
| `fea48f1` | *Enable echo-gated HoldToFill for multiplayer clients* | Zero-custom-packet client repeat gating on vanilla host echo callbacks (`Tank.ModifyTank`, `Block_CookingStand.InsertItem`, etc.). |
| `7e878b3` | *Add opt-in ModNet co-op protocol for guest storage and wheel lock* | Core `ModNet.cs` PlayFab transport + guest co-op for `CraftFromChests`, `QuickDeposit`, `BuildFromChests`, `SmartInventory` refill, and `WheelRecenter` lock toggle. |
| `566a533` | *Add RefuelFromChests for grills, smelters, purifiers, pots and tanks* | Unified prompt check + fuel drain across `RemoveItem` (grills/smelters/pots) and `RemoveItemUses` (engines/tanks), with guest `RefuelDrainReq`. |
| `be696f5` | *Remove unsafe block in ModNet for RML compatibility and show co-op sync toast* | Replaced `unsafe` pointer peek with `Marshal.ReadInt16`/`Marshal.Copy` + reflection for `PlayFabPlayer.EntityKey.Id` so RML's Roslyn 2.10 compiles cleanly. |
| `3e0744b` | *Show full-chest feedback in QuickDeposit summary toast (host and guest)* | Computes `BlockedByFull` items across all nearby closed chests and reports `Chests full: Plank 18` / `Deposited 24 into 3 chests (full: Plank 18)` over both host and `QuickDepositRes`. |
| `fa9f1c1` | *Add auto build stamp, ModNet version check, and live QoL tab status header* | MSBuild-generated `b<count>.<sha>` `AssemblyMetadata` stamp (RML-safe fallback), `DisplayVersion` exchange + mismatch warnings in `Hello`/`HelloAck`, and live `STATUS` rows at the top of the **QoL** Settings tab. |
| `d1cd573` | *Clear chest settle window for the guest who closed it on reliable ModNet requests* | Added `NearbyChests.SettleFor(remote)` exploiting reliable FIFO ordering on `Channel_Game` so a guest editing a chest and immediately hitting `G` gets 0 ms settle lag while other peers remain guarded. |

---

## 2. What Worked Really Well

### A. Opt-In Protocol Over PlayFab (`src/Core/ModNet.cs`)
- Uses a custom message ID (`29401`) serialized via Raft's own `Message.SerializeFast(FastBufferWriter)` and intercepted in a `Prefix` on `Raft_Network.OnDataMessageReceived` (after `LZ4Unity.Decompress`).
- **Host never initiates custom traffic:** modded clients send `Hello(protocolVersion)` on world load (+ 1 retry at 2.5s); host replies `HelloAck` and adds the peer to `knownClients`. The handshake is intended to keep custom traffic away from vanilla peers.
- Guest gets a clean confirmation toast (`"Raft QoL co-op sync active"`) once `HelloAck` arrives, and a clean explanation toast if they try Quick Deposit on an unmodded host.

### B. Mixing Three Transaction Patterns Intentionally
Rather than forcing one RPC style on every feature, `raft-qol` matched the pattern to the vanilla hook:
1. **Split host/guest commit (`CraftFromChests.cs`, `QuickDeposit.cs`, `SmartInventory.cs`):**
   - Guest sends `CraftDrainReq` / `QuickDepositReq` / `RefillSlotReq` with `reqId`.
   - Host validates around `NearbyChests.FindPlayer(sender).transform.position`, clamps `reqRadius` (`5f..100f`), verifies `CoversChests`, mutates chests atomically, broadcasts **vanilla `Message_Storage_Close`** snapshots, and sends back `ok` (or `accepted` per-item counts).
   - Guest only touches its local inventory upon `ok`; if another player changed chest contents mid-flight, guest sees `"Nearby chest items changed — try again"` on rejection. After a host commit, a late reply can leave the backpack debit unapplied. Even a timely reply can find fewer eligible items, and a craft can grant output after incomplete local payment.
2. **Optimistic local drain + host reconciliation (`BuildFromChests.cs`, `RefuelFromChests.cs`):**
   - Vanilla build placement (`BlockCreator.CreateBlock`) and refueling hooks are synchronous.
   - Guest calls `NearbyChests.DrainLocalOnly` (updates local chest copies without sending packets so rapid consecutive clicks stay accurate) and fires `BuildDrainReq`/`RefuelDrainReq`. Host drains authoritatively and broadcasts vanilla `Message_Storage_Close` snapshots when a chest changes. Two guests can both place or refuel against the last stock before the host drains it. The drain carries no matching action ID.
3. **Vanilla echo-gated input repeat (`HoldToFill.cs`):**
   - Transpiles `WasPressedThisFrame` on tanks/grills/smelters/purifiers/pots.
   - On multiplayer clients, sets `awaitingEcho = true` on each fire and waits until the host's vanilla echo callback fires for `player.IsLocalPlayer` (with a `1.5s` `EchoTimeout` disarm). This path sends no custom packets. The callback identifies the local player only. A delayed callback could release a new gate after switching stations or pressing again.

### C. Chest Sync Hygiene (`src/Features/Storage/NearbyChests.cs`)
- **The 3-second remote-close settle window (`SettleSeconds = 3f`):** Inspecting Raft's `StorageManager` revealed that a remote client walking away from an open chest sends `Close` *every frame* until the host's echo arrives, and the host applies each one. Mutating a chest in that window lets a stale client close packet stomp the host's change. Tracking remote/late-join opens and skipping chests for 3s post-close addressed the observed rollback. The once-per-frame tracker leaves close-to-next-sample timing unverified.
- **Batched snapshots (`BeginBatch` / `EndBatch`):** Coalesces `BulkCraft` and multi-ingredient drains into one `Message_Storage_Close` per modified chest.
- **Feature cross-talk suppression:** `QuickDeposit` increments `SmartInventory.Suppressed++` in a `try/finally` so depositing hotbar items never immediately pulls replacements back from the backpack; `SmartInventory` similarly defers refills via `removing++` during multi-slot `Inventory.RemoveItem` walks.

### D. Rolling Co-op Deploy Script
- In a co-op test loop, staging build output outside `<Raft>\BepInEx\plugins\` avoids Windows DLL lock failures while the game is open; stamping `branch @ sha (timestamp)` and clobber-uploading a rolling `dev-latest` GitHub prerelease lets the Arch/Proton guest machine pull a fresh build in seconds. (Each `qol-craft-<game>` repo should own its own game-specific publish script.)

---

## 3. What Bit Us (And What We'd Do Differently in a Greenfield Mod)

1. **Dual-loader constraints bite late if not guarded early:**
   - `rml/RaftQoL.Rml.csproj` compiles raw `.cs` files at runtime with Roslyn 2.10 (**C# 7.3**, no `unsafe`, no `PlayFab.dll` compile-time reference). Adding an `unsafe` pointer read in `ModNet` compiled fine in BepInEx and had to be rewritten with `Marshal` + reflection (`be696f5`).
   - Also: RML's launcher deletes BepInEx's `winhttp.dll` and `doorstop_config.ini` — never mix both loaders in one game folder.
2. **No pure-logic unit tests yet in `raft-qol`:**
   - Because `raft-qol` is an upstream fork, we kept the repo layout matching `red-socket/raft-qol`. In a greenfield `qol-craft` mod, the multi-craft local/chest split planner (`TryStartGuestCraft`), `CoversChests`, `SettleSeconds` tracker, `HoldToFill` echo-gate state machine, and `ModNet` binary framing should all be pure C# files linked straight into an NUnit test project (Rolf's `upgrade-planner` pattern).
3. **Per-chest exclusion & slot locking still missing:**
   - Co-op play immediately makes you wish for `[private]` chest opt-out and `Alt+Click` slot locking so you can keep personal gear safe during communal crafting and Quick Deposit.
4. **AddItem stack-chunking gotcha (`QuickDeposit.cs:188-197`):**
   - Passing a count larger than `StackSize` into Raft's `chestInventory.AddItem` could create oversized stacks in empty chest slots; chunking one stack at a time (`Mathf.Min(want, stack)`) prevented silent stack corruption.
5. **Protocol version alone hid stale guest builds during co-op testing:**
   - Because `Hello`/`HelloAck` initially checked only `ProtocolVersion == 1`, a guest running an older build still showed `"co-op sync active"` while silently ignoring newly added `QuickDepositRes` fields. Fixed in `fa9f1c1` by auto-stamping `0.1.1+b<N>.<sha>`, exchanging `DisplayVersion` in `Hello`/`HelloAck` with mismatch toasts, and adding a live `STATUS` header to the **QoL** Settings tab.
6. **The 3-second remote-close settle window caused self-inflicted lag for guests:**
   - When a guest edited a chest, closed it, and immediately hit `G`, the host treated them as a remote closer and skipped that chest for 3s (`"Nothing to deposit nearby"` until t = 3s). Fixed in `d1cd573` with `NearbyChests.SettleFor(remote)` — since `Message_Storage_Close` and `ModNet` share reliable FIFO `Channel_Game`, a request from the closer follows their earlier sends. The bypass also assumes close retries have stopped. Verify retry ordering and a simultaneous reopen before reusing it.
7. **Windows zip backslash separators broke Linux `unzip && ...` chains:**
   - .NET's `ZipFile.CreateFromDirectory` on Windows emitted `\` path separators, making Arch Linux `unzip` warn and exit `1`. Using explicit POSIX `/` entry names (`CreateEntryFromFile(..., "RaftQoL/RaftQoL.dll")`) fixed clean Linux extraction.
