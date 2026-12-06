# cnativeapi 0.6.3

Source: pub.dev `cnativeapi` 0.6.3, archive SHA-256
`7b613385dc74dac10025854848317b8eff61b933e407d2f2dd9cad9e0a43e879`.

`lib/`, `src/`, `cxx_impl/`, `hook/`, `LICENSE`, `README.md` and `CHANGELOG.md`
are upstream 0.6.3. Upstream examples, tests and `analysis_options.yaml` are
omitted. Local changes:

1. `pubspec.yaml`: `publish_to: none`; drop `resolution: workspace` (this is a
   path dependency) and the unused `dev_dependencies`.
2. `hook/build.dart`: return early for `OS.ohos`. This application reaches
   nativeapi through desktop tray integration; HarmonyOS has no desktop tray,
   so no desktop native library should be built for a HAP. `TrayService`
   guards every call on OHOS.

This replaces the previous 0.5.10 copy and its Dart 3.14 export backport:
tray_manager 0.9.2 / nativeapi 0.6.3 now use the upstream library split.
