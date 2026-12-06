# nativeapi 0.5.10

Source: pub.dev `nativeapi` 0.5.10, archive SHA-256
`118045bb549cb6fabad472a3a22a537e7310bbf20097350f5027808b4a5853ce`
(the SHA-256 recorded in `pubspec.lock`).

`lib/`, `LICENSE`, `README*.md` and `CHANGELOG.md` are upstream 0.5.10. Local
changes:

1. `pubspec.yaml`: drop `resolution: workspace` (this is a path dependency,
   not part of a pub workspace) and the unused `dev_dependencies`.
2. `lib/nativeapi.dart`: stop exporting `src/run_native_app.dart`. Upstream
   0.6.3 made the same change and moved that export to `standalone.dart`
   because `runNativeApp` needs Dart 3.13 VM APIs (`Isolate.create`,
   `runSync`, `runEventLoopSync`) that Dart 3.14 removed. Flutter apps only
   use the generated API, so the ordinary import must not reach that file.
3. `lib/standalone.dart`: the 0.6.3 split, backported verbatim.

`lib/src/run_native_app.dart` is unchanged; importing it directly (or through
`standalone.dart`) still requires Dart 3.13 and is not supported on 3.14.
