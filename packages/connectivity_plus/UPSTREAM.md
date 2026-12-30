# connectivity_plus 7.3.2

Base: pub.dev connectivity_plus 7.3.2, archive SHA-256 `d7749fd36d8b404a4935612b94eca7c3ce3705377ab678e24ff2a4301436f741`.
Original Dart and non-OHOS native source is retained without changes.

OHOS source: CPF-Flutter/flutter_plus_plugins commit
`9514235dda402b432b860a31c69d4dc5153891f5`, at
`packages/connectivity_plus/connectivity_plus/ohos`.
The port's Apache 2.0 license is retained in LICENSE-OHOS and source headers.

Local corrections: plain codec-compatible string arrays, multiple transport
results, Bluetooth/VPN/unknown transport handling, error propagation and
subscription cleanup. All platforms use this same package/version.

Linux keeps the previous dependency constraint (nm: ^0.5.0) for compatibility with desktop_drop 0.8.4 and its dbus 0.7 requirement.
