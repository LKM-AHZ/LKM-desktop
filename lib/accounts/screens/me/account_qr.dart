import 'dart:async';
import 'dart:io';

import 'package:ndef/records/well_known/uri.dart';
import 'package:island/accounts/screens/me/account_settings.dart';
import 'package:island/accounts/widgets/account/account_nameplate.dart';
import 'package:island/core/services/nfc_scan_service.dart';
import 'package:auto_route/auto_route.dart';
import 'package:dio/dio.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:island/shared/hooks/material_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/account_pod.dart';
import 'package:island/auth/models/authorize_client_info.dart';
import 'package:island/auth/public_app.dart';
import 'package:island/auth/widgets/auth_consent.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/network.dart';
import 'package:island/core/network/api_error.dart';
import 'package:island/core/services/deeplink_service.dart';
import 'package:island/core/services/event_bus.dart';
import 'package:island/shared/widgets/content/cloud_files.dart';
import 'package:island/route.gr.dart';
import 'package:island/misc/tabs_screen.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:island/shared/widgets/app_scaffold.dart';
import 'package:island/shared/widgets/layouts/sheet_scaffold.dart';
import 'package:path_provider/path_provider.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:relative_time/relative_time.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:solar_network_foundation/solar_network_foundation.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:url_launcher/url_launcher.dart';

Color _monoInk(ThemeData theme) {
  return theme.brightness == Brightness.dark ? Colors.white : Colors.black;
}

Color _monoSurface(ThemeData theme, double opacity) {
  return Color.alphaBlend(
    _monoInk(theme).withOpacity(opacity),
    theme.colorScheme.surface,
  );
}

@RoutePage()
class AccountQrScreen extends HookConsumerWidget {
  const AccountQrScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userInfoProvider);
    final supportsPhysicalPassportScan =
        !kIsWeb &&
        (Platform.isAndroid ||
            Platform.isIOS ||
            Platform.operatingSystem == 'ohos');
    final theme = Theme.of(context);
    final selectedSection = useState<_QrSectionId?>(_QrSectionId.profile);
    final modeController = useMaterialTabController(initialLength: 2);
    final profileQrShot = useMemoized(ScreenshotController.new);

    if (user.value == null) {
      return AppScaffold(
        appBar: AppBar(title: Text('accountQrCodeTitle').tr()),
        body: const SizedBox.shrink(),
      );
    }

    final account = user.value!;
    final profileUrl = DeeplinkService().siteOrigin
        .replace(pathSegments: ['accounts', account.name])
        .toString();
    Future<Uint8List?> captureQrCard(ScreenshotController controller) async {
      return await controller.capture(
        pixelRatio: MediaQuery.of(context).devicePixelRatio,
      );
    }

    Future<void> shareQrImage(
      ScreenshotController controller, {
      required String fileName,
      String? fallbackText,
    }) async {
      try {
        final bytes = await captureQrCard(controller);
        if (bytes == null) return;

        if (kIsWeb) {
          if (fallbackText != null) {
            await SharePlus.instance.share(ShareParams(text: fallbackText));
          }
          return;
        }

        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/$fileName.png');
        await file.writeAsBytes(bytes, flush: true);
        await Share.shareXFiles([XFile(file.path)]);
      } catch (err) {
        showErrorAlert(err);
      }
    }

    Future<void> saveQrImage(
      ScreenshotController controller, {
      required String fileName,
    }) async {
      try {
        final bytes = await captureQrCard(controller);
        if (bytes == null) return;
        await FileSaver.instance.saveFile(
          name: fileName,
          bytes: bytes,
          fileExtension: 'png',
          mimeType: MimeType.png,
        );
        showSnackBar('accountQrImageSaved'.tr());
      } catch (err) {
        showErrorAlert(err);
      }
    }

    Future<void> openScanner() async {
      final value = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        builder: (context) => const _AccountQrScannerSheet(),
      );
      if (value == null || !context.mounted) return;

      final qrChallengeId = parseAuthQrChallengeId(value);
      if (qrChallengeId != null) {
        await handleQrLoginChallengeScan(
          context: context,
          ref: ref,
          qrChallengeId: qrChallengeId,
        );
        return;
      }

      // ponytail: matches /auth/device?code=XXXX-XXXX from the doc
      final deviceCode = _parseDeviceAuthUserCode(value);
      if (deviceCode != null) {
        await _checkAndShowDeviceApproval(context, ref, deviceCode);
        return;
      }

      final target = _resolveScannedAccountName(value);
      if (target != null) {
        await context.router.push(AccountProfileRoute(name: target));
        return;
      }

      final uri = Uri.tryParse(value);
      if (uri != null && lkmLinkToRoutePath(uri) != null) {
        eventBus.fire(LkmDeepLinkEvent(uri));
        return;
      }

      if (uri != null && (uri.hasScheme || uri.hasAuthority)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }

      showSnackBar('accountQrScanUnsupported'.tr());
    }

    Future<void> openNfcScanner() async {
      if (!supportsPhysicalPassportScan) return;
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useRootNavigator: true,
        builder: (context) => const _PhysicalPassportScanSheet(),
      );
    }

    Widget buildProfileMode() {
      return Screenshot(
        controller: profileQrShot,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _QrPanel(
              data: profileUrl,
              theme: theme,
              embedImage: account.profilePicture != null
                  ? CloudImageWidget.provider(
                      file: account.profilePicture!,
                      serverUrl: ref.watch(lkmServerUrlProvider),
                    )
                  : null,
            ),
            const Gap(16),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => shareQrImage(
                      profileQrShot,
                      fileName: 'profile-qr',
                      fallbackText: profileUrl,
                    ),
                    icon: const Icon(Symbols.share),
                    label: Text('share').tr(),
                  ),
                ),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () =>
                        saveQrImage(profileQrShot, fileName: 'profile-qr'),
                    icon: const Icon(Symbols.download),
                    label: Text('save').tr(),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final modeContent = switch (selectedSection.value) {
      _QrSectionId.profile => buildProfileMode(),
      _QrSectionId.deviceAuth => const _DeviceAuthSection(),
      null => buildProfileMode(),
    };

    return AppScaffold(
      appBar: AppBar(
        title: Text('accountQrCodeTitle').tr(),
        leading: const AutoLeadingButton(),
        actions: [
          if (supportsPhysicalPassportScan)
            IconButton(
              onPressed: openNfcScanner,
              tooltip: 'scanPhysicalPassport'.tr(),
              icon: const Icon(Symbols.nfc),
            ),
          IconButton(
            onPressed: openScanner,
            tooltip: 'accountQrScannerTitle'.tr(),
            icon: const Icon(Symbols.qr_code_scanner),
          ),
          const Gap(8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _QrIdentityHero(
            account: account,
            profileUrl: profileUrl,
            theme: theme,
          ),
          const Gap(20),
          _QrModeTabBar(
            controller: modeController,
            onTap: (index) {
              selectedSection.value = _QrSectionId.values[index];
            },
          ),
          const Gap(16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: KeyedSubtree(
              key: ValueKey(selectedSection.value),
              child: _QrContentFrame(
                title: switch (selectedSection.value) {
                  _QrSectionId.profile => 'accountQrProfileSectionTitle'.tr(),
                  _QrSectionId.deviceAuth =>
                    'accountQrDeviceAuthSectionTitle'.tr(),
                  null => 'accountQrProfileSectionTitle'.tr(),
                },
                subtitle: switch (selectedSection.value) {
                  _QrSectionId.profile => 'accountQrCodeHint'.tr(),
                  _QrSectionId.deviceAuth => 'accountQrDeviceAuthHint'.tr(),
                  null => 'accountQrCodeHint'.tr(),
                },
                child: modeContent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QrIdentityHero extends StatelessWidget {
  final SnAccount account;
  final String profileUrl;
  final ThemeData theme;

  const _QrIdentityHero({
    required this.account,
    required this.profileUrl,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final hasBackground = account.profile.background != null;
    final ink = hasBackground ? Colors.white : _monoInk(theme);
    final heroColor = _monoSurface(theme, 0.08);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        color: heroColor,
        child: Stack(
          children: [
            if (hasBackground)
              Positioned.fill(
                child: CloudImageWidget(
                  file: account.profile.background!,
                  fit: BoxFit.cover,
                  imageOnly: true,
                ),
              ),
            if (hasBackground)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.12),
                        Colors.black.withOpacity(0.78),
                      ],
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Symbols.qr_code_2, size: 20, color: ink),
                      const Gap(8),
                      Text(
                        'Solarpass',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: ink.withOpacity(0.82),
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      Icon(Symbols.verified_user, size: 18, color: ink),
                    ],
                  ),
                  const Gap(48),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (account.profile.picture != null)
                        ClipOval(
                          child: SizedBox(
                            width: 52,
                            height: 52,
                            child: CloudImageWidget(
                              file: account.profile.picture!,
                              fit: BoxFit.cover,
                              imageOnly: true,
                            ),
                          ),
                        ),
                      if (account.profile.picture != null) const Gap(12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              account.nick,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: ink,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const Gap(3),
                            Text(
                              '@${account.name}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: ink.withOpacity(0.72),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Gap(18),
                  Row(
                    children: [
                      Icon(
                        Symbols.link,
                        size: 16,
                        color: ink.withOpacity(0.82),
                      ),
                      const Gap(8),
                      Expanded(
                        child: Text(
                          profileUrl,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: ink.withOpacity(0.78),
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QrModeTabBar extends StatelessWidget {
  final TabController controller;
  final ValueChanged<int> onTap;

  const _QrModeTabBar({required this.controller, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = _monoInk(theme);

    return Material(
      color: _monoSurface(theme, 0.06),
      borderRadius: BorderRadius.circular(16),
      child: TabBar(
        controller: controller,
        onTap: onTap,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: _monoSurface(theme, 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: ink,
        unselectedLabelColor: ink.withOpacity(0.58),
        labelStyle: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: theme.textTheme.labelLarge,
        padding: const EdgeInsets.all(4),
        tabs: [
          Tab(
            icon: const Icon(Symbols.person, size: 18),
            text: 'accountQrProfileSectionTitle'.tr(),
          ),
          Tab(
            icon: const Icon(Symbols.phonelink_lock, size: 18),
            text: 'accountQrDeviceAuthSectionTitle'.tr(),
          ),
        ],
      ),
    );
  }
}

class _QrContentFrame extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _QrContentFrame({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = _monoInk(theme);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: _monoSurface(theme, 0.045),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ink.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const Gap(4),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: ink.withOpacity(0.62),
            ),
          ),
          const Gap(18),
          child,
        ],
      ),
    );
  }
}

class _QrDataStrip extends StatelessWidget {
  final String label;
  final String value;
  final String? detail;

  const _QrDataStrip({required this.label, required this.value}) : detail = null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = _monoInk(theme);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _monoSurface(theme, 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: ink.withOpacity(0.62),
            ),
          ),
          const Gap(6),
          SelectableText(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
              fontFamily: 'monospace',
            ),
          ),
          if (detail != null) ...[
            const Gap(10),
            Text(
              detail!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: ink.withOpacity(0.62),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QrPanel extends StatelessWidget {
  final String data;
  final ImageProvider<Object>? embedImage;
  final ThemeData theme;

  const _QrPanel({required this.data, required this.theme, this.embedImage});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(28),
        ),
        child: QrImageView(
          data: data,
          version: QrVersions.auto,
          size: 240,
          embeddedImage: embedImage,
          embeddedImageStyle: QrEmbeddedImageStyle(size: Size(40, 40)),
          errorCorrectionLevel: QrErrorCorrectLevel.H,
          eyeStyle: QrEyeStyle(
            eyeShape: QrEyeShape.circle,
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
          dataModuleStyle: QrDataModuleStyle(
            dataModuleShape: QrDataModuleShape.circle,
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
          backgroundColor: theme.colorScheme.surface,
        ),
      ),
    );
  }
}

enum _QrSectionId { profile, deviceAuth }

class _AccountQrScannerSheet extends StatefulWidget {
  const _AccountQrScannerSheet();

  @override
  State<_AccountQrScannerSheet> createState() => _AccountQrScannerSheetState();
}

class _AccountQrScannerSheetState extends State<_AccountQrScannerSheet> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    torchEnabled: false,
  );
  bool _hasScanned = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_hasScanned) return;

    for (final barcode in capture.barcodes) {
      final code = barcode.rawValue;
      if (code != null && code.isNotEmpty) {
        setState(() => _hasScanned = true);
        await _controller.stop();
        if (!mounted) return;
        Navigator.of(context).pop(code);
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SheetScaffold(
      titleText: 'accountQrScannerTitle'.tr(),
      heightFactor: 0.88,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    MobileScanner(controller: _controller, onDetect: _onDetect),
                    Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _monoInk(theme).withOpacity(0.84),
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      child: Row(
                        children: [
                          IconButton.filledTonal(
                            onPressed: () => _controller.toggleTorch(),
                            icon: ValueListenableBuilder(
                              valueListenable: _controller,
                              builder: (context, state, child) {
                                return Icon(
                                  state.torchState == TorchState.on
                                      ? Symbols.flashlight_on
                                      : Symbols.flashlight_off,
                                );
                              },
                            ),
                          ),
                          const Gap(16),
                          IconButton.filledTonal(
                            onPressed: () => _controller.switchCamera(),
                            icon: const Icon(Symbols.cameraswitch),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Gap(24),
        ],
      ),
    );
  }
}

String? _parseDeviceAuthUserCode(String rawValue) {
  final value = rawValue.trim();
  if (value.isEmpty) return null;

  // Direct user code: XXXX-XXXX
  final codePattern = RegExp(r'^[A-Z]{4}-[A-Z]{4}$');
  if (codePattern.hasMatch(value.toUpperCase())) {
    return value.toUpperCase();
  }

  // Verification URI with code param: /auth/device?code=XXXX-XXXX
  final uri = Uri.tryParse(value);
  if (uri != null) {
    final code = uri.queryParameters['code'];
    if (code != null && codePattern.hasMatch(code.toUpperCase())) {
      return code.toUpperCase();
    }
  }

  return null;
}

String? _resolveScannedAccountName(String rawValue) {
  final value = rawValue.trim();
  if (value.isEmpty) return null;

  final uri = Uri.tryParse(value);
  if (uri != null) {
    final segments = uri.pathSegments;
    final isLkmHost = isLkmWebUri(uri);
    if (isLkmHost && segments.length >= 2 && segments.first == 'accounts') {
      final name = segments[1].trim();
      return name.isEmpty ? null : name;
    }
  }

  if (!value.contains(' ') && !value.contains('/') && !value.contains('@')) {
    return value;
  }

  return null;
}

String _qrLoginStatusName(int status) {
  return switch (status) {
    1 => 'loginQrCodeStatusScanned'.tr(),
    2 => 'loginQrCodeStatusApproved'.tr(),
    3 => 'loginQrCodeStatusDeclined'.tr(),
    4 => 'expired'.tr(),
    _ => 'loginQrCodeStatusPending'.tr(),
  };
}

/// Terminal state for a QR login challenge, or null while it is still open.
AuthConsentOutcome? _qrLoginOutcome(int status, bool expiredByClock) {
  return switch (status) {
    2 => AuthConsentOutcome.approved,
    3 => AuthConsentOutcome.declined,
    4 => AuthConsentOutcome.expired,
    _ => expiredByClock ? AuthConsentOutcome.expired : null,
  };
}

class _QrLoginChallengeSnapshot {
  final String qrChallengeId;
  final String authChallengeId;
  final int status;
  final DateTime? expiresAt;
  final String? deviceName;
  final int? platform;

  const _QrLoginChallengeSnapshot({
    required this.qrChallengeId,
    required this.authChallengeId,
    required this.status,
    this.expiresAt,
    this.deviceName,
    this.platform,
  });

  factory _QrLoginChallengeSnapshot.fromJson(Map<String, dynamic> json) {
    final rawExpiry = json['expires_at'];
    return _QrLoginChallengeSnapshot(
      qrChallengeId: json['qr_challenge_id'] as String,
      authChallengeId: json['auth_challenge_id'] as String,
      status: switch (json['status']) {
        num value => value.toInt(),
        String value => switch (value.toLowerCase()) {
          'scanned' => 1,
          'approved' => 2,
          'declined' => 3,
          'expired' => 4,
          _ => 0,
        },
        _ => 0,
      },
      expiresAt: rawExpiry is String ? DateTime.tryParse(rawExpiry) : null,
      deviceName: json['device_name'] as String?,
      platform: (json['platform'] as num?)?.toInt(),
    );
  }
}

Future<void> handleQrLoginChallengeScan({
  required BuildContext context,
  required WidgetRef ref,
  required String qrChallengeId,
}) async {
  try {
    showLoadingModal(context);
    final client = ref.read(lkmApiSessionProvider).client.dio;

    try {
      await client.post('/auth/qr/$qrChallengeId/scan');
    } on DioException catch (err) {
      if (!{400, 409}.contains(err.response?.statusCode)) rethrow;
    }

    final snapshotResp = await client.get('/auth/qr/$qrChallengeId');
    final snapshot = _QrLoginChallengeSnapshot.fromJson(
      Map<String, dynamic>.from(snapshotResp.data as Map),
    );

    // LKM 的扫码会话没有独立的 auth challenge（scopes 由会话自身承载），审批页
    // 只需要请求设备信息，故不再额外拉 challenge。
    const SnAuthChallenge? challenge = null;

    if (!context.mounted) return;
    hideLoadingModal(context);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (context) => _QrLoginApprovalSheet(
        qrChallengeId: qrChallengeId,
        snapshot: snapshot,
        challenge: challenge,
      ),
    );
  } catch (err) {
    if (context.mounted) hideLoadingModal(context);
    showErrorAlert(err);
  }
}

/// Consent sheet for a QR login challenge scanned from another device.
///
/// The QR flow has no OAuth client, so the evidence shown is the requesting
/// device (name, platform, IP, location) plus the scopes carried on the linked
/// auth challenge. Polls while open so the sheet reflects a decision made
/// elsewhere, and ends on an explicit terminal screen instead of stale buttons.
class _QrLoginApprovalSheet extends HookConsumerWidget {
  final String qrChallengeId;
  final _QrLoginChallengeSnapshot snapshot;
  final SnAuthChallenge? challenge;

  const _QrLoginApprovalSheet({
    required this.qrChallengeId,
    required this.snapshot,
    required this.challenge,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final account = ref.watch(userInfoProvider).value;

    final isBusy = useState(false);
    final remaining = useState<int?>(null);
    final status = useState(snapshot.status);
    final error = useState<String?>(null);
    final decidedElsewhere = useState(false);
    final settled = useRef(false);

    useEffect(() {
      final expiry = snapshot.expiresAt;
      if (expiry == null) return null;
      void syncRemaining() {
        final diff = expiry.difference(DateTime.now()).inSeconds;
        remaining.value = diff > 0 ? diff : 0;
      }

      syncRemaining();
      final timer = Timer.periodic(const Duration(seconds: 1), (_) {
        syncRemaining();
      });
      return timer.cancel;
    }, [snapshot.qrChallengeId]);

    final expiredByClock = remaining.value != null && remaining.value! <= 0;
    final outcome = _qrLoginOutcome(status.value, expiredByClock);

    useEffect(() {
      if (outcome != null) return null;

      Future<void> poll() async {
        if (settled.value) return;
        final current = status.value;
        if (current == 2 || current == 3 || current == 4) return;
        try {
          final client = ref.read(lkmApiSessionProvider).client.dio;
          final resp = await client.get('/auth/qr/$qrChallengeId');
          if (settled.value) return;
          final latest = _QrLoginChallengeSnapshot.fromJson(
            Map<String, dynamic>.from(resp.data as Map),
          );
          if (latest.status != status.value) {
            if (latest.status != 0 && latest.status != 1) {
              decidedElsewhere.value = true;
            }
            status.value = latest.status;
          }
        } on DioException catch (err) {
          // A vanished challenge is equivalent to expiry.
          if (err.response?.statusCode == 404 && !settled.value) {
            decidedElsewhere.value = true;
            status.value = 4;
          }
        } catch (_) {
          // Best effort; the next tick retries.
        }
      }

      final timer = Timer.periodic(const Duration(seconds: 2), (_) => poll());
      return timer.cancel;
    }, [qrChallengeId, outcome]);

    final deviceName =
        challenge?.deviceName ?? snapshot.deviceName ?? 'unknownDevice'.tr();
    final platform = challenge?.platform ?? snapshot.platform;
    final location = [
      challenge?.city,
      challenge?.country,
    ].whereType<String>().where((s) => s.isNotEmpty).join(', ');
    final scopes =
        challenge?.scopes.map((scope) => scope.toString()).toList() ??
        const <String>[];

    Future<void> resolveQrLogin(bool approve) async {
      if (isBusy.value || outcome != null) return;
      isBusy.value = true;
      error.value = null;
      try {
        final client = ref.read(lkmApiSessionProvider).client.dio;
        // LKM 的批准端点直接签发新设备令牌；不要求 step-up 提权（与 Solar 不同），
        // 保留 withSudoRetry 只是为了在服务端未来返回 sudo 提示时能复用同一流程。
        await withSudoRetry(
          context,
          ref,
          () => client.post(
            '/auth/qr/$qrChallengeId/${approve ? 'approve' : 'decline'}',
          ),
          onBeforePrompt: () => isBusy.value = false,
        );
        settled.value = true;
        decidedElsewhere.value = false;
        status.value = approve ? 2 : 3;
        if (!context.mounted) return;
        showSnackBar(
          approve
              ? 'qrLoginApprovedByYou'.tr(args: [deviceName])
              : 'qrLoginDeclinedByYou'.tr(args: [deviceName]),
        );
      } catch (err) {
        error.value = _deviceAuthErrorMessage(err);
      } finally {
        isBusy.value = false;
      }
    }

    final title = 'qrLoginApprovalTitle'.tr();

    if (outcome != null) {
      return SheetScaffold(
        titleText: title,
        heightFactor: 0.7,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: AuthResolvedPanel(
              outcome: outcome,
              remoteNote: decidedElsewhere.value
                  ? 'authConsentResolvedElsewhere'.tr()
                  : null,
            ),
          ),
        ),
      );
    }

    return SheetScaffold(
      titleText: title,
      heightFactor: 0.88,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthRequestingAppCard(
                        appName: deviceName,
                        fallbackIcon: authPlatformIcon(platform),
                        subtitle: Text(
                          authPlatformName(platform),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const Gap(18),
                      Container(
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Column(
                          children: [
                            AuthFactRow(
                              label: 'loginQrCodeStatusLabel'.tr(),
                              value: _qrLoginStatusName(status.value),
                            ),
                            AuthFactRow(
                              label: 'challengeIpAddress'.tr(),
                              value: challenge?.ipAddress,
                            ),
                            AuthFactRow(
                              label: 'challengeLocation'.tr(),
                              value: location.isNotEmpty
                                  ? location
                                  : 'unknown'.tr(),
                            ),
                            if (challenge != null)
                              AuthFactRow(
                                label: 'challengeRequested'.tr(),
                                value: RelativeTime(
                                  context,
                                ).format(challenge!.createdAt),
                              ),
                            if (remaining.value != null)
                              AuthFactRow(
                                label: 'challengeExpiresIn'.tr(),
                                value: 'challengeSeconds'.tr(
                                  args: ['${remaining.value}'],
                                ),
                                valueColor: remaining.value! < 60
                                    ? scheme.error
                                    : null,
                              ),
                          ],
                        ),
                      ),
                      const Gap(20),
                      Row(
                        children: [
                          Icon(Symbols.shield, size: 16, color: scheme.primary),
                          const Gap(8),
                          Text(
                            'authorizeAppRequestedPermissions'.tr(),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const Gap(12),
                      AuthScopeList(scopes: scopes, dense: true),
                      const Gap(12),
                      if (account != null)
                        AuthAuthorityCard(
                          label: 'authConsentApprovingAs'.tr(),
                          accountName: account.nick.isNotEmpty
                              ? account.nick
                              : account.name,
                          accountHandle: account.name,
                          picture: account.profile.picture,
                        ),
                      const Gap(12),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Symbols.verified_user,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                            const Gap(10),
                            Expanded(
                              child: Text(
                                'qrLoginApprovalDescription'.tr(),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (error.value != null) ...[
                        const Gap(12),
                        AuthInlineError(message: error.value),
                      ],
                    ],
                  ),
                ),
              ),
              const Gap(16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isBusy.value
                          ? null
                          : () => resolveQrLogin(false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text('decline'.tr()),
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: FilledButton(
                      onPressed: isBusy.value
                          ? null
                          : () => resolveQrLogin(true),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: isBusy.value
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text('approve'.tr()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A device-code authorization request — the payload backing the verification
/// page at `/auth/device`.
class _DeviceAuthRequest {
  final String userCode;
  final String status;
  final DateTime? expiresAt;

  /// Server-suggested polling interval for the status endpoint.
  final int pollIntervalSeconds;
  final AuthorizeClientInfo clientInfo;

  /// LKM 的设备码只带请求设备信息，没有 OAuth client；展示时回落到设备名。
  final String? deviceName;
  final int? platform;

  const _DeviceAuthRequest({
    required this.userCode,
    required this.status,
    required this.clientInfo,
    this.expiresAt,
    this.pollIntervalSeconds = 3,
    this.deviceName,
    this.platform,
  });

  String get displayName {
    final name = clientInfo.clientName.trim();
    if (name.isNotEmpty && name != 'Unknown App') return name;
    final device = deviceName?.trim();
    return device != null && device.isNotEmpty ? device : 'unknownDevice'.tr();
  }

  bool get isPending => status == 'pending';

  factory _DeviceAuthRequest.fromJson(
    String userCode,
    Map<String, dynamic> json,
  ) {
    final reported = (json['user_code'] as String?)?.trim();
    return _DeviceAuthRequest(
      userCode: reported != null && reported.isNotEmpty ? reported : userCode,
      status: (json['status'] as String?)?.trim().toLowerCase() ?? 'pending',
      expiresAt: _readExpiry(json),
      pollIntervalSeconds: ((json['interval'] as num?)?.toInt() ?? 3).clamp(
        2,
        10,
      ),
      clientInfo: AuthorizeClientInfo.fromJson(json),
      deviceName: json['device_name'] as String?,
      platform: (json['platform'] as num?)?.toInt(),
    );
  }

  /// Prefer the server-relative `expires_in` over `expires_at` so a device with
  /// a skewed clock cannot make a live request look expired.
  static DateTime? _readExpiry(Map<String, dynamic> json) {
    final expiresIn = json['expires_in'];
    if (expiresIn is num && expiresIn > 0) {
      return DateTime.now().add(Duration(seconds: expiresIn.toInt()));
    }
    final raw = json['expires_at'];
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }
}

Future<_DeviceAuthRequest> _fetchDeviceAuthRequest(
  WidgetRef ref,
  String userCode,
) async {
  final client = ref.read(lkmApiSessionProvider).client.dio;
  final response = await client.get(
    '/auth/qr/device-code/${Uri.encodeComponent(userCode)}/status',
  );
  return _DeviceAuthRequest.fromJson(
    userCode,
    Map<String, dynamic>.from(response.data as Map),
  );
}

/// The terminal state of a device-code request, or null while it can still be
/// decided. [expiredByClock] covers the gap between the local countdown hitting
/// zero and the next status poll landing.
AuthConsentOutcome? _deviceAuthOutcome(String status, bool expiredByClock) {
  switch (status) {
    case 'approved':
      return AuthConsentOutcome.approved;
    case 'declined':
      return AuthConsentOutcome.declined;
    case 'expired':
      return AuthConsentOutcome.expired;
  }
  return expiredByClock ? AuthConsentOutcome.expired : null;
}

String _deviceAuthErrorMessage(Object err) {
  if (err is DioException) {
    // A declined elevation is surfaced as "not completed", never as the raw
    // 403 the server still reports for the un-elevated retry.
    if (isSudoRequired(err)) return 'sudoNotCompleted'.tr();
    final statusCode = err.response?.statusCode;
    if (statusCode == 404) return 'accountQrDeviceAuthInvalidCode'.tr();
    if (statusCode == 400) return 'accountQrDeviceAuthNoLongerPending'.tr();
    final apiError = ApiError.tryParse(err);
    final message = apiError?.displayMessage.trim();
    if (message != null && message.isNotEmpty) return message;
    return err.message ?? 'unknownError'.tr();
  }
  return err.toString();
}

Future<void> _openDeviceAuthFlow(BuildContext context, WidgetRef ref) async {
  final userCode = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (context) => const _DeviceAuthUserCodeSheet(),
  );
  if (userCode == null || !context.mounted) return;
  await _checkAndShowDeviceApproval(context, ref, userCode);
}

/// Device-code entry. Mirrors the web page's "check that the code matches"
/// framing: one box per character, grouped `XXXX-XXXX`, and the action stays
/// disabled until the code is complete.
class _DeviceAuthUserCodeSheet extends HookWidget {
  const _DeviceAuthUserCodeSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final code = useState('');

    final isComplete = code.value.length == kAuthUserCodeLength;

    void submit() {
      if (!isComplete) return;
      Navigator.of(context).pop(formatAuthUserCode(code.value));
    }

    return SheetScaffold(
      titleText: 'accountQrDeviceAuthEnterCode'.tr(),
      heightFactor: 0.55,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'accountQrDeviceAuthEnterCodeHint'.tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const Gap(20),
            AuthUserCodeInput(
              autofocus: true,
              onChanged: (value) => code.value = value,
              onSubmitted: (_) => submit(),
            ),
            const Spacer(),
            FilledButton(
              onPressed: isComplete ? submit : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text('accountQrDeviceAuthCheck'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _checkAndShowDeviceApproval(
  BuildContext context,
  WidgetRef ref,
  String userCode,
) async {
  try {
    showLoadingModal(context);
    final request = await _fetchDeviceAuthRequest(ref, userCode);
    if (context.mounted) hideLoadingModal(context);
    if (!context.mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (context) => _DeviceAuthApprovalSheet(request: request),
    );
  } on DioException catch (err) {
    if (context.mounted) hideLoadingModal(context);
    if (err.response?.statusCode == 404) {
      showErrorAlert('accountQrDeviceAuthInvalidCode'.tr());
    } else {
      showErrorAlert(err);
    }
  } catch (err) {
    if (context.mounted) hideLoadingModal(context);
    showErrorAlert(err);
  }
}

class _DeviceAuthSection extends HookConsumerWidget {
  const _DeviceAuthSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'accountQrDeviceAuthDescription'.tr(),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const Gap(16),
        _DeviceAuthStep(index: 1, text: 'accountQrDeviceAuthStepOpen'.tr()),
        const Gap(10),
        _DeviceAuthStep(index: 2, text: 'accountQrDeviceAuthStepEnter'.tr()),
        const Gap(20),
        FilledButton.icon(
          onPressed: () => _openDeviceAuthFlow(context, ref),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          icon: const Icon(Symbols.vpn_key),
          label: Text('accountQrDeviceAuthEnterCode'.tr()),
        ),
      ],
    );
  }
}

class _DeviceAuthStep extends StatelessWidget {
  final int index;
  final String text;

  const _DeviceAuthStep({required this.index, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$index',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        const Gap(10),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
          ),
        ),
      ],
    );
  }
}

/// The device-code consent sheet.
///
/// Mirrors `auth/device` on the web: the requesting application with its
/// publisher and verification mark, the user code to compare against the
/// requesting device, the requested permissions in plain language, who is
/// approving, and a terminal screen once the request can no longer be decided.
class _DeviceAuthApprovalSheet extends HookConsumerWidget {
  final _DeviceAuthRequest request;

  const _DeviceAuthApprovalSheet({required this.request});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final account = ref.watch(userInfoProvider).value;

    final isBusy = useState(false);
    final status = useState(request.status);
    final remaining = useState<int?>(null);
    final error = useState<String?>(null);

    /// Set when we learn the outcome from a poll rather than from our own tap,
    /// so the end state can say the decision was made elsewhere.
    final decidedElsewhere = useState(false);
    final settled = useRef(false);

    final clientId = request.clientInfo.clientId;
    final profile = clientId == null
        ? null
        : ref.watch(publicAppProvider(clientId)).value;

    useEffect(() {
      final expiry = request.expiresAt;
      if (expiry == null) return null;
      void sync() {
        final diff = expiry.difference(DateTime.now()).inSeconds;
        remaining.value = diff > 0 ? diff : 0;
      }

      sync();
      final timer = Timer.periodic(const Duration(seconds: 1), (_) => sync());
      return timer.cancel;
    }, [request.userCode]);

    final expiredByClock = remaining.value != null && remaining.value! <= 0;
    final outcome = _deviceAuthOutcome(status.value, expiredByClock);

    // Poll while the request is still decidable so a decision made on the web
    // verification page closes the loop here instead of leaving stale buttons.
    // The status endpoint is unauthenticated and cheap; failures are transient
    // and retried on the next tick.
    useEffect(() {
      if (outcome != null) return null;

      Future<void> poll() async {
        if (settled.value || status.value != 'pending') return;
        try {
          final latest = await _fetchDeviceAuthRequest(ref, request.userCode);
          if (settled.value) return;
          if (latest.expiresAt != null) {
            final diff = latest.expiresAt!.difference(DateTime.now()).inSeconds;
            remaining.value = diff > 0 ? diff : 0;
          }
          if (!latest.isPending) {
            decidedElsewhere.value = true;
            status.value = latest.status;
          }
        } catch (_) {
          // Best effort; the next tick retries.
        }
      }

      final timer = Timer.periodic(
        Duration(seconds: request.pollIntervalSeconds),
        (_) => poll(),
      );
      return timer.cancel;
    }, [request.userCode, outcome]);

    Future<void> resolve(bool approve) async {
      if (isBusy.value || outcome != null) return;
      isBusy.value = true;
      error.value = null;
      try {
        final client = ref.read(lkmApiSessionProvider).client.dio;
        // LKM 的设备码批准直接签发令牌，不额外要求提权；保留同一个重试包装，
        // 以便服务端以后引入 step-up 时无需再改调用点。
        await withSudoRetry(
          context,
          ref,
          () => client.post(
            '/auth/qr/device-code/${Uri.encodeComponent(request.userCode)}'
            '/${approve ? 'approve' : 'decline'}',
          ),
          onBeforePrompt: () => isBusy.value = false,
        );
        settled.value = true;
        decidedElsewhere.value = false;
        status.value = approve ? 'approved' : 'declined';
        if (!context.mounted) return;
        showSnackBar(
          approve
              ? 'accountQrDeviceAuthApproved'.tr()
              : 'accountQrDeviceAuthDeclined'.tr(),
        );
      } catch (err) {
        error.value = _deviceAuthErrorMessage(err);
      } finally {
        isBusy.value = false;
      }
    }

    final title = 'accountQrDeviceAuthApprovalTitle'.tr();

    if (outcome != null) {
      return SheetScaffold(
        titleText: title,
        heightFactor: 0.7,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: AuthResolvedPanel(
              outcome: outcome,
              remoteNote: decidedElsewhere.value
                  ? 'authConsentResolvedElsewhere'.tr()
                  : null,
            ),
          ),
        ),
      );
    }

    final appName = request.displayName;
    final scopes = request.clientInfo.scopes;

    return SheetScaffold(
      titleText: title,
      heightFactor: 0.88,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthRequestingAppCard.fromClient(
                        clientName: appName,
                        clientPicture: request.clientInfo.picture,
                        clientDescription: request.clientInfo.description,
                        clientHomeUri: request.clientInfo.homeUri,
                        profile: profile,
                      ),
                      const Gap(20),
                      AuthUserCodeCard(userCode: request.userCode),
                      const Gap(20),
                      Row(
                        children: [
                          Icon(Symbols.shield, size: 16, color: scheme.primary),
                          const Gap(8),
                          Text(
                            'authorizeAppRequestedPermissions'.tr(),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const Gap(12),
                      AuthScopeList(scopes: scopes, dense: true),
                      const Gap(12),
                      if (account != null)
                        AuthAuthorityCard(
                          label: 'authConsentApprovingAs'.tr(),
                          accountName: account.nick.isNotEmpty
                              ? account.nick
                              : account.name,
                          accountHandle: account.name,
                          picture: account.profile.picture,
                        ),
                      const Gap(12),
                      if (remaining.value != null)
                        AuthFactRow(
                          dense: true,
                          icon: Symbols.timer,
                          label: 'challengeExpiresIn'.tr(),
                          value: 'challengeSeconds'.tr(
                            args: ['${remaining.value}'],
                          ),
                          valueColor: remaining.value! < 60
                              ? scheme.error
                              : null,
                        ),
                      if (error.value != null) ...[
                        const Gap(8),
                        AuthInlineError(message: error.value),
                      ],
                    ],
                  ),
                ),
              ),
              const Gap(16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isBusy.value ? null : () => resolve(false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text('decline'.tr()),
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: FilledButton(
                      onPressed: isBusy.value ? null : () => resolve(true),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: isBusy.value
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text('approve'.tr()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhysicalPassportScanSheet extends ConsumerStatefulWidget {
  const _PhysicalPassportScanSheet();

  @override
  ConsumerState<_PhysicalPassportScanSheet> createState() =>
      _PhysicalPassportScanSheetState();
}

class _PhysicalPassportScanSheetState
    extends ConsumerState<_PhysicalPassportScanSheet> {
  bool _isScanning = false;
  SnScanResult? _scanResult;
  String? _error;
  String? _scannedUid; // For claim flow
  bool _isClaiming = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SheetScaffold(
      heightFactor: 0.5,
      titleText: 'scanPhysicalPassport'.tr(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_scanResult == null)
              ...([
                Text(
                  'scanPhysicalPassportDescription'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const Gap(24),
              ]),
            if (_scanResult == null) ...[
              FilledButton.tonalIcon(
                onPressed: _isScanning ? null : _scanPassport,
                icon: _isScanning
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Symbols.nfc),
                label: Text(
                  _isScanning
                      ? 'scanning'.tr()
                      : 'scanPhysicalPassportButton'.tr(),
                ),
              ),
              if (_error != null) ...[
                const Gap(16),
                Card(
                  elevation: 0,
                  color: colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Symbols.error,
                          color: colorScheme.onErrorContainer,
                          size: 20,
                        ),
                        const Gap(8),
                        Expanded(
                          child: Text(
                            _error!,
                            style: TextStyle(
                              color: colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ] else ...[
              _PhysicalPassportScanResultCard(
                passport: _scanResult!,
                onScanAgain: () {
                  setState(() {
                    _scanResult = null;
                    _error = null;
                    _scannedUid = null;
                  });
                },
              ),
              if (_scanResult!.actions.contains("claim_tag") &&
                  _scannedUid != null) ...[
                const Gap(8),
                FilledButton.icon(
                  onPressed: (_isScanning || _isClaiming)
                      ? null
                      : () => _claimTag(_scanResult!.id),
                  icon: _isClaiming
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Symbols.card_membership),
                  label: Text('claimTag').tr(),
                ),
              ],
            ],
            const Gap(16),
          ],
        ),
      ),
    );
  }

  Future<void> _scanPassport() async {
    setState(() {
      _isScanning = true;
      _error = null;
    });

    try {
      final availability = await NfcScanService().checkAvailability();
      if (availability != NFCAvailability.available) {
        setState(() {
          _error = 'nfcNotAvailable'.tr();
          _isScanning = false;
        });
        return;
      }

      final tag = await NfcScanService().scanTag();

      if (tag.ndefAvailable != true) {
        setState(() {
          _error = 'nfcTagNotNdef'.tr();
          _isScanning = false;
        });
        return;
      }

      final records = await NfcScanService().readNdefRecords(tag);
      if (records.isEmpty) {
        setState(() {
          _error = 'nfcTagEmpty'.tr();
          _isScanning = false;
        });
        return;
      }

      final firstRecord = records.first;
      if (firstRecord is! UriRecord || firstRecord.uri == null) {
        setState(() {
          _error = 'nfcTagInvalid'.tr();
          _isScanning = false;
        });
        return;
      }
      final uri = firstRecord.uri!;

      final client = ref.read(accountNetworkClientProvider);
      SnScanResult? result;

      // Check if URI has a path segment (unencrypted tag with entry ID)
      // e.g., lkm://phpass/{tag_id}
      if (uri.host == 'phpass' && uri.pathSegments.isNotEmpty) {
        final tagId = uri.pathSegments.first;
        final response = await client.dio.get('/stargate/nfc/tags/$tagId');
        result = SnScanResult.fromJson(response.data);
      } else {
        // Forward all query parameters directly to /stargate/nfc
        // This handles both encrypted (e, c, mac) and unencrypted (uid) tags
        final queryParams = uri.queryParameters;
        if (queryParams.isEmpty) {
          setState(() {
            _error = 'nfcTagInvalid'.tr();
            _isScanning = false;
          });
          return;
        }
        final response = await client.dio.get(
          '/stargate/nfc',
          queryParameters: {...queryParams, 'tag': tag.id},
        );
        result = SnScanResult.fromJson(response.data);
      }

      setState(() {
        _scanResult = result;
        _isScanning = false;
        _scannedUid = tag.id;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isScanning = false;
      });
    } finally {
      // Always finish NFC session to prevent iOS session leak
      await NfcScanService().finish();
    }
  }

  Future<void> _claimTag(String recordId) async {
    setState(() => _isClaiming = true);

    try {
      final client = ref.read(accountNetworkClientProvider);
      await client.dio.post(
        '/stargate/nfc/tags/claim',
        data: {'record_id': recordId},
      );

      // Refresh the scan result to show claimed status
      final response = await client.dio.get('/stargate/nfc/tags/$recordId');
      final result = SnScanResult.fromJson(response.data);

      setState(() {
        _scanResult = result;
        _isClaiming = false;
      });

      if (mounted) {
        showSnackBar('tagClaimed'.tr());
      }
    } catch (e) {
      setState(() => _isClaiming = false);
      if (mounted) {
        showErrorAlert(e);
      }
    }
  }
}

class _PhysicalPassportScanResultCard extends StatelessWidget {
  final SnScanResult passport;
  final VoidCallback onScanAgain;

  const _PhysicalPassportScanResultCard({
    required this.passport,
    required this.onScanAgain,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = _monoInk(theme);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (passport.account != null)
          Card(
            margin: EdgeInsets.zero,
            child: InkWell(
              child: AccountNameplate(
                name: passport.account!.name,
                isOutlined: false,
              ),
              onTap: () {
                context.router.push(
                  AccountProfileRoute(name: passport.account!.name),
                );
              },
            ),
          )
        else
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            color: _monoSurface(theme, 0.08),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Symbols.check_circle,
                        color: ink.withOpacity(0.84),
                        size: 20,
                      ),
                      const Gap(8),
                      Text(
                        'physicalPassportScanned'.tr(),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: ink.withOpacity(0.84),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Gap(12),
                  Text(
                    'ID: ${passport.id}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(fontFamily: 'monospace'),
                  ),
                  const Gap(12),
                  Text(
                    'tagNotClaimed',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ).tr(),
                ],
              ),
            ),
          ),
        const Gap(24),
        OutlinedButton.icon(
          onPressed: onScanAgain,
          icon: const Icon(Symbols.nfc),
          label: Text('scanAnother').tr(),
        ),
      ],
    );
  }
}

final scanPhysicalPassportProvider = FutureProvider.autoDispose
    .family<SnScanResult, String>((ref, id) async {
      final client = ref.watch(accountNetworkClientProvider);
      final response = await client.dio.get('/stargate/nfc/tags/$id');
      return SnScanResult.fromJson(response.data);
    });

final scanPhysicalPassportByParamsProvider = FutureProvider.autoDispose
    .family<SnScanResult, Map<String, String>>((ref, params) async {
      final client = ref.watch(accountNetworkClientProvider);
      final response = await client.dio.get(
        '/stargate/nfc',
        queryParameters: params,
      );
      return SnScanResult.fromJson(response.data);
    });
