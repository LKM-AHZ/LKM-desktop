import 'package:network_foundation/network_foundation.dart';
import 'package:network_sdk/network_sdk.dart';

import 'package:island/core/api/api_providers.dart';
import 'package:island/shared/widgets/alert.dart';

/// Binds the shared elevation flow (`network_foundation`) to Island's
/// LKM session and alert surface.
///
/// The SDK's sudo endpoints (`/stargate/auth/sudo`, `/stargate/auth/challenge/...`)
/// are served by the LKM AUTH process, so the client here is the LKM session's
/// Dio wrapped in a [NetworkClient]. The passkey ceremony stays off: the
/// sudo factor list only exposes password/TOTP, so the sheet never offers it.
// ignore: strict_top_level_inference
authHostOverrides() {
  return [
    authClientProvider.overrideWith(
      (ref) => NetworkClient.fromDio(
        ref.watch(lkmApiSessionProvider).client.dio,
      ),
    ),
    authErrorReporterProvider.overrideWithValue(showErrorAlert),
  ];
}
