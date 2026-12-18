import 'dart:async';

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

/// One attempt: the server already handed us the candidate-safe questions, so
/// everything here is local until the final submit.
///
/// Supports all five question kinds: `single` / `judge` (pick one option),
/// `multiple` (pick any number of option keys), `fill` (short text) and `text`
/// (free text, graded by a human reviewer — submit may end as `pending_review`).
@RoutePage()
class ExamAttemptScreen extends HookConsumerWidget {
  const ExamAttemptScreen({super.key, required this.attempt, this.title});

  final ExamAttempt attempt;
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questions = attempt.questions;
    // 值随题型不同：单选取 String（选项 key），多选取 List<String>（key 列表），
    // 填空/问答取 String 原文；提交时再包成服务端约定的 JSON 形状。
    final answers = useState<Map<String, Object?>>({});
    final index = useState(0);
    final submitting = useState(false);
    final submitted = useState(false);
    final remaining = useState<int?>(_secondsLeft(attempt.deadline));
    final theme = Theme.of(context);

    bool isAnswered(ExamQuestion q) => _isAnswered(q, answers.value[q.id]);

    Map<String, Object?> payload() => _buildPayload(questions, answers.value);

    Future<void> submit({bool auto = false}) async {
      if (submitting.value || submitted.value || questions.isEmpty) return;
      if (!auto) {
        final missing = questions.where((q) => !isAnswered(q)).length;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('exam.submitExam'.tr()),
            content: Text(
              missing > 0
                  ? 'exam.submitConfirm'.tr(args: ['$missing'])
                  : 'exam.submitConfirmClean'.tr(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('cancel'.tr()),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text('exam.submitExam'.tr()),
              ),
            ],
          ),
        );
        if (confirmed != true || !context.mounted) return;
      }
      submitting.value = true;
      try {
        final result = await ref
            .read(lkmApiSessionProvider)
            .run(
              () => ref
                  .read(examApiProvider)
                  .submitAttempt(attempt.attemptId, payload()),
            );
        submitted.value = true;
        submitting.value = false;
        ref.invalidate(myCertificatesProvider);
        ref.invalidate(examsProvider);
        ref.invalidate(examLeaderboardProvider(attempt.examId));
        ref.invalidate(attemptResultProvider(attempt.attemptId));
        if (!context.mounted) return;
        // 交卷后直接进成绩单页：结果状态（passed / pending_review）、逐题对错、
        // 标准答案与解析都在那里，弹窗只留一句结果会丢掉这些信息。
        await context.router.replace(
          ExamResultRoute(attemptId: attempt.attemptId, summary: result),
        );
      } on ApiException catch (err) {
        submitting.value = false;
        if (context.mounted) showSnackBar(err.message);
      } catch (_) {
        submitting.value = false;
        if (context.mounted) showSnackBar('exam.actionFailed'.tr());
      }
    }

    useEffect(() {
      final deadline = attempt.deadline;
      if (deadline == null) return null;
      late final Timer timer;
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        final left = deadline.difference(DateTime.now()).inSeconds;
        remaining.value = left;
        if (left <= 0) {
          timer.cancel();
          if (!submitted.value) unawaited(submit(auto: true));
        }
      });
      return timer.cancel;
    }, const []);

    final question = questions.isEmpty ? null : questions[index.value];
    final answered = questions.where(isAnswered).length;

    return AppScaffold(
      isNoBackground: false,
      appBar: AppBar(
        leading: const AutoLeadingButton(),
        title: Text(
          title?.isNotEmpty == true ? title! : 'exam.detail'.tr(),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                remaining.value == null
                    ? 'exam.answered'.tr(args: ['$answered', '${questions.length}'])
                    : '${'exam.answered'.tr(args: ['$answered', '${questions.length}'])}  '
                          '${_formatSeconds(remaining.value!)}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: remaining.value != null && remaining.value! < 300
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: question == null
          ? Center(child: Text('exam.empty'.tr()))
          : Column(
              children: [
                LinearProgressIndicator(
                  value: questions.isEmpty ? 0 : answered / questions.length,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      Text(
                        'exam.questionOf'.tr(
                          args: ['${index.value + 1}', '${questions.length}'],
                        ),
                        style: theme.textTheme.labelLarge,
                      ),
                      if (question.isMultiple) ...[
                        const SizedBox(width: 8),
                        _KindBadge(label: 'exam.multipleHint'.tr()),
                      ] else if (question.isManual) ...[
                        const SizedBox(width: 8),
                        _KindBadge(label: 'exam.manualHint'.tr()),
                      ],
                      const Spacer(),
                      Text(
                        '${question.score}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      Text(
                        question.content,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      ..._questionInput(question, answers),
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Row(
                      children: [
                        TextButton(
                          onPressed: index.value == 0
                              ? null
                              : () => index.value -= 1,
                          child: Text('exam.prev'.tr()),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: index.value >= questions.length - 1
                              ? null
                              : () => index.value += 1,
                          child: Text('exam.next'.tr()),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: submitting.value ? null : submit,
                          child: Text(
                            submitting.value
                                ? 'exam.submitting'.tr()
                                : 'exam.submitExam'.tr(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  List<Widget> _questionInput(
    ExamQuestion question,
    ValueNotifier<Map<String, Object?>> answers,
  ) {
    if (question.isFill || question.isText) {
      return [
        TextFormField(
          key: ValueKey('${question.id}-${question.kind}'),
          initialValue: (answers.value[question.id] as String?) ?? '',
          maxLines: question.isText ? 6 : 1,
          maxLength: question.isText ? 4000 : 500,
          textInputAction: question.isText
              ? TextInputAction.newline
              : TextInputAction.done,
          decoration: InputDecoration(
            hintText: question.isText
                ? 'exam.textHint'.tr()
                : 'exam.fillHint'.tr(),
            border: const OutlineInputBorder(),
          ),
          onChanged: (value) {
            answers.value = {...answers.value, question.id: value};
          },
        ),
      ];
    }
    final current = answers.value[question.id];
    return _optionKeys(question).map((key) {
      final selected = question.isMultiple
          ? (current is List && current.any((k) => '$k' == key))
          : current == key;
      return _OptionTile(
        label: _optionLabel(question, key),
        selected: selected,
        multi: question.isMultiple,
        onTap: () {
          if (question.isMultiple) {
            final keys = current is List
                ? current.map((k) => '$k').toList()
                : <String>[];
            if (keys.contains(key)) {
              keys.remove(key);
            } else {
              keys.add(key);
            }
            answers.value = {...answers.value, question.id: List<String>.of(keys)};
          } else {
            answers.value = {...answers.value, question.id: key};
          }
        },
      );
    }).toList(growable: false);
  }
}

bool _isAnswered(ExamQuestion q, Object? value) {
  if (value == null) return false;
  if (q.isMultiple) {
    return value is List && value.any((k) => '$k'.trim().isNotEmpty);
  }
  if (q.isFill || q.isText) {
    return value is String && value.trim().isNotEmpty;
  }
  return '$value'.trim().isNotEmpty;
}

Map<String, Object?> _buildPayload(
  List<ExamQuestion> questions,
  Map<String, Object?> answers,
) {
  final out = <String, Object?>{};
  for (final q in questions) {
    final raw = answers[q.id];
    if (!_isAnswered(q, raw)) continue;
    if (q.isMultiple) {
      final keys = (raw as List).map((k) => '$k').toList(growable: false);
      out[q.id] = {'keys': keys};
    } else if (q.isFill || q.isText) {
      out[q.id] = {'text': '$raw'};
    } else {
      out[q.id] = '$raw';
    }
  }
  return out;
}

class _KindBadge extends StatelessWidget {
  const _KindBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: scheme.onSecondaryContainer),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.multi = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool multi;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
            color: selected
                ? scheme.primary.withValues(alpha: 0.08)
                : Colors.transparent,
          ),
          child: Row(
            children: [
              Icon(
                multi
                    ? (selected
                          ? Symbols.check_box
                          : Symbols.check_box_outline_blank)
                    : (selected
                          ? Symbols.radio_button_checked
                          : Symbols.radio_button_unchecked),
                size: 20,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

List<String> _optionKeys(ExamQuestion question) {
  if (question.isJudge) return const ['T', 'F'];
  return question.options.map((o) => o.key).toList(growable: false);
}

String _optionLabel(ExamQuestion question, String key) {
  if (question.isJudge) {
    return key == 'T' ? 'exam.judgeTrue'.tr() : 'exam.judgeFalse'.tr();
  }
  for (final option in question.options) {
    if (option.key == key) return '${option.key}. ${option.text}';
  }
  return key;
}

int? _secondsLeft(DateTime? deadline) {
  if (deadline == null) return null;
  return deadline.difference(DateTime.now()).inSeconds;
}

String _formatSeconds(int seconds) {
  final safe = seconds < 0 ? 0 : seconds;
  final h = safe ~/ 3600;
  final m = (safe % 3600) ~/ 60;
  final s = safe % 60;
  String two(int value) => value.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}
