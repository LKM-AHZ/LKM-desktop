import 'package:flutter/foundation.dart';

/// OH-Flutter adds `TargetPlatform.ohos`; stock Flutter does not declare that
/// enum constant. Resolve it by name so OHOS tests stay analyzable on stock
/// Flutter without referencing OH-Flutter-only members at compile time.
final TargetPlatform ohosTargetPlatform =
    TargetPlatform.values.byName('ohos');
