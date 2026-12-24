<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# REminiscence2 project map

[Home](../README.md) · [Player manual](../manual.md) · [Editor guide](../editor/README.md) · [Build guide](BUILDING.md) · [Format reference](formats/README.md)

This map describes the **source checkout** from 1.82 onward. The
[1.81 source tree](https://github.com/b0realis/REminiscence2/tree/cfe65a8c65a91aecd41111684b808aa59489c206)
has the engine files at the root. Downloaded player packages have their own
[launchers and asset locations](RELEASES.md).

## Repository tree

```text
REminiscence2/
|-- README.md                Start here for downloads, controls and screenshots
|-- manual.md                Player guide and command reference
|-- LICENSE                  GNU GPL v3 text
|-- CREDITS.md               Authors and contributors
|-- CHANGELOG.md             Project history
|-- fb.cfg                   Compatibility settings copied into the build
|-- play-local.sh            Launch the game or Systems Lab
|-- edit-local.sh            Open an editable copy of an example
|-- play-movies-local.sh     Browse and play extracted Sega CD movies
|-- upscale-movies-local.sh  Run the offline movie restoration tools
|-- CMakeLists.txt           Build options, targets and source lists
|-- Makefile                 Unix shortcuts for the CMake build
|
|-- src/                     Game player and engine
|   |-- version.h            Shared player, editor and package version
|   |-- app/                 Entry point, command-line help and runtime paths
|   |-- audio/               Mixer, music players, synthesis and effects
|   |-- cinematics/          Polygon scenes, SEQ and Sega CD movie playback
|   |-- core/                Shared types, edition traits and configuration
|   |-- game/                Game loop, collisions, actor scripts and weapons
|   |-- io/                  File access, byte readers and decompression
|   |-- platform/            SDL, input, controllers and display modes
|   |-- resources/           Asset discovery, archives, decoders and tables
|   |-- saves/               Slots, compatibility checks, autosaves and rewind
|   |-- ui/                  Title menu, QoL overlay, preferences and key map
|   `-- video/               Sprites, palettes, scaling and screen capture
|       `-- scalers/xbr/     xBRZ filter, adapter and original notice
|
|-- editor/                  Desktop editor and shared custom content runtime
|-- examples/editor/         Editable projects with relative media paths
|   |-- workshop/            First room and layers
|   |-- module-lab/          Connected interactables
|   |-- systems-lab/         Five-room playable campaign and design notes
|   `-- campaign/            Branching routes and story stages
|-- docs/                    Guides, release notes, research and validation
|   |-- formats/             File formats and decoder references
|   |-- manual/              Player guide provenance
|   |-- reference/           Research notes and indexes
|   |-- screenshots/         Gallery, movement collage and laser loop
|   `-- upstream/            Original README and change history
|-- localization/ru/         Inherited Russian text and conversion script
|-- tools/                   Extraction, movies, validation and release tools
|   `-- movie_recipes/       Reproducible restoration settings
|-- tests/                   Engine, editor, CLI and packaging tests
|   `-- fixtures/            Small inputs for tests without game data
|-- cmake/                   Dependency setup and test registration
|-- packaging/               Distribution manifests and dependency versions
|   |-- android/             Quest Gradle project and flat-panel launcher
|   |-- desktop/             Platform launchers and asset instructions
|   |-- icons/               Application icon and provenance
|   `-- licenses/            Compiler runtime notice
|-- third_party/             Bundled dependencies and their notices
|   |-- editor/              JSON and image decoding
|   |-- imgui/               Dear ImGui and SDL backends
|   |-- nuked-opl3/          OPL3 synthesis
|   `-- stb_vorbis/          Vorbis decoder
|-- .github/workflows/       Continuous integration and release builds
|-- .clang-format            C++ formatting
|-- .gitattributes           Archive exclusions and imported file rules
|-- .gitignore               Local and generated file exclusions
`-- AGENTS.md                Repository conventions
```

## Where to start a change

| Task | Start here | Check your work |
| --- | --- | --- |
| Add a command-line option | [Argument handling](../src/app/main.cpp) and [help text](../src/app/cli_text.cpp) | [CLI tests](../tests/cli.cmake) and the [command reference](../manual.md#command-reference) |
| Trace a room transition or a shot | [Game loop](../src/game/game.cpp), [actor instructions](../src/game/piege.cpp), [collisions](../src/game/collision.cpp) and [weapon effects](../src/game/game_weapon.cpp) | [Combat tests](../tests/weapon_combat.cpp) |
| Add a setting | [Preferences](../src/ui/settings.h), [storage](../src/ui/settings_store.cpp), [overlay](../src/ui/settings_overlay.cpp) and [engine integration](../src/game/game_settings.cpp) | [Settings tests](../tests/settings_tests.cpp) and [settings guide](SETTINGS.md) |
| Follow a save through loading | [State serialization](../src/game/game.cpp), [slot checks](../src/saves/save_catalog.cpp) and [autosave storage](../src/saves/progress_store.cpp) | [Progress tests](../tests/progress_tests.cpp) |
| Recognize another data layout | [Edition discovery](../src/resources/asset_library.cpp), [resource loading](../src/resources/resource.cpp) and [file lookup](../src/io/fs.cpp) | [Asset tests](../tests/asset_library_tests.cpp) and [asset guide](ASSETS.md) |
| Change a filter or fullscreen mode | [Scalers](../src/video/scaler.cpp), [display modes](../src/platform/display_modes.cpp) and [SDL presentation](../src/platform/systemstub_sdl.cpp) | [Scaler tests](../tests/scaler_tests.cpp) and [display tests](../tests/display_tests.cpp) |
| Study an editor puzzle | [Systems Lab](../examples/editor/systems-lab/README.md), [node definitions](../editor/content.h) and [signal execution](../editor/graph_runtime.cpp) | [Lab walkthrough](../tests/systems_lab_tests.cpp) and [module guide](EDITOR_MODULES.md) |
| Edit an original puzzle | [Puzzle grouping](../editor/native_modules.cpp), [rules](../editor/native_logic.cpp) and [live updates](../editor/native_live.cpp) | [Native campaign guide](NATIVE_CAMPAIGN_MODULES.md) and [native tests](../tests/editor_native_tests.cpp) |
| Change a story or campaign route | [Campaign model](../editor/campaign.h), [workspace](../editor/campaign_ui.h) and [playback](../editor/campaign_player.cpp) | [Campaign guide](CAMPAIGN_EDITOR.md) and [player tests](../tools/check_campaign_player.py) |
| Work on movies | [Browser](../tools/play_cutscenes.py), [catalog](../src/cinematics/cutscene_tool.cpp), [MCD decoder](../src/cinematics/mcd_player.cpp) and [exporter](../tools/export_mcd.cpp) | [Playback guide](CUTSCENE_PLAYER.md) and [upscaling guide](../tools/MOVIE_UPSCALING.md) |

## How the programs fit together

```text
reminiscence2              reminiscence2-editor
      |                            |
      +-------------+--------------+
                    |
           reminiscence2_content       editor/    Rooms, modules, campaigns
                    |
           reminiscence2_engine        src/       Simulation, assets, SDL
                    |
           SDL2, zlib, ImGui and media libraries
```

The [player](../src/app/main.cpp) and [editor](../editor/main.cpp) have separate
entry points. Both link the content runtime so players can open custom projects
without installing the editor. The editor can run a custom room internally.
For a full campaign or native playtest, it launches the player beside it.
The optional `reminiscence2-export-mcd` target links the engine directly.

Add compilation units to the relevant target in [CMakeLists.txt](../CMakeLists.txt).
Register tests in [cmake/tests.cmake](../cmake/tests.cmake). Use
[the version helper](../tools/bump_version.py) for a delivered patch.
The [build workflow](../.github/workflows/build.yml) runs on pushes.
The [release workflow](../.github/workflows/release.yml) runs separately.

## Local files

The four root launchers use the Apple Silicon development layout below.
The [build guide](BUILDING.md) also covers other platforms and build directories.

```text
REminiscence2/
|-- build/package-arm64/     Local player, editor and optional movie exporter
|-- build/dist/              Generated release archives
|-- .local/assets/           Prepared data, one directory per edition
|-- .local/editor-projects/  Working copies with your edits
|-- .local/movie-tools/      Optional restoration environment and models
`-- upscaled/                Restored movies
```

These paths stay out of Git. The editor launcher copies a template on first
use and reopens the working copy on later runs. Keep your work in
`.local/editor-projects/` or another folder you back up. The player normally
keeps saves in [per-user storage](../manual.md#keep-your-progress).
