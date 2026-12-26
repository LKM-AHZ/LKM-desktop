import 'package:island/admin/widgets/admin_dashboard_tab.dart';
import 'package:island/admin/widgets/admin_users_tab.dart';
import 'package:island/admin/widgets/admin_bot_tab.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/editor/screens/series_editor_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'package:island/admin/widgets/admin_chat_bans_tab.dart';
import 'package:island/admin/widgets/admin_content_tab.dart';
import 'package:island/admin/widgets/admin_dlq_tab.dart';
import 'package:island/admin/widgets/admin_exam_tab.dart';
import 'package:island/admin/widgets/admin_event_failures_tab.dart';
import 'package:island/admin/widgets/admin_insights_tab.dart';
import 'package:island/admin/widgets/admin_files_tab.dart';
import 'package:island/admin/pods/admin_pod.dart';
import 'package:island/admin/widgets/admin_reports_tab.dart';
import 'package:island/admin/widgets/admin_review_tab.dart';
import 'package:island/admin/widgets/admin_rules_tab.dart';
import 'package:island/admin/widgets/admin_widgets.dart';
import 'package:island/admin/widgets/admin_workspace.dart';
import 'package:island/core/api/admin_api.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/shared/hooks/material_hooks.dart';
import 'package:island/shared/widgets/app_scaffold.dart';

/// The website's `/admin` panel, rebuilt against the cookie-session admin API.
///
/// Entry is offered from the account page only for `account.isAdmin`, but the
/// panel has its own sign-in: every `/admin/*` endpoint authenticates from the
/// `admin_session` cookie, which a bearer session cannot stand in for. The
/// permission list from `/admin/auth/me` hides tabs whose endpoints the active
/// roles cannot use; the server still enforces each call.
@RoutePage()
class AdminScreen extends HookConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(adminSignedInProvider);
    if (!signedIn) return const _AdminLoginView();

    final me = ref.watch(adminMeProvider);
    return AppScaffold(
      isNoBackground: false,
      appBar: AppBar(
        leading: const AutoLeadingButton(),
        title: Text('adminPanel.title'.tr()),
        actions: [
          if (me.hasValue)
            IconButton(
              tooltip: 'adminPanel.signOut'.tr(),
              onPressed: () async {
                await ref.read(adminApiProvider).logout();
                if (!context.mounted) return;
                ref.read(adminSignedInProvider.notifier).set(false);
                ref.invalidate(adminMeProvider);
              },
              icon: const Icon(Symbols.logout),
            ),
        ],
      ),
      body: me.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AdminErrorText(
                error: error,
                onRetry: () => ref.invalidate(adminMeProvider),
              ),
              TextButton(
                onPressed: () async {
                  await ref.read(adminApiProvider).logout();
                  ref.read(adminSignedInProvider.notifier).set(false);
                  ref.invalidate(adminMeProvider);
                },
                child: Text('adminPanel.signOut'.tr()),
              ),
            ],
          ),
        ),
        data: (info) {
          if (info == null) return const SizedBox.shrink();
          final tabs = _tabsFor(info);
          if (tabs.isEmpty) {
            return Center(child: Text('adminPanel.noPermission'.tr()));
          }
          return _AdminBody(
            key: ValueKey(
              '${ref.watch(lkmServerUrlProvider)}:${info.id}:${info.permissions.join(',')}',
            ),
            tabs: tabs,
          );
        },
      ),
    );
  }
}

class _AdminTab {
  const _AdminTab(this.labelKey, this.icon, this.builder);

  final String labelKey;
  final IconData icon;
  final Widget Function(ValueChanged<String> onOpen) builder;
}

List<_AdminTab> _tabsFor(AdminSessionInfo info) => [
  if (info.can('admin.dashboard'))
    _AdminTab(
      'adminMore.dashboard',
      Symbols.dashboard,
      (open) => AdminDashboardTab(onOpen: open),
    ),
  if (info.can('admin.users_manage'))
    _AdminTab('adminMore.users', Symbols.group, (_) => const AdminUsersTab()),
  if (info.can('admin.users_review') && info.admissionMode == 'apply')
    _AdminTab(
      'adminMore.admission',
      Symbols.how_to_reg,
      (_) => const AdminAdmissionTab(),
    ),
  if (info.can('boards.review_application') ||
      info.can('columns.application_review') ||
      info.can('projects.application_review') ||
      info.can('articles.review'))
    _AdminTab(
      'adminMore.review',
      Symbols.fact_check,
      (_) => AdminReviewTab(info: info),
    ),
  if (info.accountLevel == 'admin')
    _AdminTab('adminMore.exam', Symbols.quiz, (_) => const AdminExamTab()),
  _AdminTab(
    'seriesEditor.documents',
    Symbols.edit_document,
    (_) => const SeriesEditorScreen(),
  ),
  if (info.can('admin.moderation_manage'))
    _AdminTab(
      'adminPanel.tabModeration',
      Symbols.gavel,
      (_) => const AdminRulesTab(),
    ),
  if (info.can('admin.content_review'))
    _AdminTab(
      'adminPanel.tabContent',
      Symbols.article,
      (_) => const AdminContentTab(),
    ),
  if (info.can('admin.reports_view'))
    _AdminTab(
      'adminPanel.tabReports',
      Symbols.flag,
      (_) => const AdminReportsTab(),
    ),
  if (info.can('files.review'))
    _AdminTab(
      'adminPanel.tabFiles',
      Symbols.folder,
      (_) => const AdminFilesTab(),
    ),
  if (info.can('admin.events_manage'))
    _AdminTab('adminPanel.tabDlq', Symbols.inbox, (_) => const AdminDlqTab()),
  if (info.can('admin.analytics_view'))
    _AdminTab(
      'adminPanel.tabInsights',
      Symbols.analytics,
      (_) => const AdminInsightsTab(),
    ),
  if (info.can('admin.events_manage'))
    _AdminTab(
      'adminPanel.tabEventFailures',
      Symbols.event_note,
      (_) => const AdminEventFailuresTab(),
    ),
  if (info.can('admin.users_manage'))
    _AdminTab(
      'adminPanel.tabChatBans',
      Symbols.block,
      (_) => const AdminChatBansTab(),
    ),
  if (info.can('admin.bot_panel'))
    _AdminTab('adminMore.bot', Symbols.smart_toy, (_) => const AdminBotTab()),
];

class _AdminBody extends HookConsumerWidget {
  const _AdminBody({super.key, required this.tabs});

  final List<_AdminTab> tabs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = useMaterialTabController(initialLength: tabs.length);
    return AdminWorkspace(
      destinations: [
        for (final tab in tabs) AdminDestination(tab.labelKey.tr(), tab.icon),
      ],
      controller: controller,
      child: TabBarView(
        controller: controller,
        children: [
          for (final tab in tabs)
            tab.builder((key) {
              final index = tabs.indexWhere((tab) => tab.labelKey == key);
              if (index >= 0) controller.animateTo(index);
            }),
        ],
      ),
    );
  }
}

class _AdminLoginView extends HookConsumerWidget {
  const _AdminLoginView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final username = useTextEditingController();
    final password = useTextEditingController();
    final code = useTextEditingController();
    final busy = useState(false);
    final error = useState<String?>(null);
    final showPassword = useState(false);
    final usePassword = useState(false);
    final session = ref.watch(lkmApiSessionProvider);
    final me = ref.watch(lkmMeProvider);
    final canTotp = session.isSignedIn && me.value?.accountLevel == 'admin';
    final totpMode = canTotp && !usePassword.value;

    Future<void> submit() async {
      if (busy.value) return;
      if (username.text.trim().isEmpty || password.text.isEmpty) {
        error.value = 'adminPanel.credentialsRequired'.tr();
        return;
      }
      busy.value = true;
      error.value = null;
      try {
        await ref
            .read(adminApiProvider)
            .login(username.text.trim(), password.text);
        if (!context.mounted) return;
        ref.read(adminSignedInProvider.notifier).set(true);
        ref.invalidate(adminMeProvider);
      } on ApiException catch (e) {
        error.value = e.message;
      } catch (e) {
        error.value = '$e';
      } finally {
        busy.value = false;
      }
    }

    Future<void> submitTotp() async {
      if (busy.value) return;
      if (code.text.trim().isEmpty) {
        error.value = 'adminPanel.mfaCodeRequired'.tr();
        return;
      }
      busy.value = true;
      error.value = null;
      try {
        final token = await session.currentAccessToken();
        if (token == null || token.isEmpty) {
          error.value = 'adminPanel.loginRequired'.tr();
          return;
        }
        await ref
            .read(adminApiProvider)
            .loginWithTotp(code.text.trim(), bearerToken: token);
        if (!context.mounted) return;
        ref.read(adminSignedInProvider.notifier).set(true);
        ref.invalidate(adminMeProvider);
      } on ApiException catch (e) {
        error.value = e.message;
      } catch (e) {
        error.value = '$e';
      } finally {
        busy.value = false;
      }
    }

    return AppScaffold(
      isNoBackground: false,
      appBar: AppBar(
        leading: const AutoLeadingButton(),
        title: Text('adminPanel.title'.tr()),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Symbols.admin_panel_settings,
                      size: 48,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      (totpMode
                              ? 'adminPanel.totpLoginTitle'
                              : 'adminPanel.loginTitle')
                          .tr(),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (totpMode
                              ? 'adminPanel.totpLoginHint'
                              : 'adminPanel.loginHint')
                          .tr(),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 20),
                    if (totpMode)
                      TextField(
                        controller: code,
                        enabled: !busy.value,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        onSubmitted: (_) => submitTotp(),
                        decoration: InputDecoration(
                          labelText: 'adminPanel.mfaCode'.tr(),
                          prefixIcon: const Icon(Symbols.key),
                        ),
                      )
                    else ...[
                      TextField(
                        controller: username,
                        enabled: !busy.value,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'adminPanel.username'.tr(),
                          prefixIcon: const Icon(Symbols.person),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: password,
                        enabled: !busy.value,
                        obscureText: !showPassword.value,
                        onSubmitted: (_) => submit(),
                        decoration: InputDecoration(
                          labelText: 'adminPanel.password'.tr(),
                          prefixIcon: const Icon(Symbols.lock),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                showPassword.value = !showPassword.value,
                            icon: Icon(
                              showPassword.value
                                  ? Symbols.visibility_off
                                  : Symbols.visibility,
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (error.value != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        error.value!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: busy.value
                          ? null
                          : totpMode
                          ? submitTotp
                          : submit,
                      child: busy.value
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              (totpMode
                                      ? 'adminPanel.verify'
                                      : 'adminPanel.signIn')
                                  .tr(),
                            ),
                    ),
                    if (canTotp) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: busy.value
                            ? null
                            : () {
                                error.value = null;
                                usePassword.value = !usePassword.value;
                              },
                        child: Text(
                          (totpMode
                                  ? 'adminPanel.usePasswordLogin'
                                  : 'adminPanel.useTotpLogin')
                              .tr(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
