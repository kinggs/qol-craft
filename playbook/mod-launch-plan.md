# Live launch plan for Planet Crafter and MIT Raft

Start here on the playtest machine. On December 15, 2026 both builds had automated evidence. Planet Crafter can start live verification. Raft needs an engineering hardening pass before the full multiplayer acceptance run. The recorded evidence does not yet support a launch or a Raft cutover. The [cross-game handoff](https://github.com/kinggs/qol-craft/issues/8#issuecomment-7726451435) records the source, available artifacts and known risks.

## Current handoff · December 17

Raft's original PR stack is already merged. The latest observed Raft main was [`eacc30c`](https://github.com/kinggs/qol-craft-raft-try1-claude/commit/eacc30c1c77933d297335e5965875762e6b12f4b). Remaining work is in progress. At handoff, record the final source revision, its verification result and the exact candidate hashes. The Raft ZIP below is historical. Settings search and caret visibility were spot-checked on b27, which has its own test record. Read the [quality review update](https://github.com/kinggs/qol-craft/issues/8#issuecomment-7796632809) and the final Raft handoff before assigning release status.

1. Reconcile feedback across the Raft test record, quality review, PRs and both tracking issues. For each finding record evidence, product decision or code/test action, and destination. Resolve conflicts using the latest verified revision. Keep earlier evidence attached to its build.
   Keep intake open while Raft's open-source implementation is in progress. Capture concrete publishing, contributor setup, docs, licensing/attribution and distribution lessons as the work produces evidence. Link the relevant PR or artifact and record whether the finding is a verified practice, a game-local choice or a candidate to validate. Review these findings at the final Raft handoff and again before the shared simplification passes.
2. Review Planet Crafter PR #1 against the resulting checklist. Start with native input ownership and Escape/focus/reopen behavior, test assertions that catch their intended regression, and authority, payment and recovery evidence. Use a second session if the first pass finds a distinct multiplayer or save blocker. Adopt game-specific UI or performance changes when Planet Crafter has a demonstrated need.
3. Test both final artifacts using their mod-local cards. Update each issue with the result, then merge and release against the recorded gates.
4. After both launches, fold each verified lesson into its owning guide or check. First simplify by consolidating duplicate guidance and retiring superseded instructions. Simplify again by running the shortened workflow from a clean checkout and trimming steps that add no decision or evidence. Keep the source records available.
5. After both simplification passes, pilot one deterministic step with a versioned input and an explicit pass/fail result. Compare it with the manual baseline before adopting it in both repos. The audience, workflow trade-offs and upgrade policy are pending maintainer input.

## 1. Preserve the candidate artifacts and prepare the playtest machine

| Mod | Candidate ZIP | ZIP SHA-256 | Committed test record |
| --- | --- | --- | --- |
| Planet Crafter | `qol-craft-planet-crafter-0.3.2+b7.3be1931.zip` | `802da324c93e6ed10f33860c6787179825bd6dbebc49a0c73b3211c1590a2d8d` | [Testing.md at 3be1931](https://github.com/kinggs/qol-craft-planet-crafter/blob/3be1931157e71050964cac8d904678d63f5f3885/docs/Testing.md) |
| MIT Raft | `qol-craft-raft-try1-claude-0.1.2+b17.f65ddb1.zip` | `140bce05f2f2c9524077d7657e8b5cabfd0f38caa2af1d7476e334d8c15b31c6` | [Testing.md at 8265560](https://github.com/kinggs/qol-craft-raft-try1-claude/blob/8265560b85596764aa1a471dd5ee3af676e28428/docs/Testing.md) |

Both files were checked in their original local `dist/` folders against the hashes above. Transfer the ZIPs through a private channel before switching machines. Git clone gives you the source and test cards. These ZIPs are local artifacts. Preserve them and verify hashes after copying and on every modded peer:

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath '<path to candidate ZIP>'
```

Fetch the three repos from GitHub. Install or verify the game and loader versions in the linked cards. Back up the original saves, use distinct test worlds with separate writeback identities, and load only one version of each mod. For Raft, preserve the fork ZIP, the pre-cutover save, and sidecars. Follow the pinned testing record for rollback. The README inside the Raft candidate gives older sidecar deletion advice.

## 2. Record live evidence in dedicated mod sessions

### Planet Crafter

Start on `graduation/offline-audit` in [PR #1](https://github.com/kinggs/qol-craft-planet-crafter/pull/1). The recorded candidate passed 204 tests and audited 48 patch classes. The negative control failed on the named missing target as expected.

1. Run the interactive card with the correct BepInEx loader and a Standard clone with Free Craft off. Check startup stamp and Options, locker shortcuts and rebinding, craft counts and debit, valid/invalid building, gauges and recipe pinning. Return to menu, reload and repeat representative actions.
2. Run Stage C with the loader disabled. Run Stage D with Windows/Proton host swaps, a vanilla peer, watcher close/reopen, two guests contending for the final item and slot, payment, retries, and reconnect/save notice and relocation checks. See the pinned card for edge cases.
3. Commit the matrix and log excerpts in the mod repo and link the result on [graduation issue #8](https://github.com/kinggs/qol-craft/issues/8). It stays open until the required checks and launch disposition are recorded.

### MIT Raft

Use the final Raft handoff and current main in a dedicated Raft session. Preserve the existing ZIP as the baseline. Its binary came from `f65ddb1` and the report records 1,038 tests and 57 patch methods. Earlier live passes apply to earlier artifacts.

**Hardening evidence before full multiplayer testing.** Review the current implementation and final handoff for full-backpack deferred credits across disconnect and rollback, and guest journal account ownership and save/recovery timing. Add regression cases for delayed craft callbacks after closing and reopening the same recipe, and prove final debit precedes the first gameplay effect. Verify callback handling and journal timing with deterministic failure cases. Decide explicitly whether manual tank extraction is acceptable for launch. If automatic extraction is required, implement and test it before freezing the candidate. Keep #2 open. Run full verification and stamp a new candidate. Record its exact commit, ZIP and DLL SHA-256. Use that new candidate for the full live matrix below.

1. Verify clean install, Options and stamps, restock and protection rules, sort, compass and raft marker, and hold collection/refill. Check every refuel device that matters to the group and the claimed coverage. Verify build and Fortify cancellation/reselect and repeat patched actions after menu return.
2. Guest transfers stay off by default. Enable them only on the clone for the test cases. Run mixed-peer checks and a Windows host plus Proton guest plus second guest. Race for the last item and slot. Check exact debit before effect, duplicate and lost replies, reconnect, save/reload, and vanilla reload. Finish with a normal co-op session on the same ZIP and compare both inventories and the saved world.
3. **Cutover blocker:** resolve and verify full-backpack deferred credits that can be lost on leave or survive rollback. Review same-recipe reopen, account-bound journals and guest write-ahead timing. Record the accepted missing-host-sidecar refund exception. A two-player pass supports only two-player evidence. Agree explicitly with Kenny before releasing a narrower feature set as the replacement.
4. Commit the evidence and link it on [Raft issue #2](https://github.com/kinggs/qol-craft-raft-try1-claude/issues/2). Keep the old fork available through acceptance. Restore guest transfer defaults after clone testing.

For either mod, record game build, loader, commit, ZIP and DLL hashes, OS and role, steps, expected and observed results, inventory counts where relevant, and logs. Status is pass, fail or pending. If the ZIP or binary changes, start a new artifact record and rerun the affected gates.

## 3. Merge, release, close

- **Planet Crafter:** update and review PR #1 with live results. Merge after the graduate candidate passes. Verify the merged source and build a stamped release candidate from `main`. If the new candidate is different, record its identity and verify it before promoting it. Publish the ZIP with compatibility, install, test and rollback notes once release visibility is agreed. Close #8 after the result and release link are recorded.
- **Raft:** The original stacked PRs are merged. Review any final follow-up against current main, attach the acceptance results, and verify the stamped release candidate from the integrated revision. Close #2 after cutover blockers and required live cases pass, or after Kenny explicitly agrees a narrower release and the remaining work has named follow-ups.
- **Both:** record the final main SHA, tag, ZIP hash, test record and release link. Keep repository visibility unchanged until Kenny chooses public or private distribution. Remove merged feature branches only after confirming their work is on main and no stacked PR depends on them. The old Raft live-fix branch is already merged.
- **Shared knowledge:** open a final `qol-craft` PR after live evidence is recorded. Link both mod releases and test cards. Put defaults and player behavior in the catalog, payment and recovery invariants in architecture, and verification/artifact practices in the playbooks and skill. Extract shared executable tooling only after equivalent implementation and stable interfaces are demonstrated. Keep game hooks, manifests and packaging adapters game-local.

## Verified lessons ready to reuse

- Build gates should prove they reject a named invalid patch target. Preserve the inspected assembly inputs and separate static target resolution, startup attachment and interactive lifecycle evidence.
- Test the last debit against the first gameplay effect. Staging and eventual reconciliation provide different evidence. Stress replay after restock, newer operations arriving during callbacks, both replies lost and recovery against both inventories and the saved world.
- A failed sidecar replacement should preserve the previous durable file. Treat full-backpack deferred credits, write-ahead timing and account isolation as separate cases.
- Treat an explicit restock action and automatic pull-only replenishment as distinct behaviors. Preserve explicit overrides and verify category ranking and protection with real game items.
- Release evidence belongs to an exact artifact and role matrix. Check the full build stamp across the ZIP, DLL, Options, logs and handshake. Document loader and rollback instructions alongside the candidate.
