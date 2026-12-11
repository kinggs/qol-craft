# Credits

Everything `qol-craft` builds on, learned from, or benchmarks against, with licences and what is actually in this repository. Our own documentation, skills, and scripts are MIT ([LICENSE](LICENSE)).

## Engineering & Modding Influences

| Source | Author | Licence | What is in this repository |
|---|---|---|---|
| [upgrade-planner](https://github.com/rolfwessels/upgrade-planner) (*Oxygen Not Included*), plus [`init-stack`](https://github.com/rolfwessels/init-stack) & [`skillsync`](https://github.com/rolfwessels/skillsync) | Rolf Wessels | MIT | **No source code copied.** Primary inspiration for our pure-logic linked-file test pattern, evidence-to-claim verification discipline, HTML UI prototyping, license hygiene, modular repo-local agent skill layout, and future templating/skill-sync options. |
| [raft-qol](https://github.com/red-socket/raft-qol) (*Raft*) | red-socket & contributors | GPL-3.0 | **No GPL source code copied.** Upstream mod on which our live co-op fork ([`kinggs/raft-qol`](https://github.com/kinggs/raft-qol), `fix/mp-correctness`, GPL-3.0) was tested; architectural lessons and high-level patterns are documented in [`field-notes/raft-qol.md`](field-notes/raft-qol.md). |
| [qol-craft-planet-crafter-try1-gemini](https://github.com/kinggs/qol-craft-planet-crafter-try1-gemini) (*The Planet Crafter*) | Kenny Inggs & contributors | MIT | Experimental Stage 1 Attempt #1 dry run built from `qol-craft`; concrete Unity 6, NGO, UI cloning, and logistics lessons are harvested in [`field-notes/planet-crafter-try1.md`](field-notes/planet-crafter-try1.md). |
| [try2-codex](https://github.com/kinggs/qol-craft-planet-crafter-try2-codex), [try2-gemini](https://github.com/kinggs/qol-craft-planet-crafter-try2-gemini), [try2-claude](https://github.com/kinggs/qol-craft-planet-crafter-try2-claude) (*The Planet Crafter*) | Kenny Inggs & contributors | MIT | Experimental Stage 1 Attempt #2 parallel multi-agent bake-off runs built from `qol-craft@0ef7ef0`; side-by-side results, 11 harvested lessons, and verbatim prompts are documented in [`field-notes/planet-crafter-try2.md`](field-notes/planet-crafter-try2.md). |
| [QuickStackStore](https://github.com/Goldenrevolver/QuickStackStore) (*Valheim*) | Goldenrevolver & contributors | MIT | **No source code copied.** Behavioral reference for unified Quick Stack + Restock + `Alt+Click` slot favoriting documented in [`catalog/reference-implementations.md`](catalog/reference-implementations.md). |
| [Inventory-Profiles](https://github.com/blackd/Inventory-Profiles) (*Minecraft*) | blackd & contributors | AGPL-3.0 | **No AGPL source code copied (design study only).** Behavioral reference for `Alt+Click`/`K` slot locking, refill toggles, and bypass modifiers documented in [`catalog/reference-implementations.md`](catalog/reference-implementations.md). |
| [ThePlanetCrafterMods](https://github.com/akarnokd/ThePlanetCrafterMods) (*The Planet Crafter*) | akarnokd (David Karnok & contributors) | Apache-2.0 | **No source code copied.** Clean-room architectural and UX study of Unity 6 / BepInEx 5 patterns (`HarmonyIntegrityCheck`, `StoreByDemand`, metadata sub-keying, batch-select redraw suppression, client-only HUD/anti-accident ergonomics, and save-hijacking / post-placement payment anti-patterns) documented in [`catalog/reference-implementations.md`](catalog/reference-implementations.md). |
| [PlanetCrafterMods](https://github.com/mcnicki2002/PlanetCrafterMods) (*The Planet Crafter*) | mcnicki2002 (Nicolas Schäfer & contributors) | Apache-2.0 | **No source code copied.** Clean-room behavioral study of `QoLMoveContainers`, `QoLAutoLogistics`, `UiConfineMouse`, `ToolInfoExtractor`, and the `Nicki0Lib.SaveState` synthetic-container anti-pattern in [`catalog/reference-implementations.md`](catalog/reference-implementations.md). |
| [PlanetCrafterMods](https://github.com/John-K/PlanetCrafterMods) (*The Planet Crafter*) | John-K (John Kelley) | MIT | **No source code copied.** Clean-room study of debounced `Config.SettingChanged` live-apply + `DefaultValue` revert (`MachineOptimizerTweak`) in [`catalog/reference-implementations.md`](catalog/reference-implementations.md). |

## UX & Multiplayer Architecture References

Game designs, modding APIs, and community mods studied for [`catalog/qol-catalog.md`](catalog/qol-catalog.md), [`catalog/reference-implementations.md`](catalog/reference-implementations.md), and [`architecture/multiplayer-patterns.md`](architecture/multiplayer-patterns.md) (read/observed for behavior and public architecture; **no game assets, DLLs, decompiled code, or third-party mod code** are included here):

- **Vanilla UX standouts:** *Grounded*, *Terraria*, *Core Keeper*, *Factorio*, *Satisfactory*, *Abiotic Factor*, *Enshrouded*, *Stardew Valley*, *V Rising* (1.1).
- **Community modding ecosystems & mods studied (or queued for clean-room Phase 2 study in [`ROADMAP.md`](ROADMAP.md)):** *The Planet Crafter* (BepInEx 5, Unity Netcode for GameObjects, *ThePlanetCrafterMods*, `mcnicki2002/PlanetCrafterMods`, `John-K/PlanetCrafterMods`, plus public Nexus/Thunderstore UX benchmarks *Smart Deposit*, *Container Auto Deposit*, *StorageCapacityDisplay*, *PlayerInventoryStacks*), *Valheim* (BepInEx, `ZRoutedRpc`, `ServerSync`, *AzuCraftyBoxes*, *QuickStackStore*), *Minecraft* (Fabric, NeoForge, *QuickStack & Craft*, *Quark*, *Inventory Profiles Next*, *Tom's Simple Storage*, *Sophisticated Storage*), *Stardew Valley* (SMAPI `IMultiplayerHelper`, `NetMutex`, plus Phase 2 clean-room design-study candidates *UI Info Suite 2*, *Lookup Anything*, *NPC Map Locations*, *Data Layers*, *Better Chests*, *Chests Anywhere*, *Automate*), *Terraria* (tModLoader `ModPacket`), *Don't Starve Together* (`SendModRPCToServer`), and *Project Zomboid* (`sendClientCommand`).

## Trademarks

All game titles, engines, and mod loader names are trademarks of their respective owners, used here solely to identify ecosystems and references. This project is independent and not affiliated with or endorsed by any game studio.

## If We Missed a Credit

Open an issue if attribution is missing or a licence note is inaccurate and we will fix it promptly.
