import 'package:flutter/foundation.dart';

/// Standard Flutter does not define `TargetPlatform.ohos`; the OHOS SDK maps
/// OHOS to the Android Material/Cupertino behavior, so normalize it by name.
TargetPlatform effectiveTargetPlatform(TargetPlatform platform) =>
    platform.name == 'ohos' ? TargetPlatform.android : platform;

TargetPlatform get effectiveDefaultTargetPlatform =>
    effectiveTargetPlatform(defaultTargetPlatform);
