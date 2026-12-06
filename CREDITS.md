# Credits

Everything `qol-craft` builds on, learned from, or benchmarks against, with licences and what is actually in this repository. Our own documentation, skills, and scripts are MIT ([LICENSE](LICENSE)).

## Engineering & Modding Influences

| Source | Author | Licence | What is in this repository |
|---|---|---|---|
| [upgrade-planner](https://github.com/rolfwessels/upgrade-planner) (*Oxygen Not Included*), plus [`init-stack`](https://github.com/rolfwessels/init-stack) & [`skillsync`](https://github.com/rolfwessels/skillsync) | Rolf Wessels | MIT | **No source code copied.** Primary inspiration for our pure-logic linked-file test pattern, evidence-to-claim verification discipline, HTML UI prototyping, license hygiene, modular repo-local agent skill layout, and future templating/skill-sync options. |
| [raft-qol](https://github.com/red-socket/raft-qol) (*Raft*) | red-socket & contributors | GPL-3.0 | **No GPL source code copied.** Upstream mod on which our live co-op fork ([`kinggs/raft-qol`](https://github.com/kinggs/raft-qol), `fix/mp-correctness`, GPL-3.0) was tested; architectural lessons and high-level patterns are documented in [`field-notes/raft-qol.md`](field-notes/raft-qol.md). |

## UX & Multiplayer Architecture References

Game designs, modding APIs, and community mods studied for [`catalog/qol-catalog.md`](catalog/qol-catalog.md) and [`architecture/multiplayer-patterns.md`](architecture/multiplayer-patterns.md) (read/observed for behavior and public architecture; **no game assets, DLLs, decompiled code, or third-party mod code** are included here):

- **Vanilla UX standouts:** *Grounded*, *Terraria*, *Core Keeper*, *Factorio*, *Abiotic Factor*, *Enshrouded*, *Stardew Valley*, *V Rising* (1.1).
- **Community modding ecosystems & mods studied:** *Valheim* (BepInEx, `ZRoutedRpc`, `ServerSync`, *AzuCraftyBoxes*, *QuickStackStore*), *Minecraft* (Fabric, NeoForge, *QuickStack & Craft*, *Quark*, *Tom's Simple Storage*, *Sophisticated Storage*), *Stardew Valley* (SMAPI `IMultiplayerHelper`, `NetMutex`), *Terraria* (tModLoader `ModPacket`), *Don't Starve Together* (`SendModRPCToServer`), and *Project Zomboid* (`sendClientCommand`).

## Trademarks

All game titles, engines, and mod loader names are trademarks of their respective owners, used here solely to identify ecosystems and references. This project is independent and not affiliated with or endorsed by any game studio.

## If We Missed a Credit

Open an issue if attribution is missing or a licence note is inaccurate and we will fix it promptly.
