# flutter_inappwebview support packages

- Published source: https://gitcode.com/CPF-Flutter/flutter_inappwebview.git at
  `389cf40dbb647f1df7272de5ea6b3401efe27a75` (`dev_packages/`).
- `flutter_inappwebview_platform_interface` is vendored at
  `packages/flutter_inappwebview_platform_interface` and refers to these
  packages as `../dev_packages/...`. In the upstream repository `dev_packages/`
  is a sibling of the plugin package, so the relative path only resolves when
  the directory keeps that name next to it — hence `packages/dev_packages/`.

`generators` provides the `ExchangeableObject`/`ExchangeableEnum` build_runner
generators used by the platform interface; `flutter_inappwebview_internal_annotations`
provides the matching annotations. Both are required to regenerate the `.g.dart`
files of the vendored plugin.
