# App icon (UNT-18, B9, DELIGHT D43)

The mark: two opposed arrows (one value turned into another) over a short ruler scale. No letters, no third-party
artwork. Colours come from `serenity_ui` tokens:

| Role | Light icon (Android, iOS default, Play) | iOS dark | iOS tinted |
| --- | --- | --- | --- |
| Background | light `primary` #2F5D7C | transparent (iOS backdrop) | black |
| Top arrow (→) | white #FFFFFF | dark `primary` #8EC1E3 | #FFFFFF |
| Bottom arrow (←) | dark `chartSeries2` #F5A35C | #F5A35C | #D6D6D6 |
| Ruler | dark `primary` #8EC1E3 | dark `onSurfaceMuted` #A9B1BA | #9A9A9A |

## Sources and outputs

Sources are hand-authored SVGs in `assets/icon/` (listed in `assets/ASSETS.yaml`; build inputs only, not bundled in
the app). `tool/gen_icons.py` rebuilds every PNG below from them; its header names the rasterizer and the exact
versions. `--check` exits 1 if a committed output would change.

| Output | Size | Notes |
| --- | --- | --- |
| `android/.../mipmap-anydpi-v26/ic_launcher.xml` | — | adaptive icon: background, foreground, `<monochrome>` (Android 13+ themed icons) |
| `mipmap-*/ic_launcher_{background,foreground,monochrome}.png` | 108 dp: 108, 162, 216, 324, 432 px (mdpi–xxxhdpi) | the mark stays inside the 66 dp safe circle (measured 32.7 dp from the centre at xxxhdpi) |
| `mipmap-*/ic_launcher.png` | 48 dp: 48, 72, 96, 144, 192 px | legacy icon for API 24–25: rounded square, 2 dp margin |
| `ios/Runner/Assets.xcassets/AppIcon.appiconset/` | 1024 × 1024 | one universal size (Xcode 14+); default (opaque), dark (transparent background) and tinted (opaque grayscale) appearances in `Contents.json` (Xcode 16 / iOS 18) |
| `store/icon-512.png` | 512 × 512, RGB, no alpha | Google Play hi-res icon (Play applies its own corner mask and shadow); same framing as the iOS icon |

The iOS and Play icons show the part of the 108 dp canvas from 14 to 94 dp, so the mark fills about two thirds of
the square; the Android legacy icon uses the same framing.

## Changing the icon

Edit the SVGs (keep the mark identical across files), then from the repo root:

```sh
python3 -m venv .venv-icons && .venv-icons/bin/pip install cairosvg==2.8.2 pillow==13.0.0
.venv-icons/bin/python tool/gen_icons.py
dart run serenity_tool assets --write   # new sha256 in ASSETS.yaml first; this rewrites NOTICE's block
```

When the kit gains `serenity_tool icons` (PLATFORM §6 icon pipeline), this script moves there.
