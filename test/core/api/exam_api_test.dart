import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/exam_api.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handle);

  final ResponseBody Function(RequestOptions options) handle;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handle(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object? body, {int status = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

ResponseBody _envelope(Object? data) =>
    _json({'code': 0, 'message': 'ok', 'data': data});

ApiClient _client(_Adapter adapter) => ApiClient(
  serverUrl: 'https://community.example',
  dio: Dio()..httpClientAdapter = adapter,
);

Map<String, dynamic> _examJson({
  String type = 'competition',
  String? startsAt = '2026-11-10T00:00:00Z',
  String? endsAt = '2026-11-12T00:00:00Z',
}) => {
  'id': 'e1',
  'type': type,
  'title': 'Math Cup',
  'subject': 'math',
  'difficulty': 2,
  'description': 'Solve things',
  'pass_score': 60,
  'time_limit_min': 90,
  'is_published': true,
  'unlock_level': null,
  'unlock_role': null,
  'starts_at': startsAt,
  'ends_at': endsAt,
  'question_count': 3,
  'created_at': '2026-11-01T00:00:00Z',
  'updated_at': '2026-11-01T00:00:00Z',
};

void main() {
  test('exam list sends the type filter and decodes the window', () async {
    final adapter = _Adapter(
      (options) => _envelope({
        'items': [_examJson()],
        'total': 1,
        'page': 1,
        'pages': 1,
      }),
    );
    final page = await ExamApi(_client(adapter)).exams(type: 'competition');

    final request = adapter.requests.single;
    expect(request.path, '/exam');
    expect(request.queryParameters['type'], 'competition');
    final exam = page.items.single;
    expect(exam.isCompetition, isTrue);
    expect(exam.passScore, 60);
    expect(exam.timeLimitMin, 90);
    expect(exam.questionCount, 3);
    expect(exam.startsAt!.toUtc(), DateTime.utc(2026, 11, 10));
    expect(exam.endsAt!.toUtc(), DateTime.utc(2026, 11, 12));
  });

  test('exam detail decodes a windowless certification exam', () async {
    final adapter = _Adapter(
      (options) => _envelope(
        _examJson(type: 'exam', startsAt: null, endsAt: null)
          ..['unlock_level'] = 'normal',
      ),
    );
    final exam = await ExamApi(_client(adapter)).exam('e1');

    expect(adapter.requests.single.path, '/exam/e1');
    expect(exam.isCompetition, isFalse);
    expect(exam.startsAt, isNull);
    expect(exam.unlockLevel, 'normal');
    expect(exam.unlocksSomething, isTrue);
  });

  test('start attempt decodes the candidate-safe question list', () async {
    final adapter = _Adapter(
      (options) => _envelope({
        'attempt_id': 'a1',
        'exam_id': 'e1',
        'time_limit_min': 30,
        'deadline': null,
        'questions': [
          {
            'id': 'q1',
            'kind': 'single',
            'content': '1+1?',
            'options': [
              {'key': 'A', 'text': '1'},
              {'key': 'B', 'text': '2'},
            ],
            'difficulty': 1,
            'score': 10,
            'sort_order': 0,
          },
          {
            'id': 'q2',
            'kind': 'judge',
            'content': 'Sky is blue.',
            'options': [],
            'difficulty': 1,
            'score': 10,
            'sort_order': 1,
          },
        ],
      }),
    );
    final attempt = await ExamApi(_client(adapter)).startAttempt('e1');

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/exam/e1/attempts');
    expect(attempt.attemptId, 'a1');
    expect(attempt.questions, hasLength(2));
    expect(attempt.questions.first.options.last.text, '2');
    expect(attempt.questions.last.isJudge, isTrue);
    expect(attempt.deadline, isNull);
  });

  test('submit posts the answer map and decodes the result', () async {
    final adapter = _Adapter(
      (options) => _envelope({
        'attempt_id': 'a1',
        'exam_id': 'e1',
        'score': 80,
        'pass_score': 60,
        'passed': true,
        'unlock_level': null,
        'unlock_role': 'author',
        'certificate_id': 'c1',
      }),
    );
    final result = await ExamApi(
      _client(adapter),
    ).submitAttempt('a1', {'q1': 'B', 'q2': 'T'});

    final request = adapter.requests.single;
    expect(request.path, '/exam/attempts/a1/submit');
    expect((request.data as Map)['answers'], {'q1': 'B', 'q2': 'T'});
    expect(result.passed, isTrue);
    expect(result.score, 80);
    expect(result.unlockRole, 'author');
    expect(result.certificateId, 'c1');
  });

  test('certificates decode the list data envelope', () async {
    final adapter = _Adapter(
      (options) => _envelope({
        'items': [
          {
            'id': 'c1',
            'exam_id': 'e1',
            'user_id': 'u1',
            'exam_title': 'Math Cup',
            'score': 80,
            'passed': true,
            'cert_no': 'abc123',
            'issued_at': '2026-11-11T08:00:00Z',
          },
        ],
      }),
    );
    final certificates = await ExamApi(_client(adapter)).myCertificates();

    expect(adapter.requests.single.path, '/exam/certificates/mine');
    expect(certificates.single.examTitle, 'Math Cup');
    expect(certificates.single.certNo, 'abc123');
    expect(certificates.single.issuedAt.toUtc(), DateTime.utc(2026, 11, 11, 8));
  });

  test('leaderboard pages decode ranked entries', () async {
    final adapter = _Adapter(
      (options) => _envelope({
        'items': [
          {
            'user_id': 'u1',
            'display_name': 'Ada',
            'score': 95,
            'certified': true,
          },
        ],
        'total': 1,
        'page': 1,
        'pages': 1,
      }),
    );
    final page = await ExamApi(_client(adapter)).leaderboard('e1');

    expect(adapter.requests.single.path, '/exam/e1/leaderboard');
    expect(page.items.single.displayName, 'Ada');
    expect(page.items.single.score, 95);
  });

  test('exam decodes delivery settings and board attribution', () async {
    final adapter = _Adapter(
      (options) => _envelope(
        _examJson()
          ..['is_listed'] = false
          ..['max_attempts'] = 3
          ..['attempt_period_days'] = 30
          ..['shuffle_questions'] = true
          ..['random_question_count'] = 10
          ..['board_id'] = 'b1',
      ),
    );
    final exam = await ExamApi(_client(adapter)).exam('e1');

    expect(exam.isListed, isFalse);
    expect(exam.maxAttempts, 3);
    expect(exam.attemptPeriodDays, 30);
    expect(exam.shuffleQuestions, isTrue);
    expect(exam.randomQuestionCount, 10);
    expect(exam.boardId, 'b1');
  });

  test('attempt questions decode all five kinds and grading mode', () async {
    final adapter = _Adapter(
      (options) => _envelope({
        'attempt_id': 'a1',
        'exam_id': 'e1',
        'time_limit_min': 45,
        'mode': 'competition',
        'is_trial': true,
        'questions': [
          {
            'id': 'q1',
            'kind': 'single',
            'content': 's',
            'options': [],
            'score': 5,
            'sort_order': 0,
          },
          {
            'id': 'q2',
            'kind': 'multiple',
            'content': 'm',
            'options': [
              {'key': 'A', 'text': 'a'},
              {'key': 'C', 'text': 'c'},
            ],
            'score': 10,
            'sort_order': 1,
          },
          {
            'id': 'q3',
            'kind': 'fill',
            'content': 'f',
            'options': [],
            'score': 10,
            'sort_order': 2,
          },
          {
            'id': 'q4',
            'kind': 'text',
            'content': 't',
            'options': [],
            'score': 20,
            'sort_order': 3,
            'grading_mode': 'manual',
          },
        ],
      }),
    );
    final attempt = await ExamApi(_client(adapter)).startAttempt('e1');

    expect(attempt.mode, 'competition');
    expect(attempt.isTrial, isTrue);
    expect(attempt.questions[0].isSingle, isTrue);
    expect(attempt.questions[1].isMultiple, isTrue);
    expect(attempt.questions[1].options.last.key, 'C');
    expect(attempt.questions[2].isFill, isTrue);
    expect(attempt.questions[3].isText, isTrue);
    expect(attempt.questions[3].isManual, isTrue);
    expect(attempt.questions[0].isManual, isFalse);
  });

  test('submit decodes pending_review instead of pass/fail', () async {
    final adapter = _Adapter(
      (options) => _envelope({
        'attempt_id': 'a1',
        'exam_id': 'e1',
        'score': 12,
        'pass_score': 60,
        'passed': false,
        'status': 'pending_review',
        'pending_review': true,
      }),
    );
    final result = await ExamApi(
      _client(adapter),
    ).submitAttempt('a1', {'q1': {'keys': ['A', 'C']}, 'q2': {'text': 'hi'}});

    final request = adapter.requests.single;
    final answers = (request.data as Map)['answers'] as Map;
    expect(answers['q1'], {'keys': ['A', 'C']});
    expect(answers['q2'], {'text': 'hi'});
    expect(result.status, 'pending_review');
    expect(result.pendingReview, isTrue);
    expect(result.passed, isFalse);
  });

  test('attempt result sheet decodes per-question review data', () async {
    final adapter = _Adapter(
      (options) => _envelope({
        'attempt_id': 'a1',
        'exam_id': 'e1',
        'status': 'passed',
        'score': 30,
        'pass_score': 20,
        'passed': true,
        'pending_review': false,
        'mode': 'certification',
        'is_trial': false,
        'started_at': '2026-11-10T00:00:00Z',
        'submitted_at': '2026-11-10T00:30:00Z',
        'deadline_at': null,
        'reviewed_at': null,
        'questions': [
          {
            'question_id': 'q1',
            'kind': 'multiple',
            'content': 'pick two',
            'options': [
              {'key': 'A', 'text': 'a'},
              {'key': 'C', 'text': 'c'},
            ],
            'score': 10,
            'value': {
              'keys': ['A', 'C'],
            },
            'is_correct': true,
            'awarded_points': 10.0,
            'review_note': null,
            'correct_answer': {
              'keys': ['A', 'C'],
            },
            'analysis': 'both needed',
          },
          {
            'question_id': 'q2',
            'kind': 'text',
            'content': 'essay',
            'options': [],
            'score': 20,
            'value': {'text': 'my essay'},
            'is_correct': true,
            'awarded_points': 20.0,
            'review_note': 'good',
            'correct_answer': {},
            'analysis': null,
          },
        ],
      }),
    );
    final result = await ExamApi(_client(adapter)).attemptResult('a1');

    expect(adapter.requests.single.path, '/exam/attempts/a1/result');
    expect(result.status, 'passed');
    expect(result.passed, isTrue);
    expect(result.pendingReview, isFalse);
    expect(result.questions, hasLength(2));
    final q1 = result.questions.first;
    expect(q1.kind, 'multiple');
    expect(q1.isCorrect, isTrue);
    expect(q1.awardedPoints, 10.0);
    expect(q1.analysis, 'both needed');
    expect((q1.correctAnswer as Map)['keys'], ['A', 'C']);
    final q2 = result.questions.last;
    expect(q2.isCorrect, isTrue);
    expect(q2.reviewNote, 'good');
    expect((q2.value as Map)['text'], 'my essay');
  });
}
