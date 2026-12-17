import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:island/admin/pods/admin_pod.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/exam_api.dart';
import 'package:island/exam/pods/exam_pod.dart';

/// 考试管理：试卷发布/归档、题库分组与作答审计。
///
/// 数据面走审核者自己的 bearer 会话（`RequireLevel("admin")`）。
class AdminExamTab extends StatelessWidget {
  const AdminExamTab({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'adminExam.exams'.tr()),
              Tab(text: 'adminExam.questions'.tr()),
              Tab(text: 'adminExam.groups'.tr()),
              Tab(text: 'adminExam.attempts'.tr()),
            ],
          ),
          const Expanded(
            child: TabBarView(
              children: [
                _AdminExamList(),
                _AdminQuestionList(),
                _AdminGroupList(),
                _AdminAttemptList(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminExamList extends ConsumerWidget {
  const _AdminExamList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _pagedView<Exam>(
      context,
      ref,
      adminExamsProvider,
      emptyKey: 'adminExam.empty',
      itemBuilder: (exam) => Card(
        child: ListTile(
          title: Text(exam.title),
          subtitle: Text(
            '${exam.type} · ${'adminExam.questionCount'.tr(args: ['${exam.questionCount}'])}',
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (exam.isArchived)
                Chip(label: Text('adminExam.archived'.tr()))
              else if (exam.isPublished)
                Chip(label: Text('adminExam.published'.tr()))
              else
                OutlinedButton(
                  onPressed: () => _run(
                    context,
                    ref,
                    () => ref.read(examApiProvider).adminPublishExam(exam.id),
                  ),
                  child: Text('adminExam.publish'.tr()),
                ),
              if (!exam.isArchived) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _run(
                    context,
                    ref,
                    () => ref.read(examApiProvider).adminArchiveExam(exam.id),
                  ),
                  child: Text('adminExam.archive'.tr()),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminGroupList extends ConsumerWidget {
  const _AdminGroupList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _pagedView<ExamGroup>(
      context,
      ref,
      adminExamGroupsProvider,
      emptyKey: 'adminExam.empty',
      itemBuilder: (group) => Card(
        child: ListTile(
          title: Text(group.title),
          subtitle: Text(
            '${group.key} · ${'adminExam.questionCount'.tr(args: ['${group.questionCount}'])}',
          ),
        ),
      ),
    );
  }
}

class _AdminAttemptList extends ConsumerWidget {
  const _AdminAttemptList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _pagedView<AdminExamAttempt>(
      context,
      ref,
      adminExamAttemptsProvider,
      emptyKey: 'adminExam.empty',
      itemBuilder: (attempt) => Card(
        child: ListTile(
          title: Text(attempt.examTitle),
          subtitle: Text(
            '${attempt.userId} · ${'adminExam.status'.tr(args: [attempt.status])}'
            ' · ${'adminExam.score'.tr(args: ['${attempt.score}'])}',
          ),
        ),
      ),
    );
  }
}

class _AdminQuestionList extends ConsumerWidget {
  const _AdminQuestionList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questions = ref.watch(adminExamQuestionsProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _openQuestionDialog(context),
                icon: const Icon(Icons.add),
                label: Text('adminExam.newQuestion'.tr()),
              ),
            ],
          ),
        ),
        Expanded(
          child: questions.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('$error')),
            data: (page) => page.items.isEmpty
                ? Center(child: Text('adminExam.empty'.tr()))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: page.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final question = page.items[index];
                      return Card(
                        child: ListTile(
                          title: Text(
                            question.content,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${question.kind} · ${'adminExam.score'.tr(args: ['${question.score}'])}'
                            ' · ${question.reviewStatus}',
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) => _onAction(
                              context,
                              ref,
                              question,
                              value,
                            ),
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('adminExam.edit'.tr()),
                              ),
                              PopupMenuItem(
                                value: 'approve',
                                child: Text('adminReview.approve'.tr()),
                              ),
                              PopupMenuItem(
                                value: 'reject',
                                child: Text('adminReview.reject'.tr()),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('adminExam.delete'.tr()),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _onAction(
    BuildContext context,
    WidgetRef ref,
    AdminExamQuestion question,
    String action,
  ) async {
    final api = ref.read(examApiProvider);
    final session = ref.read(lkmApiSessionProvider);
    try {
      switch (action) {
        case 'edit':
          await _openQuestionDialog(context, question: question);
          return;
        case 'approve':
        case 'reject':
          await session.run(
            () => api.adminReviewQuestion(
              question.id,
              approve: action == 'approve',
            ),
          );
        case 'delete':
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text('adminExam.delete'.tr()),
              content: Text(question.content, maxLines: 3),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text('adminReview.cancel'.tr()),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: Text('adminExam.delete'.tr()),
                ),
              ],
            ),
          );
          if (confirmed != true) return;
          await session.run(() => api.adminDeleteQuestion(question.id));
      }
      ref.invalidate(adminExamQuestionsProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }
}

Future<void> _openQuestionDialog(
  BuildContext context, {
  AdminExamQuestion? question,
}) => showDialog<void>(
  context: context,
  builder: (_) => _QuestionDialog(question: question),
);

class _QuestionDialog extends HookConsumerWidget {
  const _QuestionDialog({this.question});

  final AdminExamQuestion? question;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editing = question != null;
    final kind = useState(question?.kind ?? 'single');
    final content = useTextEditingController(text: question?.content ?? '');
    final analysis = useTextEditingController(text: question?.analysis ?? '');
    final score = useTextEditingController(text: '${question?.score ?? 10}');
    final difficulty = useState(question?.difficulty ?? 1);
    final groupId = useState<String?>(question?.groupId);
    final answer = useState(
      question?.answer.isNotEmpty == true
          ? question!.answer
          : (kind.value == 'judge' ? 'T' : 'A'),
    );
    final optionControllers = [
      for (var i = 0; i < 4; i++)
        useTextEditingController(
          text: question != null && i < question!.options.length
              ? question!.options[i].text
              : '',
        ),
    ];
    final saving = useState(false);
    final error = useState<String?>(null);
    final groups = ref.watch(adminExamGroupsProvider).value?.items ?? const [];

    Future<void> save() async {
      final body = <String, Object?>{
        'kind': kind.value,
        'content': content.text.trim(),
        'grading_mode': 'auto',
        'score': int.tryParse(score.text.trim()) ?? 10,
        'difficulty': difficulty.value,
        'review_status': 'approved',
        if (groupId.value != null) 'group_id': groupId.value,
        if (analysis.text.trim().isNotEmpty)
          'analysis': analysis.text.trim(),
        if (kind.value == 'single')
          'options': [
            for (var i = 0; i < 4; i++)
              if (optionControllers[i].text.trim().isNotEmpty)
                {'key': 'ABCD'[i], 'text': optionControllers[i].text.trim()},
          ],
        'answer': answer.value,
      };
      if (content.text.trim().isEmpty) {
        error.value = 'adminExam.contentRequired'.tr();
        return;
      }
      if (kind.value == 'single') {
        final keys = (body['options'] as List)
            .map((option) => (option as Map)['key'])
            .toSet();
        if (!keys.contains(answer.value)) {
          error.value = 'adminExam.answerInvalid'.tr();
          return;
        }
      }
      saving.value = true;
      error.value = null;
      try {
        final api = ref.read(examApiProvider);
        final session = ref.read(lkmApiSessionProvider);
        await session.run(
          () => editing
              ? api.adminUpdateQuestion(question!.id, body)
              : api.adminCreateQuestion(body),
        );
        ref.invalidate(adminExamQuestionsProvider);
        if (context.mounted) Navigator.of(context).pop();
      } catch (err) {
        error.value = '$err';
      } finally {
        saving.value = false;
      }
    }

    return AlertDialog(
      title: Text(
        (editing ? 'adminExam.editQuestion' : 'adminExam.newQuestion').tr(),
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: kind.value,
                      decoration: InputDecoration(
                        labelText: 'adminExam.kind'.tr(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'single',
                          child: Text('adminExam.single'.tr()),
                        ),
                        DropdownMenuItem(
                          value: 'judge',
                          child: Text('adminExam.judge'.tr()),
                        ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        kind.value = value;
                        answer.value = value == 'judge' ? 'T' : 'A';
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 100,
                    child: TextField(
                      controller: score,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'adminExam.scoreLabel'.tr(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<int>(
                    value: difficulty.value,
                    items: [
                      for (var level = 1; level <= 3; level++)
                        DropdownMenuItem(
                          value: level,
                          child: Text('${'adminExam.difficulty'.tr()} $level'),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) difficulty.value = value;
                    },
                  ),
                ],
              ),
              TextField(
                controller: content,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'adminExam.content'.tr(),
                ),
              ),
              if (kind.value == 'single') ...[
                for (var i = 0; i < 4; i++)
                  Row(
                    children: [
                      Radio<String>(
                        value: 'ABCD'[i],
                        groupValue: answer.value,
                        onChanged: (value) {
                          if (value != null) answer.value = value;
                        },
                      ),
                      Expanded(
                        child: TextField(
                          controller: optionControllers[i],
                          decoration: InputDecoration(
                            labelText:
                                'adminExam.option'.tr(args: ['ABCD'[i]]),
                          ),
                        ),
                      ),
                    ],
                  ),
              ] else
                DropdownButtonFormField<String>(
                  initialValue: answer.value,
                  decoration: InputDecoration(
                    labelText: 'adminExam.answer'.tr(),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'T',
                      child: Text('adminExam.judgeTrue'.tr()),
                    ),
                    DropdownMenuItem(
                      value: 'F',
                      child: Text('adminExam.judgeFalse'.tr()),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) answer.value = value;
                  },
                ),
              DropdownButtonFormField<String?>(
                initialValue: groupId.value,
                decoration: InputDecoration(
                  labelText: 'adminExam.group'.tr(),
                ),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text('adminExam.noGroup'.tr()),
                  ),
                  for (final group in groups)
                    DropdownMenuItem(value: group.id, child: Text(group.title)),
                ],
                onChanged: (value) => groupId.value = value,
              ),
              TextField(
                controller: analysis,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'adminExam.analysis'.tr(),
                ),
              ),
              if (error.value != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    error.value!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving.value ? null : () => Navigator.of(context).pop(),
          child: Text('adminReview.cancel'.tr()),
        ),
        FilledButton(
          onPressed: saving.value ? null : save,
          child: Text('adminExam.save'.tr()),
        ),
      ],
    );
  }
}

Widget _pagedView<T>(
  BuildContext context,
  WidgetRef ref,
  FutureProvider<ApiPage<T>> provider, {
  required String emptyKey,
  required Widget Function(T item) itemBuilder,
}) {
  return ref
      .watch(provider)
      .when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text('$error', textAlign: TextAlign.center),
              ),
              TextButton(
                onPressed: () => ref.invalidate(provider),
                child: Text('adminReview.retry'.tr()),
              ),
            ],
          ),
        ),
        data: (page) => page.items.isEmpty
            ? Center(child: Text(emptyKey.tr()))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: page.items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) => itemBuilder(page.items[index]),
              ),
      );
}

Future<void> _run(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() action,
) async {
  try {
    await ref.read(lkmApiSessionProvider).run(action);
    ref.invalidate(adminExamsProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('adminReview.done'.tr())));
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }
}
