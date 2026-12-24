<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# REminiscence2 1.83 — instant laser hits and a guide to the code

Want to see how a shot hits its target, how a room transition works or how a
switch opens a door? The [project map](PROJECT_MAP.md) takes you from each of
those questions to the relevant source files and tests.

![Conrad walks, runs, jumps, rolls, hangs, climbs, aims and fires](screenshots/conrad-in-motion-1.83.png)

## What changed since 1.81

- The laser now reaches the target on the same frame the pistol registers a
  hit. It fades at the impact point as the enemy recoils. All five colours
  keep the original damage, aim and firing rate.
- The [movement gallery](screenshots/README.md) shows twelve poses in the
  Amiga jungle, including both long jumps and two stages of a roll.
- The engine now lives in eleven directories under `src/`. The root keeps
  the launchers, manual, build entry points and project information.
- The [ASCII tree](PROJECT_MAP.md#repository-tree) shows where the player,
  editor, example projects, translations, dependencies and build tools live.
  The [code guide](PROJECT_MAP.md#where-to-start-a-change) links features to tests.
- The Unix Make shortcuts use the same source lists as CMake. See the
  [build guide](BUILDING.md) to compile the player, editor or both.
- **Your 1.81 saves, controls, launchers and game data paths still work.**
  This update keeps gameplay and save formats unchanged.

## Try it in the player

Open **F10 → Enhancements → Pistol style → Laser** for the optional beam.
Watch the hit in slow motion. The beam reaches the mutant before it moves.

![Orange laser shot in a staged Amiga encounter, shown in slow motion](screenshots/laser-pistol-1.83.gif)

**Ctrl+S** and **Ctrl+L** save and load during play. Use **Esc**, **F10** or
controller **Start** to browse slots, adjust presentation and controls or
enable rewind under **Session**. The player reads native save formats 2–5
and writes format 5. Keep separate backups if you still play builds before 1.81.

## Try it in the editor

Open [Conrad Systems Lab](../examples/editor/systems-lab/README.md) in the
desktop editor. Follow the moving target's signal to the hit lamp, run the
module, then play the room and fire at the plate.

| Shooting gallery | Moving target module |
| :---: | :---: |
| ![Shooting gallery and hit indicator](screenshots/lab-gallery-1.81.png) | ![Target, carriage and hit lamp nodes](screenshots/editor-moving-target-1.81.png) |

The jungle captures are from 1.83 and the editor examples are from 1.81. See the
[save and rewind notes](RELEASE_NOTES_1.81.md) and
[editor and campaign overview](RELEASE_NOTES_1.80.md) for earlier features.

## Pick a download

| Platform | Package |
| --- | --- |
| Windows x64 | `win64.zip` |
| Linux x64 | `linux64.tar.gz` |
| Steam Deck | `steamdeck.tar.gz` |
| Apple Silicon Mac | `macos-arm64.dmg` for the player or `macos-arm64.zip` for both tools |
| Intel Mac | `macos-x86_64.dmg` for the player or `macos-x86_64.zip` for both tools |
| Quest arm64 | Signed flat-panel APK or the ZIP with the Linux ADB helper |
| Build from source | `source.tar.gz` with pinned SDL2 and zlib sources |

Desktop ZIP and tar packages include the separate visual editor and Systems
Lab. Supply [your own game data](ASSETS.md) in the provided `assets` folder,
one subfolder per edition. Mac app users can also use
`~/Library/Application Support/REminiscence2/assets`. The Mac apps are ad-hoc
signed and lack Apple notarization. Physical Steam Deck and Quest playtests
and original Macintosh game data remain unverified.

Use `SHA256SUMS` to check the ten downloads. The
[GitHub release](https://github.com/b0realis/REminiscence2/releases/tag/v1.83)
records the build and verification details.

[Player manual](../manual.md) · [Editor guide](../editor/README.md) · [Gallery](screenshots/README.md)

With thanks to Delphine Software and everyone who has kept Flashback playable.
