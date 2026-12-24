# REminiscence2

**Play Flashback on a modern machine. Open its levels in a visual editor and see how they work.**

[Download v1.81](https://github.com/b0realis/REminiscence2/releases/tag/v1.81) ·
[Player manual](manual.md) · [Editor walkthrough](editor/README.md) ·
[Build from source](docs/BUILDING.md) · [Project map](#project-map) · [Gallery](docs/screenshots/README.md)

![Conrad draws the optional orange laser pistol, fires across the jungle and holsters it again](docs/screenshots/laser-pistol-1.81.gif)

*A staged combat test with Amiga data, shown in slow motion. Try **F10 → Enhancements → Pistol style → Laser**.
The beam stops where the original shot hits. Damage and firing speed stay the same.*

REminiscence2 is a community tribute to Delphine Software's 1992 *Flashback*
and to everyone who kept it playable. The player runs your original game data.
The separate desktop editor lets you trace a switch to its door, change the
puzzle and play it from the room you're working on.

**[What changed in 1.81](docs/RELEASE_NOTES_1.81.md)** — Save just as you
fire, then load. The hit still lands. Loading and rewinding also preserve
the time left on damage protection and the order of overlapping actors.
The player keeps its 30 Hz rhythm through small timing variations, and you
can now save and restore a paused room playtest in the editor.

## Download

| Platform | Player and editor | Player only |
| --- | --- | --- |
| Windows x64 | [ZIP][win] | — |
| Linux x86-64 | [tar.gz][linux] | — |
| Steam Deck | [tar.gz][deck] | — |
| Mac with Apple Silicon | [ZIP][armzip] | [DMG][armdmg] |
| Mac with Intel | [ZIP][intelzip] | [DMG][inteldmg] |
| Meta Quest arm64 | — | [APK][apk] · [Linux ADB bundle][quest] |

[Source with pinned SDL2 and zlib][source] · [SHA-256 checksums][hashes] ·
[Release notes and build details](https://github.com/b0realis/REminiscence2/releases/tag/v1.81)

Mac apps are ad-hoc signed and lack Apple notarization. The Apple Silicon
packages were built and tested locally after GitHub could not allocate a runner.
Quest runs as a flat Android panel. Physical Quest and Steam Deck playtests
are still pending.

## Run

1. **Bring your own game files.** Put each prepared edition in its own folder
   under `assets`, for example `assets/amiga`, `assets/gog` or `assets/segacd`.
   Keep the files for each edition together. The downloads contain no playable
   Flashback data.
2. **Launch the player.** Open `reminiscence2.exe` on Windows, `play.sh` on
   Linux or Steam Deck, or `REminiscence2.app` on Mac. For a Mac DMG, drag the
   app to Applications and put your editions in
   `~/Library/Application Support/REminiscence2/assets`.
   On Quest, follow the [sideloading guide](docs/RELEASES.md#quest-flat-android-panel).
3. **Choose an edition** if the picker appears. Change it later under
   **Session → Game edition**. Watch the openings or press **Space**, a letter
   key or the left mouse button to skip the current sequence.

| Game data | How to prepare it |
| --- | --- |
| Amiga | Use unpacked files or [extract a WHDLoad archive](manual.md#amiga-whdload-preparation). |
| DOS or classic GOG | Use the [DOS resources from your installation](manual.md#gog-windows-installation-data). |
| US Sega CD | [Extract the CUE/BIN](docs/SEGA_CD.md#prepare-and-launch) for gameplay, movies, spoken dialogue and CD music. |

Automated tests cover all seven level starts with these three editions.
The Macintosh CD renderer supports 512×448 and still needs testing with
original files. See [edition support and required files](docs/ASSETS.md)
for Macintosh, PC-98 and experimental Mega Drive support.

## Conrad in motion

![Nine gameplay frames show Conrad walking, running, jumping, rolling, hanging, climbing, aiming, firing and firing from a crouch](docs/screenshots/conrad-in-motion-1.81.png)

*The jungle, Conrad Systems Lab and the alien world. These nine frames show
the original Amiga movement and pistol animations. [Practice the moves](manual.md#movement-practice).*

| Action | Default keyboard controls |
| --- | --- |
| Walk or run | **← / →** to walk, hold **Shift** to run |
| Jump or climb | **Shift + ↑** to jump, hold **↑** below a reachable ledge to climb |
| Roll | Crouch with **↓**, add a direction, then release **↓** |
| Draw or holster the pistol | **Space** |
| Fire or perform an action | **Shift** |
| Inventory and item use | **Tab** or **Backspace**, then **Enter** to use the selected item |
| Open the in-game menu | **Esc**, **F10**, controller **Start** or the on-screen **Menu** button |

### Make it yours

| Remap a key by selecting the key or its callout | Choose the pistol, beam colour and undershirt |
| :---: | :---: |
| [![Keyboard guide with colour-coded action keys and arrow labels](docs/screenshots/qol-controls-1.81.png)](docs/screenshots/qol-controls-1.81.png) | [![Enhancements showing the orange laser and original shirt colours](docs/screenshots/qol-enhancements-1.81.png)](docs/screenshots/qol-enhancements-1.81.png) |

- **Graphics** offers Classic pixels, Widescreen scenery and Smooth widescreen.
  Side scenery shows neighbouring rooms while keeping the playable area intact.
  Choose integer scaling or xBRZ at 2×–6×, and switch between windowed,
  borderless and fullscreen modes.
- **Enhancements** keeps the original pistol by default. Try Heavy / red for
  extra recoil or choose a laser in orange, red, green, blue or purple. Change
  the T-shirt under Conrad's jacket independently.
- **Audio** lets you pair one edition's gameplay with another's soundtrack.
  For example, play the Amiga levels with music from your extracted Sega CD.
- **Joypad** lets you remap buttons, adjust the dead zone and assign shortcuts.
  **Journal** and **Objectives** reveal entries and hints as you progress.

Choose **Save settings** to remember your preferences. A compact menu works
at 256×224. See the [settings guide](docs/SETTINGS.md) and
[controller bindings](manual.md#controls).

## Save anywhere during play

Use **Ctrl+S** to save and **Ctrl+L** to load during play.
You can save while Conrad is alive and under your control. Wait for movies
and dialogue to finish. Saves resume gameplay, including a shot already in
progress. Temporary visual effects and audio can restart or disappear.

| In the original campaign | How it works |
| --- | --- |
| Manual slots | Each edition has 99 per level plus a separate checkpoint. **Ctrl+PageUp / Ctrl+PageDown** changes slots. **Save / Load** lets you preview, name and protect milestones. |
| Autosaves | Three rotating saves per edition. By default the player saves every 60 active seconds, at level starts and checkpoints, and on clean exit when possible. |
| Rewind | Enable **Session → Rewind history**. Press **Ctrl+R** or pick a moment on the timeline. Up to ten minutes stay in memory until you change levels or exit. |
| Resume | Use `--continue` for the latest compatible autosave. For automatic resume across save types, enable **Session → Quicksave skips title sequence** and save settings. |

> **Before switching versions** — 1.81 reads native save formats 2–5 and writes
> format 5. Older builds cannot read the new saves. Back up your save folder
> or use a separate `--savepath` for each build.

[Save and recovery guide](manual.md#keep-your-progress) ·
[Custom campaign checkpoints](docs/CAMPAIGN_EDITOR.md#boundaries)

## Learn the editor in Conrad Systems Lab

| Calibration bay | Repair workshop | Moving-target gallery |
| :---: | :---: | :---: |
| ![Conrad on the upper deck above a training droid](docs/screenshots/lab-calibration-1.81.png) | ![Repair benches, an exoskeleton and an android](docs/screenshots/lab-workshop-1.81.png) | ![The green hit indicator lights up beside the moving target](docs/screenshots/lab-gallery-1.81.png) |

The desktop archives include the editable [five-room lab](examples/editor/systems-lab/README.md).
Try repairing R-03, cycling the airlock or shooting the moving plate from
either deck. Each hit flashes a green light. Follow the wires to see why.

1. Copy the whole `examples/editor/systems-lab` folder somewhere writable.
   Open its `project.r2project.json` in `reminiscence2-editor`.
2. In **Module Editing**, open **Vertical plate and per-hit green light**.
   Follow **Hit** from the plate to **Green pulse on every hit**. Select the
   plate, change **Round trip (ticks)** and watch the effect on your timing.
3. Choose **Game assets…** and select prepared Amiga, DOS/GOG or Sega CD files.
   Press **F5** to play here, or **Shift+F5** to start at the beginning.
   **Ctrl+S / Ctrl+L** store and restore one in-memory checkpoint during the
   room test. Stopping the test clears it.

[![Moving-target module with the plate, carriage, computer and hit lamp connected in the visual node editor](docs/screenshots/editor-moving-target-1.81.png)](docs/screenshots/editor-moving-target-1.81.png)

**Level Editing** slices room art and separates the background, playfield,
foreground, collision and ledges. **Module Placement** puts a complete mechanism
into a room. **Module Editing** connects actors, dialogue, animation and state
machines. **Campaign** links levels with branches, movies and illustrated text.

You can design custom rooms without game files. To study Delphine's seven
original levels, import your own data and inspect actor rules, messages and
connected puzzles. Compatible edits apply between frames. Structural changes
require restarting the playtest. Native puzzles stay within their level and
edition, and New Washington has no spare actor slots.

[Editor guide](docs/LEVEL_EDITOR.md) · [Module design](docs/EDITOR_MODULES.md) ·
[Campaigns](docs/CAMPAIGN_EDITOR.md) · [Native editing limits](docs/NATIVE_CAMPAIGN_MODULES.md)

## Screenshots

| Death Tower | Earth | Alien world |
| :---: | :---: | :---: |
| ![The Death Tower game show](docs/screenshots/amiga-level3.png) | ![Conrad on a balcony above a guard](docs/screenshots/amiga-level4.png) | ![Organic passages and violet machinery](docs/screenshots/amiga-level7.png) |

These earlier Amiga captures are part of the [full gallery](docs/screenshots/README.md).
The [image credits](docs/screenshots/README.md#game-screenshot-credits) cover
the game artwork in all captures.

## Project map

Open the **[full ASCII tree and code guide](docs/PROJECT_MAP.md)** to find a
particular feature, the tests that cover it and where your local files live.

```text
REminiscence2/
|-- play-local.sh             Play the game or Systems Lab
|-- edit-local.sh             Open the visual editor
|-- play-movies-local.sh      Browse Sega CD movies
|-- upscale-movies-local.sh   Restore movies offline
|-- src/                      Player and game engine
|   |-- app/                  Command line and startup
|   |-- game/                 Actors, collision, weapons and journal
|   |-- resources/            Edition detection and data formats
|   |-- audio/                Music, speech and sound effects
|   |-- cinematics/           Polygon scenes, SEQ and Sega CD movies
|   |-- video/                Sprites, palettes and scaling
|   |-- ui/                   Menus, key bindings and QoL settings
|   |-- saves/                Save slots, autosaves and rewind
|   |-- platform/             SDL, controllers and displays
|   |-- core/                 Shared types and configuration
|   `-- io/                   Files and decompression
|-- editor/                   Visual editor and custom campaign runtime
|-- examples/editor/          Systems Lab and starter projects
|-- docs/                     Guides, file formats and screenshots
|-- tools/                    Extractors, movie tools and packaging scripts
|-- tests/                    Automated tests and fixtures
|-- cmake/                    Build helpers and test definitions
|-- packaging/                Desktop and Quest distribution files
|-- localization/             Translation sources
|-- third_party/              Bundled libraries and notices
`-- .github/workflows/        GitHub builds, tests and releases
```

[Study a puzzle](editor/README.md#a-first-study-follow-an-original-switch-and-door) ·
[Explore Systems Lab](examples/editor/systems-lab/README.md) ·
[Find a format](docs/formats/README.md) ·
[Browse the source by task](docs/PROJECT_MAP.md#where-to-start-a-change)

## Build

The [standalone build guide](docs/BUILDING.md) covers Windows, Linux and macOS,
including separate player and editor builds. With C and C++17 compilers, CMake
3.20+, SDL2 development files and zlib installed, build both applications
from the repository root with the internal MOD player.

```sh
cmake -S . -B build/dev -DCMAKE_BUILD_TYPE=Release -DREMINISCENCE2_USE_MODPLUG=OFF
cmake --build build/dev --parallel 3
ctest --test-dir build/dev --output-on-failure
./build/dev/reminiscence2 --help
./build/dev/reminiscence2 --datapath="/path/to/assets" --window
```

To play the lab directly, run this from a desktop archive or replace
`./reminiscence2` with `./build/dev/reminiscence2` in a checkout.

```sh
./reminiscence2 --datapath="/path/to/assets" \
  --campaign=examples/editor/systems-lab/campaign.r2campaign.json --campaign-new
```

Use `--list-assets` with `--datapath` to see edition IDs. The
[command reference](manual.md#command-reference) explains `--asset-set`,
`--music-source`, `--savepath`, `--portable` and the other launch options.
The local Apple Silicon scripts expect `build/package-arm64` and private data
in `.local/assets`. With that layout, use `./play-local.sh --gog --lab` or
`./edit-local.sh --lab`.

## Cutscene browser

```sh
python3 tools/play_cutscenes.py /path/to/amiga --engine=./build/dev/reminiscence2 --list
python3 tools/play_cutscenes.py /path/to/amiga --engine=./build/dev/reminiscence2 --play intro
```

The [cutscene browser](docs/CUTSCENE_PLAYER.md) uses the compiled engine for
rendering, sound and subtitles. The optional [Real-CUGAN upscaling tools](tools/MOVIE_UPSCALING.md)
produce local MP4s for offline viewing. The player continues to use the original
Sega CD movies.

[Asset formats](docs/formats/README.md) · [Mac packaging and compaction](tools/MAC_PACKAGES.md) ·
[Release recipes](docs/RELEASES.md) · [Original protection prompts](docs/reference/copy-protection/README.md)

## Development

The [validation record](docs/VALIDATION.md) separates automated checks from
hardware testing and full playthroughs. See the [roadmap](docs/ROADMAP.md),
[0.5.6 integration notes](docs/UPSTREAM_056.md) and [format research](docs/reference/README.md).

<details>
<summary>Sanitizers, private asset tests and release checks</summary>

```sh
cmake -S . -B build/debug -DCMAKE_BUILD_TYPE=Debug -DREMINISCENCE2_USE_MODPLUG=OFF -DREMINISCENCE2_SANITIZERS=ON
cmake --build build/debug --parallel
ctest --test-dir build/debug --output-on-failure
```

This requests AddressSanitizer and UndefinedBehaviorSanitizer. Older Apple Clang
runtimes can hang before `main()` on recent macOS versions due to an
[upstream runtime bug](https://github.com/llvm/llvm-project/pull/182943).
Use a matched LLVM 22.1.8 compiler/runtime pair in a fresh build directory. Mixing
Apple Clang with only the upstream runtime fails the sanitizer version check.
The following commands use Homebrew’s `llvm@22` toolchain.

```sh
asan_llvm_dir="$(brew --prefix llvm@22)"
cmake -S . -B build/asan-llvm22 \
  -DCMAKE_C_COMPILER="$asan_llvm_dir/bin/clang" \
  -DCMAKE_CXX_COMPILER="$asan_llvm_dir/bin/clang++" \
  -DCMAKE_OSX_SYSROOT="$(xcrun --show-sdk-path)" \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  '-DCMAKE_C_FLAGS_RELWITHDEBINFO=-O1 -g' \
  '-DCMAKE_CXX_FLAGS_RELWITHDEBINFO=-O1 -g' \
  '-DCMAKE_C_FLAGS=-fsanitize=address -fno-omit-frame-pointer' \
  -DREMINISCENCE2_USE_MODPLUG=OFF -DREMINISCENCE2_SANITIZERS=ON
cmake --build build/asan-llvm22 --parallel
ASAN_OPTIONS=halt_on_error=1:detect_leaks=1:detect_stack_use_after_return=1 \
ASAN_SYMBOLIZER_PATH="$asan_llvm_dir/bin/llvm-symbolizer" \
SDL_JOYSTICK_MFI=0 SDL_JOYSTICK_IOKIT=0 SDL_JOYSTICK_HIDAPI=0 \
ctest --test-dir build/asan-llvm22 --output-on-failure -j3
```

The `-O1 -g` configuration keeps assertions and debug information while reducing
sanitizer test time. Use the [asset test options](docs/BUILDING.md#5-tools-and-extra-validation)
for the full campaign and editor suite. For a UBSan-only run, set `-DREMINISCENCE2_SANITIZER_SET=undefined`.

The three SDL hints disable physical-controller discovery **only for this
headless sanitizer run**. On macOS 26.5.2, SDL's hardware discovery leaves Apple
GameController/Objective-C worker allocations reported by LeakSanitizer, also
reproduced by a standalone SDL init/quit program. Virtual-controller tests still
run. Leak detection stays enabled without suppressions. Ordinary builds and
player launches retain hardware controller support. Run physical pad checks
separately without these hints.

Asset-free tests cover configuration and CLI validation, archive lookup,
static-table integrity, rewind streams, audio devices, MIDI/PRF timing and
synthesis, malformed graphics/resources, and Macintosh menu navigation using
synthetic data. Enable the private Amiga integration test with
`-DREMINISCENCE2_AMIGA_DATA=/absolute/path/to/unpacked/files`. An optional
`REMINISCENCE2_TEST_SOUNDFONT` path exercises successful FluidSynth playback.
These checks do not certify a full playthrough or all save compatibility.

After [setting up the Amiga extractor](manual.md#amiga-whdload-preparation),
run its asset-free tests with the same Python environment.

```sh
.local/extract-venv/bin/python -m unittest discover -s tests -p test_extract_amiga.py -v
```

Run the same documentation check as CI before preparing source archives.

```sh
python3 tools/check_release_docs.py
```

Keep private references in `.local/` and generate source archives from the
reviewed Git tree so the `export-ignore` rules in `.gitattributes` apply.

</details>

## Credits and licensing

Thank you to **Delphine Software**, Gregory Montoir, Alex Chermenin and everyone
who documented, ported and maintained Flashback. See the [credits](CREDITS.md).

REminiscence2 builds on [chermenin/REminiscence](https://github.com/chermenin/REminiscence)
at `2200e18c6e5eb710b05c5095a751882591c21cf8`.
The upstream repository retains the earlier history. This tree preserves its
[README](docs/upstream/README.md), [changelog](docs/upstream/CHANGES.md) and source notices.

The inherited [GPLv3 license](LICENSE) and third-party notices are preserved.
New contributions are offered under `GPL-3.0-or-later`. The later-version
permission for the entire inherited tree still needs verification. See
[licensing and provenance](docs/LICENSING.md). The original game artwork in
the screenshots and clip belongs to its respective rights holders.

[linux]: https://github.com/b0realis/REminiscence2/releases/download/v1.81/REminiscence2-1.81-linux64.tar.gz
[armdmg]: https://github.com/b0realis/REminiscence2/releases/download/v1.81/REminiscence2-1.81-macos-arm64.dmg
[armzip]: https://github.com/b0realis/REminiscence2/releases/download/v1.81/REminiscence2-1.81-macos-arm64.zip
[inteldmg]: https://github.com/b0realis/REminiscence2/releases/download/v1.81/REminiscence2-1.81-macos-x86_64.dmg
[intelzip]: https://github.com/b0realis/REminiscence2/releases/download/v1.81/REminiscence2-1.81-macos-x86_64.zip
[quest]: https://github.com/b0realis/REminiscence2/releases/download/v1.81/REminiscence2-1.81-quest-arm64-bundle.zip
[apk]: https://github.com/b0realis/REminiscence2/releases/download/v1.81/REminiscence2-1.81-quest-arm64.apk
[source]: https://github.com/b0realis/REminiscence2/releases/download/v1.81/REminiscence2-1.81-source.tar.gz
[deck]: https://github.com/b0realis/REminiscence2/releases/download/v1.81/REminiscence2-1.81-steamdeck.tar.gz
[win]: https://github.com/b0realis/REminiscence2/releases/download/v1.81/REminiscence2-1.81-win64.zip
[hashes]: https://github.com/b0realis/REminiscence2/releases/download/v1.81/SHA256SUMS
