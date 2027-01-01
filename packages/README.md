# Vendored Solsynth packages

These packages were imported from **[Socommon](https://github.com/LKM-AHZ/LKM-socommon)** —
the LKM fork of [Solsynth's Socommon](https://src.solsynth.dev/SoSYS/Socommon) — at commit
`2f3b2b4`, with the Socommon upstream sync at
`f135d75c228ff7bfc597faea254f7f8696201a42` (Island Editor, HTML/clipboard bridges,
markdown export fixes and shared generated models) applied on 2026-11-20, followed by
`e8a048ce2989ce8b5fdaf6b30d4cdb6df489485f` (sheet drag handle, libmpv video probe,
tolerant account profile parsing) applied on 2026-11-27.

They are ordinary path dependencies (`packages/<name>`), so `flutter pub get` works without
any submodule checkout. The packages depend on each other through relative `../<name>` paths,
so the tree must stay together.

| Package | Purpose |
| --- | --- |
| `network_sdk` | LKM API SDK — networking, auth, cloud file services |
| `network_foundation` | Presentation primitives, cloud drive service, step-up (sudo) flow |
| `island_ui_foundation` | Desktop window frame, overlay systems, responsive helpers |
| `island_desktop_presence` | Desktop idle presence and local RPC transport (Linux/macOS/Windows) |
| `express` | Express marketplace / release / artifact client |
| `island_editor` | Island Editor fork used by the shared `BlockEditor` compose surface |
| `flutter_app_update` | Vendored fork of `azhon/flutter_app_update` |
| `flutter_math_fork` | Vendored fork of `simpleclub/flutter_math` (KaTeX fonts loaded lazily) |
| `protocol_handler_windows` | Vendored fork of `leanflutter/protocol_handler` |
| `material_ui` / `cupertino_ui` | Current published UI versions with OH-Flutter platform cases |
| `pinput` | Current published input version with OH-Flutter platform cases |
| `code_assets` / `native_toolchain_c` | Current native-assets versions with real OHOS targets / NDK compilation |
| `cnativeapi` / `openmls` | 0.6.3 / 4.0.0 with explicit OHOS hook handling |
| `audio_session` / `connectivity_plus` / `file_picker` | Current API versions with OHOS native backends |
| `flutter_timezone` / `wakelock_plus` / `in_app_review` | Current API versions with OHOS timezone, screen wake and AppGallery review backends |
| `image_picker` / `image_picker_ohos` / `share_plus` | Current image/video picker and sharing APIs with OHOS system backends |
| `record` / `record_ohos` | Current record 7 API with OHOS AAC, PCM16/WAV file and PCM16 stream recording |
| `geocoding` / `geocoding_ohos` | Current factory API with request-local HarmonyOS system geocoder |
| `flutter_nfc_kit` / `mobile_scanner` | Current NFC/scanner APIs with OHOS hardware backends |
| `quick_actions` / `quick_actions_ohos` / `map_launcher` | Current shortcut and map launcher APIs with real system dispatch |
| `flutter_local_notifications` / `passkeys` / `passkeys_platform_interface` | Current notification and FIDO2 interfaces with OHOS registration |
| `flutter_webrtc` / `livekit_client` | Current RTC APIs, pinned native runtime and explicit unsupported extensions |
| `media_kit` / `media_kit_video` / media libraries | Current playback API with pinned OHOS MPV and system texture transport |
| `super_native_extensions` | Pinned cross-platform fork with a reproducible OHOS Rust build |
| `file_saver` / `flutter_inappwebview_platform_interface` / `webf` | OHOS forks vendored locally; OHOS checks use string names so standard Flutter also compiles |
| `gal` | Vendored ohos fork (`gitcode.com/oh-flutter/gal` at `e9258df9e420b2876657ffb60a49357698b445ad`, 2.3.3, example/ omitted); the git source contains an `example/windows` symlink pointing outside the repository which pub rejects |
| `dev_packages/*` | Support packages for the vendored forks above (`flutter_inappwebview_internal_annotations`, `generators`) |
| `wolverinebeach_lints` | Analyzer rule set used by `flutter_timezone`, vendored because its upstream is an SSH-only Git dependency |

The UI/input packages retain their current APIs and original platforms. All app
targets use the same source, with OHOS following their Android UI behavior.
Each new package's `UPSTREAM.md` records its original archive hash and local
change; runtime source and licenses are retained, upstream examples/tests omitted.

## Why vendored

LKM-desktop diverges from lkm on both branding and backend (LKM-service replaces
`api.lkm.app`), so the SDK layer is modified in place. Keeping the packages in this
repository makes those changes atomic with the app: no submodule pointer bump, no second
checkout, one CI run.

Licensing is unchanged: the application and Socommon are both AGPL-3.0, and each vendored
third-party fork carries its own license file.

## Updating from upstream

Treat this directory as a fork of the LKM-socommon repo. To pull upstream changes:

```bash
# 1. Fetch upstream Socommon next to the app repo
git clone --filter=blob:none https://src.solsynth.dev/SoSYS/Socommon /tmp/lkm-socommon
git -C /tmp/lkm-socommon fetch https://src.solsynth.dev/SoSYS/Socommon.git main:upstream

# 2. Diff upstream against the vendored baseline, from the app repository root
git -C /tmp/lkm-socommon diff f135d75c228ff7bfc597faea254f7f8696201a42 upstream -- packages > /tmp/socommon.patch
git apply --reject --whitespace=nowarn /tmp/socommon.patch

# 3. Resolve any *.rej files, then verify
flutter pub get && flutter analyze lib
```

Record the new upstream commit here (replace `f135d75c228ff7bfc597faea254f7f8696201a42`) once the update lands, so the next
diff starts from the right baseline.

OHOS backend licenses are listed under each local package's `flutter.licenses`
so the additional notices are bundled in the app, alongside the original licenses.
