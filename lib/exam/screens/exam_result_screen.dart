import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'package:island/core/api/exam_api.dart';
import 'package:island/exam/pods/exam_pod.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:island/shared/widgets/app_scaffold.dart';

/// 成绩单：一次作答的完整结果（得分、通过/待阅卷、逐题作答与对错、标准答案与解析）。
///
/// 交卷成功后由 [ExamAttemptScreen] 跳转而来；[summary] 是交卷接口的即时返回，
/// 用于展示证书/解锁信息，逐题明细从 `GET /exam/attempts/{id}/result` 拉取。
@RoutePage()
class ExamResultScreen extends HookConsumerWidget {
  const ExamResultScreen({super.key, required this.attemptId, this.summary});

  final String attemptId;
  final ExamResult? summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final value = ref.watch(attemptResultProvider(attemptId));

    Future<void> reload() async {
      ref.invalidate(attemptResultProvider(attemptId));
      try {
        await ref.read(attemptResultProvider(attemptId).future);
      } catch (_) {
        if (context.mounted) showSnackBar('exam.loadFailed'.tr());
      }
    }

    return AppScaffold(
      isNoBackground: false,
      appBar: AppBar(
        leading: const AutoLeadingButton(),
        title: Text('exam.resultTitle'.tr()),
        actions: [
          IconButton(
            tooltip: 'refresh'.tr(),
            onPressed: reload,
            icon: const Icon(Symbols.refresh_rounded),
          ),
        ],
      ),
      body: value.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('exam.loadFailed'.tr()),
              const SizedBox(height: 8),
              TextButton(
                onPressed: reload,
                child: Text('refresh'.tr()),
              ),
            ],
          ),
        ),
        data: (result) {
          final summary = this.summary;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              _SummaryCard(result: result, summary: summary),
              if (result.pendingReview) ...[
                const SizedBox(height: 12),
                _Banner(
                  icon: Symbols.hourglass_top,
                  text: 'exam.pendingReviewHint'.tr(),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'exam.reviewTitle'.tr(),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < result.questions.length; i++) ...[
                _QuestionResultCard(
                  index: i + 1,
                  question: result.questions[i],
                  revealAnswers: !result.pendingReview,
                ),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.result, this.summary});

  final AttemptResult result;
  final ExamResult? summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pending = result.pendingReview;
    final passed = result.passed && !pending;
    final (label, color) = pending
        ? ('exam.pendingReview'.tr(), scheme.tertiary)
        : passed
        ? ('exam.passed'.tr(), scheme.primary)
        : ('exam.failed'.tr(), scheme.error);
    final unlock = summary;
    final unlockParts = <String>[
      if ((unlock?.unlockLevel ?? '').isNotEmpty) unlock!.unlockLevel!,
      if ((unlock?.unlockRole ?? '').isNotEmpty) unlock!.unlockRole!,
    ];
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  pending
                      ? Symbols.hourglass_top
                      : passed
                      ? Symbols.verified
                      : Symbols.cancel,
                  color: color,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.titleLarge?.copyWith(color: color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'exam.resultScoreLine'.tr(
                args: ['${result.score}', '${result.passScore}'],
              ),
              style: theme.textTheme.titleMedium,
            ),
            if (result.isTrial) ...[
              const SizedBox(height: 4),
              Text(
                'exam.trialTitle'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            if (unlock?.certificateId != null) ...[
              const SizedBox(height: 6),
              Text(
                'exam.certificateIssued'.tr(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ],
            if (unlockParts.isNotEmpty && !pending) ...[
              const SizedBox(height: 6),
              Text(
                'exam.unlock'.tr(args: [unlockParts.join(' / ')]),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuestionResultCard extends StatelessWidget {
  const _QuestionResultCard({
    required this.index,
    required this.question,
    required this.revealAnswers,
  });

  final int index;
  final AttemptQuestionResult question;
  final bool revealAnswers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final correct = question.isCorrect;
    final pending = correct == null &&
        question.awardedPoints == null &&
        !revealAnswers;
    final (icon, color) = pending
        ? (Symbols.hourglass_top, scheme.tertiary)
        : correct == true
        ? (Symbols.check_circle, scheme.primary)
        : (Symbols.cancel, scheme.error);
    final yourAnswer = _formatAnswer(question, question.value);
    final correctAnswer = _formatAnswer(question, question.correctAnswer);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$index. ${question.content}',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  question.awardedPoints != null
                      ? '${_trimNumber(question.awardedPoints!)}'
                            ' / ${question.score}'
                      : '${question.score}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _AnswerRow(
              label: 'exam.yourAnswer'.tr(),
              value: yourAnswer.isEmpty ? 'exam.noAnswer'.tr() : yourAnswer,
            ),
            if (revealAnswers && question.correctAnswer != null) ...[
              const SizedBox(height: 6),
              _AnswerRow(
                label: 'exam.correctAnswer'.tr(),
                value: correctAnswer,
                emphasize: true,
              ),
            ],
            if ((question.reviewNote ?? '').isNotEmpty) ...[
              const SizedBox(height: 6),
              _AnswerRow(
                label: 'exam.reviewNote'.tr(),
                value: question.reviewNote!,
              ),
            ],
            if ((question.analysis ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'exam.analysis'.tr(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(question.analysis!, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 76,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: emphasize ? theme.colorScheme.primary : null,
              fontWeight: emphasize ? FontWeight.w600 : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.onTertiaryContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 把服务端规范化后的答案值（`{"answer": "A"}` / `{"keys": ["A","C"]}` /
/// `{"text": "..."}` / 裸字符串）转成可读文本。
String _formatAnswer(AttemptQuestionResult question, Object? raw) {
  if (raw == null) return '';
  if (raw is Map) {
    if (raw.containsKey('keys')) {
      final keys = raw['keys'];
      if (keys is List && keys.isNotEmpty) {
        return keys.map((k) => _keyLabel(question, '$k')).join('、');
      }
      return '';
    }
    if (raw.containsKey('text')) return '${raw['text'] ?? ''}'.trim();
    if (raw.containsKey('answer')) {
      return _keyLabel(question, '${raw['answer'] ?? ''}');
    }
  }
  if (raw is List) {
    return raw.map((k) => _keyLabel(question, '$k')).join('、');
  }
  return _keyLabel(question, '$raw');
}

String _keyLabel(AttemptQuestionResult question, String key) {
  if (question.kind == 'judge') {
    if (key == 'T') return 'exam.judgeTrue'.tr();
    if (key == 'F') return 'exam.judgeFalse'.tr();
    return key;
  }
  for (final option in question.options) {
    if (option.key == key) return '${option.key}. ${option.text}';
  }
  return key;
}

String _trimNumber(double value) {
  if (value == value.roundToDouble()) return '${value.toInt()}';
  return value.toStringAsFixed(1);
}
