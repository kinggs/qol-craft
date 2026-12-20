# Live launch plan for Planet Crafter and QoL-Craft Raft

Status checked December 20, 2026. The two launch tracks can move independently. Record live results against the exact artifact on each game's acceptance issue.

| Track | Current state | Next action |
| --- | --- | --- |
| Planet Crafter | PR #1 is open at `3be1931`. The preserved `0.3.2+b7.3be1931` candidate has automated evidence. Live graduation is pending. | Review the Raft feedback for applicable gaps, make one focused follow-up pass if needed, then run the live card. [PR #1](https://github.com/kinggs/qol-craft-planet-crafter/pull/1) · [Graduation #8](https://github.com/kinggs/qol-craft/issues/8) |
| Raft | Renamed to `kinggs/qol-craft-raft`. Main at `0e530d6` includes merged public-development and release preparation in #21. The `v0.2.0-rc.1` ledger is blank. | Reproduce the guest crafting report first, then follow the remaining reports and engineering gates. Complete source publication on its own checklist. Cut a candidate after resolving release blockers. [Roadmap](https://github.com/kinggs/qol-craft-raft/blob/main/docs/Roadmap.md) · [Playtest reports #20](https://github.com/kinggs/qol-craft-raft/issues/20) · [Acceptance #19](https://github.com/kinggs/qol-craft-raft/issues/19) |

## Feedback and final Planet Crafter pass

Use the Raft [engineering feedback](https://github.com/kinggs/qol-craft-raft/blob/0e530d63575ae4c83156c03ddbdb533b386e8cdd/docs/history/qol-craft-feedback.md) and [quality review](https://github.com/kinggs/qol-craft/issues/8#issuecomment-7796632809). For each lesson, record the source, revision, evidence and disposition. Keep taking in findings from the open-source implementation, including contributor setup, artifact verification and publication. Apply changes in Planet Crafter where the same problem exists. Check input ownership and focus after reopening menus, whether regression assertions detect the intended failure, and payment, replay and save recovery. Use a second pass only if a distinct blocker warrants it.

The preserved Planet Crafter ZIP is `qol-craft-planet-crafter-0.3.2+b7.3be1931.zip`, SHA-256 `802da324c93e6ed10f33860c6787179825bd6dbebc49a0c73b3211c1590a2d8d`. Transfer it from the original `dist/` if testing that revision on another machine. If the candidate changes, use a new evidence record. Follow the [pinned test card](https://github.com/kinggs/qol-craft-planet-crafter/blob/3be1931157e71050964cac8d904678d63f5f3885/docs/Testing.md).

## Acceptance and release

- **Planet Crafter:** Run the interactive card, vanilla reload and Windows/Proton co-op matrix on a disposable save. Record results in PR #1 and graduation #8. Merge after acceptance, verify the exact release artifact from the integrated revision, publish with install and rollback notes, and close #8 against its recorded criteria.
- **Raft:** Use [the current verification ledger](https://github.com/kinggs/qol-craft-raft/blob/main/docs/Testing.md), [release guide](https://github.com/kinggs/qol-craft-raft/blob/main/docs/RELEASING.md) and [acceptance #19](https://github.com/kinggs/qol-craft-raft/issues/19). Keep guest transfers disabled by default. Resolve [payment and recovery #2](https://github.com/kinggs/qol-craft-raft/issues/2) and track [performance evidence #16](https://github.com/kinggs/qol-craft-raft/issues/16) separately. Preserve the old mod and corresponding save, profiles and sidecars through cutover. Earlier live observations belong to their original artifacts. [Historical evidence](https://github.com/kinggs/qol-craft-raft/blob/main/docs/history/Testing.md)
- **Both:** Record the final commit, tag, ZIP and DLL hashes, game and loader versions, platform and role, observed results and release link. Close issues whose criteria have passed. Keep explicit follow-ups for deferred scope.

## Shared knowledge after launch

1. Fold the verified lessons into the catalog, architecture, playbooks and skill. Keep game-specific decisions in the game repo and link their evidence. Include the open-source release lessons once exercised.
2. **Simplify once.** Give each rule one home. Remove repeated checklists and superseded instructions while keeping the field records accessible.
3. **Simplify again.** Use the shorter workflow from a clean checkout. Remove steps that add neither a decision nor evidence. Confirm the release gates are still easy to find and run.
4. **Pilot automation.** Start with one stable task such as verifying an artifact record from the existing ZIP and metadata. Compare elapsed time, model calls and upkeep against the manual run. Use versioned, reviewed copies as the provisional default. Evaluate a repo template for repeatable scaffolding and an updater only when existing repos repeatedly need the same changes. Record maintainer preferences on audience, routine checks and upgrades before standardizing a template.

Research inputs: [Rolf's .NET starter](https://github.com/rolfwessels/template-dotnet-core-console-app), [Init Stack](https://github.com/rolfwessels/init-stack), [GitHub repository templates](https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-repository-from-a-template), and [Copier updates](https://copier.readthedocs.io/en/stable/updating/).
