<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# REminiscence2 1.81 — saving in the middle of the action

You can quick-save while Conrad is moving or firing. This preview fixes what
happens on the next tick. A pending hit still lands, brief protection after
taking damage lasts for the remaining time, and overlapping actors keep their
order when you load or rewind.

> **Save compatibility** — 1.81 reads native formats 2–5 and older editor
> checkpoints. It writes native format 5 and scene schema 2. Older builds
> cannot read those new snapshots. If you also use an older version, back up
> your save folder before playing or choose a separate folder with `--savepath`.

## Try it

| During original campaign gameplay | Control |
| --- | --- |
| Save or load the selected manual slot | **Ctrl+S** or **Ctrl+L** |
| Select the next or previous slot | **Ctrl+PageUp** or **Ctrl+PageDown** |
| Preview, name or protect saves | **Esc**, **F10** or controller **Start** → **Save / Load** |
| Keep up to ten minutes of recent play in memory | **Session → Rewind history**, then **Ctrl+R** to step back |

Each level has 99 manual slots per edition and a separate in-game checkpoint.
Three automatic saves rotate on disk. Save while Conrad is alive and you have
control. A restored snapshot resumes gameplay. Movies, sounds and cosmetic
effects do not resume at an exact frame.

| Automatic saves | Rewind history |
| :---: | :---: |
| ![Autosave browser](https://raw.githubusercontent.com/b0realis/REminiscence2/cfe65a8c65a91aecd41111684b808aa59489c206/docs/screenshots/qol-autosaves-1.08.png) | ![Rewind browser](https://raw.githubusercontent.com/b0realis/REminiscence2/cfe65a8c65a91aecd41111684b808aa59489c206/docs/screenshots/qol-rewind-1.08.png) |

These earlier project captures illustrate the two browsers.

## Other changes since 1.80

- **Checkpoints** wait for the full gameplay tick. Failed writes no longer
  report success. Invalid save data is checked before it can replace the
  running simulation.
- **Input** registers the first keypress even if you release Ctrl first.
  A simultaneous load takes priority over saving to prevent accidental overwrites.
- **Movement** keeps the original 30 Hz cadence, compensates for small timing
  errors and avoids a burst of movement after a long delay. Actor and shot
  collision checks now look up occupied cells directly.
- **Editor** supports Ctrl+S and Ctrl+L in a room playtest, even while paused.
  Repeat a tricky jump or inspect a puzzle without changing the level document.
  Standalone tests keep one checkpoint in memory. Whole campaigns use their
  own checkpoint on disk and retry failed automatic saves.

## Pick a download

| Platform | Package |
| --- | --- |
| Windows x64 | `win64.zip` |
| Linux x64 | `linux64.tar.gz` |
| Steam Deck | `steamdeck.tar.gz` |
| Apple Silicon Mac | `macos-arm64.dmg` for the player or `macos-arm64.zip` for both tools |
| Intel Mac | `macos-x86_64.dmg` for the player or `macos-x86_64.zip` for both tools |
| Quest arm64 | Signed flat-panel APK or the bundle ZIP with Linux/ADB helper |
| Build from source | `source.tar.gz` with pinned SDL2 and zlib sources |

Desktop ZIP and tar packages include the player, separate visual editor and
the editable five-room **Conrad Systems Lab**. Supply your own compatible
Flashback files in the provided `assets` folder, one subfolder per edition.
Mac app users can use `~/Library/Application Support/REminiscence2/assets`.
Use **SHA256SUMS** to check the ten downloads.

## Checks and limitations

Both the release and sanitizer builds passed all 71 local tests on Apple
Silicon. Tests included Amiga, DOS/GOG and Sega CD combat and a 21,000-tick
Amiga comparison across seven chapters. Physical Steam Deck and Quest play,
a full manual playthrough and original Macintosh game assets remain unverified.
The Mac apps are ad-hoc signed and have no Apple notarization.

[Player manual](https://github.com/b0realis/REminiscence2/blob/cfe65a8c65a91aecd41111684b808aa59489c206/manual.md) ·
[Editor guide](https://github.com/b0realis/REminiscence2/blob/cfe65a8c65a91aecd41111684b808aa59489c206/editor/README.md) ·
[Build guide](https://github.com/b0realis/REminiscence2/blob/cfe65a8c65a91aecd41111684b808aa59489c206/docs/BUILDING.md) ·
[Validation](https://github.com/b0realis/REminiscence2/blob/cfe65a8c65a91aecd41111684b808aa59489c206/docs/VALIDATION.md) ·
[1.80 feature overview and gallery](RELEASE_NOTES_1.80.md)

With thanks to Delphine Software and everyone who has kept Flashback playable.
