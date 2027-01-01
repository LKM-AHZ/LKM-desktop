# cnativeapi 0.6.4

Source: pub.dev `cnativeapi` 0.6.4, archive SHA-256
`90bacc85253ff161313648910bb3f5ee06176fc60fe9809fe5eb0b43d7106bbe`.

`lib/`, `src/`, `cxx_impl/`, `hook/`, `LICENSE`, `README.md` and `CHANGELOG.md`
are upstream 0.6.4. Upstream examples, tests and `analysis_options.yaml` are
omitted. Local changes:

1. `pubspec.yaml`: `publish_to: none`; drop `resolution: workspace` (this is a
   path dependency) and the unused `dev_dependencies`.
2. `hook/build.dart`: return early for `OS.ohos`. This application reaches
   nativeapi through desktop tray integration; HarmonyOS has no desktop tray,
   so no desktop native library should be built for a HAP. `TrayService`
   guards every call on OHOS.

This replaces the previous 0.6.3 copy. `nativeapi` 0.6.4 requires the 0.6.4
C ABI and generated FFI bindings; keeping the 0.6.3 copy left the Dart wrapper
referring to `native_*_t` types that did not exist in the bindings, which broke
the Windows release build.
