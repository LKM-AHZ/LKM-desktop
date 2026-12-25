// The timezone package's browser initializer fetches `packages/timezone/data/latest.tzf`
// over HTTP, which Flutter no longer bundles; the embedded ten-year database
// keeps timezone support working offline too.
export 'native.dart';
