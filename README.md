# FlyOS - Android 11 GSI (a64) Build Kit & Report

AOSP 11 (`android-11.0.0_r48`) + phhusson/TrebleDroid Treble patches (`android-11.0`),
default target **`treble_a64_bvN`** (arm32 binder64, A/B, vanilla). Built from GitHub Actions.

## 1. Quick start
1. Create a GitHub repo, upload the **contents** of this folder (keep `.github/`).
2. Actions -> *Build FlyOS* -> Run workflow. Pick `treble_a64_bvN` (A/B) or `treble_a64_avN` (A-only).
3. Download artifact `FlyOS-<variant>` -> unxz -> `fastboot flash system FlyOS-*.img`.

## 2. The free runner will not finish
AOSP 11 needs ~150-250 GB disk, 16-32 GB RAM and 2-8 h. Free runners have ~14 GB (up to
~60-80 GB after cleanup), 7 GB RAM and a 6 h limit. Use a **self-hosted runner**
(Ubuntu 22.04, 32 GB RAM, 250 GB disk) or a **paid larger runner**, and put its label in the
`runner` input. ccache is cached between runs.

## 3. Feature status

| Request | Status |
|---|---|
| Name FlyOS | Done: model `FlyOS GSI`, props `ro.flyos.version`, `ro.modversion`, image `FlyOS-*.img`. Boot animation/wallpaper not changed |
| a64 target | Done (default variant) |
| Fossify Gallery, Calculator, Clock, File Manager | Done: latest release APKs are downloaded at build time and preinstalled; they override AOSP Gallery2, ExactCalculator, DeskClock. AOSP `DocumentsUI` is kept (system file picker needs it) |
| Browser | **Fennec F-Droid** replaces AOSP Browser2 (newest APK for your ABI taken from the F-Droid index at build time). Native libs are extracted by the system on first boot; if Fennec crashes on launch, install it normally as a user app instead |
| Keyboard | **HeliBoard** (FOSS, AOSP-keyboard based, solid-colour themes) replaces AOSP LatinIME. If no keyboard is active after first boot, enable it in Settings > System > Languages & input > On-screen keyboard. Pick the theme in HeliBoard > Appearance; app settings cannot be preseeded from the GSI |
| Boot animation | **Done:** feather fades in, turns around in a loop while Android boots, then flies away (up/right, fading) once boot finishes, before SystemUI shows. 720x1280 @30fps on black, centred on bigger screens. Source: `tools/make_bootanimation.py` (edit and rerun to change it); preview: `flyos/bootanimation/preview.png`. Installed to `/product/media/bootanimation.zip` |
| Light | Done: vanilla, Music/Email/Calendar/QuickSearchBox removed (`config/remove-packages.txt`), speed-profile dexopt |
| Camera | **Open Camera** replaces AOSP Camera2 (FOSS, Camera2 API, HDR, save-to-SD-card, many modes). Its UI is functional, not "modern". Enable in its settings: *Use Camera2 API*, HDR mode, *Save location -> SD card* (these app settings can't be pre-seeded from the GSI) |
| Camera2 API "everything" | Partial: HAL3 props and privileged package list set (`flyos/flyos.mk`). The hardware level (LIMITED/FULL) is reported by the **vendor camera HAL; a GSI cannot raise it**. Use phh's Treble Settings -> expose all cameras where available |
| Big lockscreen clock | Added as a SystemUI overlay (`flyos/overlay`): default clock enlarged to 120dp, medium weight. It is one line, not the stacked hour-over-minute ColorOS layout (that needs a layout/Java change) |
| QS restyle | Added: rounded (26dp) glass-style QS panel background, light/dark variants, iOS-ish colours. It is a look, not a full Material 3 redesign (no new tile layout/icons) |
| Light fake blur | Added as translucency, **not real blur**: shade scrim opacity lowered to 0.86 via a one-line edit in `ScrimController.java`, plus the translucent QS panel. Wallpaper shows through softly. If the constant isn't found, the build logs a warning in `release/flyos-warnings.log` and continues |

**Confidence:** overlay resource names (`widget_big_font_size`, `qs_corner_radius`, `qs_background_primary`,
`config_clockFontFamily`) are from memory of AOSP 11. A wrong name does not break the build, it is just ignored.
After flashing check `cmd overlay list | grep flyos`; if the clock/QS did not change, send me the names from
`packages/SystemUI/res*/` of your tree and I'll fix the overlay.

| Mixed tile sizes (big wide tiles + small squircles) | **Not done.** Tile radius is now 32dp (squircle-ish), but varying sizes needs Java changes in `TileLayout`, `PagedTileLayout` and `QSTileView` (A11 uses `QSTileBaseView`). I won't ship that blind: a bad edit fails the SystemUI build after hours. See chat for the 3 links I need |

Next step I can do: once you have one successful build, send the failing logs / the SystemUI
tree state and I can write the clock plugin and QS changes against the real code.

## 3b. Whole new QS = build on Android 12 (recommended)
Replacing the A11 QS with an iOS-style or Material 3 one means porting dozens of commits from other ROMs
(they depend on each other and on ROM-specific settings); that is not something a script can do safely.
The practical route is **Android 12**: it ships the Material You QS (rounded pill tiles) and real window blur.
Run the same workflow with `aosp_tag = android-12.0.0_r34` and `treble_branch = android-12.0`.
Everything else (FlyOS name, Fossify apps, Fennec, Open Camera, HeliBoard, a64) carries over.
Caveats: the A11 overlay resource names (big clock, 32dp tiles) may not exist in A12 and are then ignored; the
scrim edit logs a warning and is skipped; blur needs GPU/vendor support (`ro.surface_flinger.supports_background_blur=1`
is set). Mixed big/small tile sizes are still not part of stock A12.
Check the A12 tag/branch exist upstream before running; I could not verify them offline.

## 4. Layout
| Path | Purpose |
|---|---|
| `.github/workflows/build-gsi.yml` | Manual workflow |
| `scripts/build.sh` | sync, treble manifest, patches, lunch, make, package |
| `scripts/flyos.sh` | installs `vendor/flyos`, branding, removals, cherry-picks, local patches |
| `scripts/fetch-apps.sh` | downloads Fossify APKs (GitHub releases) and Open Camera (F-Droid) |
| `flyos/` | `Android.mk` prebuilt apps, `flyos.mk` packages + props, `overlay/` SystemUI + framework overlays (clock, QS) |
| `config/` | `remove-packages.txt`, `cherry-picks.txt` |
| `patches/local/` | your own patches |

## 5. Untested: expect to debug
- Written offline; never run. Repo locations may differ (`MANIFEST_URL`, `PATCHES_URL`, `EXPERIMENTS_URL` env in `build.sh`).
- Fossify release asset names may change; edit patterns in `fetch-apps.sh`. Fossify apps need Android 8+ and are signed with their own key (installed as PRESIGNED).
- Package removal edits `.mk` files with perl; if the build reports a missing module, remove it from `remove-packages.txt`.
- Ubuntu 22.04 can break some A11 host tools: fall back to an `ubuntu:20.04` container on a self-hosted runner.
- a64 GSIs run on 32-bit userspace + 64-bit binder devices only (many older Mediatek/Qualcomm phones). Check with Treble Info.

## 6. Flashing
Unlock bootloader, `fastboot flash system FlyOS-*.img` (use `fastboot reboot fastboot` first on dynamic-partition
devices), `fastboot -w`, reboot. Vanilla: add GApps/microG yourself. Keep a stock firmware backup.
