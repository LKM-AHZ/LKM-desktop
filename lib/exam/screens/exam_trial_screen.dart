import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/exam_api.dart';
import 'package:island/exam/pods/exam_pod.dart';
import 'package:island/route.gr.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:island/shared/widgets/app_scaffold.dart';

/// 分享的试炼入口（`/exam/trials/{key}`）：按 key 拉取试炼说明，登录后可开考。
///
/// 试炼是单独的分享尝试，不计入原考试次数/证书；提交后同样进成绩单页。
@RoutePage()
class ExamTrialScreen extends HookConsumerWidget {
  const ExamTrialScreen({super.key, required this.trialKey});

  final String trialKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final value = ref.watch(examTrialProvider(trialKey));
    final busy = useState(false);

    Future<void> start(ExamTrial trial) async {
      final session = ref.read(lkmApiSessionProvider);
      if (!session.isSignedIn) {
        showSnackBar('exam.signInRequired'.tr());
        return;
      }
      busy.value = true;
      try {
        final attempt = await session.run(
          () => ref.read(examApiProvider).startTrial(trial.key),
        );
        if (!context.mounted) return;
        await context.router.push(
          ExamAttemptRoute(attempt: attempt, title: trial.title),
        );
      } on ApiException catch (err) {
        if (context.mounted) showSnackBar(err.message);
      } catch (_) {
        if (context.mounted) showSnackBar('exam.actionFailed'.tr());
      } finally {
        busy.value = false;
      }
    }

    return AppScaffold(
      isNoBackground: false,
      appBar: AppBar(
        leading: const AutoLeadingButton(),
        title: Text('exam.trialTitle'.tr()),
      ),
      body: value.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'exam.trialUnavailable'.tr(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => ref.invalidate(examTrialProvider(trialKey)),
                  child: Text('refresh'.tr()),
                ),
              ],
            ),
          ),
        ),
        data: (trial) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Symbols.science, color: Colors.deepPurple),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(trial.title, style: theme.textTheme.headlineSmall),
                ),
              ],
            ),
            if ((trial.description ?? '').isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(trial.description!, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 16),
            Text(
              'exam.trialHint'.tr(),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: busy.value ? null : () => start(trial),
              icon: busy.value
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Symbols.play_arrow),
              label: Text('exam.startTrial'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
