import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/account_pod.dart';
import 'package:island/core/audio.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/config.dart';
import 'package:island/core/network.dart';
import 'package:island/core/services/landing_splash_service.dart';
import 'package:island/core/services/notify.dart';
import 'package:island/shared/widgets/startup_splash_view.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Flip to `true` to keep the splash stuck on its final bootstrap stage
/// (cannot be skipped), for previewing the startup UI.
/// Debug builds only; release builds never hang regardless of this flag.
const kStuckStartupForPreview = false;

const kDefaultBootstrapRetryTimeouts = <Duration>[
  Duration(milliseconds: 1000),
  Duration(seconds: 2),
  Duration(seconds: 3),
];

class StartupSplashScreen extends HookConsumerWidget {
  final bool runBootstrap;
  final VoidCallback onCompleted;
  final List<Duration> retryTimeouts;
  final bool showCompleted;

  const StartupSplashScreen({
    super.key,
    required this.runBootstrap,
    required this.onCompleted,
    this.retryTimeouts = kDefaultBootstrapRetryTimeouts,
    this.showCompleted = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packageVersion = useState<String?>(null);

    useEffect(() {
      PackageInfo.fromPlatform()
          .then((info) {
            final versionStr = info.buildNumber.isNotEmpty
                ? '${info.version}+${info.buildNumber}'
                : info.version;
            packageVersion.value = versionStr;
          })
          .catchError((_) {});
      return null;
    }, const []);

    final subtitle = useState<String?>(null);
    final connectivityStatus = ref.watch(connectivityStatusProvider);
    final hasConnectivity = hasNetworkConnectivityValue(connectivityStatus);
    final stages = useMemoized(
      () => <_BootstrapStage>[
        _BootstrapStage(
          label: 'startupStageLoadProfile'.tr(),
          isCritical: true,
          action: () async {
            await ref
                .read(userInfoProvider.notifier)
                .fetchUserForBootstrap(retryTimeouts: retryTimeouts);
          },
        ),
        _BootstrapStage(
          label: 'startupStagePushNotifications'.tr(),
          isCritical: false,
          action: () async {
            if (Firebase.apps.isEmpty) return;
            final user = await ref.read(userInfoProvider.future);
            if (!context.mounted || user == null) return;
            final apiClient = ref.read(lkmApiSessionProvider).client.dio;
            await subscribePushNotification(
              apiClient,
              context: context,
            ).timeout(const Duration(seconds: 1), onTimeout: () {});
          },
        ),
        _BootstrapStage(
          label: 'startupStageLocalNotifications'.tr(),
          isCritical: false,
          action: () async {
            await initializeLocalNotifications(ref);
          },
        ),
        _BootstrapStage(
          label: 'startupStageAudioAssets'.tr(),
          isCritical: false,
          action: () async {
            if (kIsWeb || (!Platform.isIOS && !Platform.isMacOS)) return;
            await ref.read(audioSessionProvider.future);
          },
        ),
        if (kStuckStartupForPreview && kDebugMode)
          _BootstrapStage(
            label: 'startupStageDebugHang'.tr(),
            isCritical: true,
            action: () async {
              await Completer<void>().future;
            },
          ),
      ],
      [],
    );

    final isBusy = useState(true);
    final isErrored = useState(false);
    final isDismissable = useState(true);
    final sessionExpiredWarning = useState(false);
    final periodCursor = useState(0);
    final showSkip = useState(false);
    final isCurrentStageSkippable = useState(false);
    final phaseNonce = useRef(0);
    final skipCompleterRef = useRef<Completer<void>?>(null);
    final warnings = useState<List<String>>([]);

    Future<void> runStages() async {
      final phase = ++phaseNonce.value;
      isBusy.value = true;
      isErrored.value = false;
      isDismissable.value = true;
      subtitle.value = null;
      showSkip.value = false;
      warnings.value = [];
      sessionExpiredWarning.value = false;
      final failedStages = <String>[];

      for (var idx = 0; idx < stages.length; idx++) {
        if (phaseNonce.value != phase) return;

        if (!hasNetworkConnectivityValue(
          ref.read(connectivityStatusProvider),
        )) {
          isBusy.value = false;
          isErrored.value = true;
          isDismissable.value = false;
          subtitle.value = 'startupNoInternet'.tr();
          return;
        }

        final stage = stages[idx];
        periodCursor.value = idx;
        isCurrentStageSkippable.value = !stage.isCritical;
        skipCompleterRef.value = Completer<void>();
        showSkip.value = false;

        Timer? skipTimer;
        if (!stage.isCritical) {
          skipTimer = Timer(const Duration(milliseconds: 500), () {
            if (phaseNonce.value == phase && isBusy.value) {
              showSkip.value = true;
            }
          });
        }

        try {
          if (stage.isCritical) {
            await stage.action();
          } else {
            await Future.any([stage.action(), skipCompleterRef.value!.future]);
            if (skipCompleterRef.value!.isCompleted) {
              subtitle.value = 'startupSkippedStage'.tr(args: [stage.label]);
            }
          }
        } catch (error) {
          failedStages.add(stage.label);
          final String warning;
          if (error is DioException && error.response?.statusCode == 401) {
            // Session logged out or expired: show a specific, dismissable
            // message instead of the generic retry-failure notice. No retries,
            // no automatic logout.
            sessionExpiredWarning.value = true;
            warning = 'failedToLoadUserInfoUnauthorized'.tr();
          } else {
            warning = 'startupStageFailedAfterRetries'.tr(args: [stage.label]);
          }
          warnings.value = [...warnings.value, warning];
          subtitle.value = '$warning ${'startupLimitedFunctionality'.tr()}';
        } finally {
          skipTimer?.cancel();
          showSkip.value = false;
          skipCompleterRef.value = null;
        }
      }

      if (phaseNonce.value != phase) return;
      isBusy.value = false;
      if (warnings.value.isEmpty) {
        if (runBootstrap) onCompleted();
      } else {
        isErrored.value = true;
        isDismissable.value = true;
        if (sessionExpiredWarning.value) {
          subtitle.value = 'failedToLoadUserInfoUnauthorized'.tr();
        } else if (failedStages.length == 1) {
          subtitle.value =
              '${'startupStageFailedAfterRetries'.tr(args: [failedStages.first])} ${'startupTapToContinue'.tr()}';
        } else if (failedStages.isNotEmpty) {
          subtitle.value =
              '${'startupStagesSkipped'.tr(args: ['${failedStages.length}'])} (${failedStages.join(', ')})';
        } else {
          subtitle.value = 'startupStagesSkipped'.tr(
            args: ['${warnings.value.length}'],
          );
        }
      }
    }

    useEffect(() {
      if (showCompleted) {
        isBusy.value = false;
        isErrored.value = false;
        isDismissable.value = true;
        subtitle.value = null;
        return null;
      }
      if (!runBootstrap) {
        isBusy.value = false;
        subtitle.value = null;
        return null;
      }
      if (!hasConnectivity) {
        phaseNonce.value++;
        isBusy.value = false;
        isErrored.value = true;
        isDismissable.value = false;
        subtitle.value = 'startupNoInternet'.tr();
        return null;
      }
      Future(() => runStages());
      return () {
        phaseNonce.value++;
      };
    }, [runBootstrap, hasConnectivity, showCompleted]);

    final completed = showCompleted || (!isBusy.value && !isErrored.value);
    final progress = completed
        ? 1.0
        : stages.isEmpty
        ? 0.0
        : (periodCursor.value + (isBusy.value ? 0.5 : 0.0)) / stages.length;
    final screenSize = MediaQuery.sizeOf(context);
    final isLandscape = screenSize.width > screenSize.height;

    final prefs = useMemoized<SharedPreferences?>(() {
      try {
        return ref.read(sharedPreferencesProvider);
      } catch (_) {
        return null;
      }
    }, const []);

    useEffect(() {
      if (!runBootstrap || !hasConnectivity || kIsWeb || prefs == null) {
        return null;
      }
      // 启动页素材由 LKM 的 `/stargate/landing` 下发（未配置时返回空清单，
      // 回退内置素材），不再请求老 Solian 主机。
      final apiClient = ref.read(accountDioProvider);
      unawaited(
        syncLandingSplashAssets(
          apiClient: apiClient,
          prefs: prefs,
        ).catchError((_) {}),
      );
      return null;
    }, [runBootstrap, hasConnectivity, prefs]);

    final landingAsset = useMemoized(
      () => resolveLocalLandingAsset(prefs: prefs, isLandscape: isLandscape),
      [isLandscape, prefs],
    );

    void continueOrRetry() {
      if (isBusy.value) return;
      if (isDismissable.value) {
        onCompleted();
      } else {
        Future(() => runStages());
      }
    }

    final canSkip =
        isBusy.value && isCurrentStageSkippable.value && showSkip.value;
    final status =
        subtitle.value ??
        (isBusy.value && stages.isNotEmpty
            ? stages[periodCursor.value].label
            : isErrored.value
            ? 'startupIncomplete'.tr()
            : 'startupReady'.tr());

    return GestureDetector(
      onTap: continueOrRetry,
      behavior: HitTestBehavior.opaque,
      child: StartupSplashView(
        progress: progress,
        status: status,
        isBusy: isBusy.value,
        isErrored: isErrored.value,
        version: packageVersion.value,
        artwork: landingAsset?.localPath != null && !kIsWeb
            ? ColoredBox(
                color:
                    landingAsset!.backgroundColor ??
                    Theme.of(context).colorScheme.surfaceContainerLow,
                child: Image.file(
                  File(landingAsset.localPath!),
                  key: const Key('startup-portrait-image'),
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) =>
                      StartupOrbitArtwork(animate: isBusy.value),
                ),
              )
            : null,
        actionLabel: canSkip
            ? 'startupSkipOptional'.tr()
            : isErrored.value
            ? (isDismissable.value ? 'startupContinue'.tr() : 'retry'.tr())
            : null,
        onAction: canSkip
            ? () {
                if (skipCompleterRef.value?.isCompleted == false) {
                  skipCompleterRef.value?.complete();
                }
              }
            : isErrored.value
            ? continueOrRetry
            : null,
      ),
    );
  }
}

class _BootstrapStage {
  final String label;
  final bool isCritical;
  final Future<void> Function() action;

  const _BootstrapStage({
    required this.label,
    required this.isCritical,
    required this.action,
  });
}
