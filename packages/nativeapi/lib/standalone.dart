/// Native system APIs plus the experimental plain-Dart event loop.
///
/// LKM backport of the upstream 0.6.3 split: `runNativeApp` depends on Dart
/// 3.13 VM APIs (`Isolate.create`, `runSync`, `runEventLoopSync`) that Dart
/// 3.14 removed, so it is kept out of the ordinary `nativeapi.dart` import.
library;

export 'nativeapi.dart';
export 'src/run_native_app.dart'
    if (dart.library.js_interop) 'src/run_native_app_web.dart';
