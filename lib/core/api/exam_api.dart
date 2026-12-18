import 'api_client.dart';

/// One published exam or competition from `/exam`.
///
/// `starts_at`/`ends_at` are set for competitions (the window doubles as the
/// schedule); certification exams leave both null and have no public
/// leaderboard.
class Exam {
  const Exam({
    required this.id,
    required this.type,
    required this.title,
    required this.subject,
    required this.difficulty,
    required this.passScore,
    required this.timeLimitMin,
    required this.isPublished,
    required this.questionCount,
    required this.createdAt,
    this.description,
    this.unlockLevel,
    this.unlockRole,
    this.startsAt,
    this.endsAt,
    this.requiresRegistration = false,
    this.isArchived = false,
    this.isListed = true,
    this.maxAttempts,
    this.attemptPeriodDays = 365,
    this.shuffleQuestions = false,
    this.randomQuestionCount,
    this.boardId,
  });

  final String id;
  final String type;
  final String title;
  final String subject;
  final int difficulty;
  final String? description;
  final int passScore;
  final int timeLimitMin;
  final bool isPublished;
  final String? unlockLevel;
  final String? unlockRole;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final int questionCount;
  final DateTime createdAt;
  final bool requiresRegistration;
  final bool isArchived;

  /// Hidden from the public hall when false (admin still sees it).
  final bool isListed;

  /// Certification exams may cap retakes; null means unlimited.
  final int? maxAttempts;

  /// Retake cooldown window in days (server-enforced).
  final int attemptPeriodDays;

  /// Server shuffles question order when true.
  final bool shuffleQuestions;

  /// Draw only this many questions per attempt when set.
  final int? randomQuestionCount;

  /// Board attribution (null = not attributed).
  final String? boardId;

  bool get isCompetition => type == 'competition';

  bool get unlocksSomething =>
      (unlockLevel != null && unlockLevel!.isNotEmpty) ||
      (unlockRole != null && unlockRole!.isNotEmpty);

  factory Exam.fromJson(Map<String, dynamic> json) {
    return Exam(
      id: '${json['id'] ?? ''}',
      type: '${json['type'] ?? 'exam'}',
      title: '${json['title'] ?? ''}',
      subject: '${json['subject'] ?? ''}',
      difficulty: _asInt(json['difficulty'], 1),
      description: json['description'] as String?,
      passScore: _asInt(json['pass_score']),
      timeLimitMin: _asInt(json['time_limit_min']),
      isPublished: json['is_published'] != false,
      unlockLevel: json['unlock_level'] as String?,
      unlockRole: json['unlock_role'] as String?,
      startsAt: _asLocal(json['starts_at']),
      endsAt: _asLocal(json['ends_at']),
      questionCount: _asInt(json['question_count']),
      createdAt: _asLocal(json['created_at']) ?? DateTime(1970),
      requiresRegistration: json['requires_registration'] == true,
      isArchived: json['is_archived'] == true,
      isListed: json['is_listed'] != false,
      maxAttempts: _asNullableInt(json['max_attempts']),
      attemptPeriodDays: _asInt(json['attempt_period_days'], 365),
      shuffleQuestions: json['shuffle_questions'] == true,
      randomQuestionCount: _asNullableInt(json['random_question_count']),
      boardId: json['board_id'] as String?,
    );
  }
}

/// One exam registration (`/exam/registrations/me`).
class ExamRegistration {
  const ExamRegistration({
    required this.id,
    required this.examId,
    required this.status,
    this.examTitle = '',
  });

  final String id;
  final String examId;
  final String status;
  final String examTitle;

  bool get isRegistered => status == 'registered';

  factory ExamRegistration.fromJson(Map<String, dynamic> json) =>
      ExamRegistration(
        id: '${json['id'] ?? ''}',
        examId: '${json['exam_id'] ?? ''}',
        status: '${json['status'] ?? ''}',
        examTitle: '${json['exam_title'] ?? ''}',
      );
}

class ExamOption {
  const ExamOption({required this.key, required this.text});

  final String key;
  final String text;

  factory ExamOption.fromJson(Map<String, dynamic> json) => ExamOption(
    key: '${json['key'] ?? ''}',
    text: '${json['text'] ?? ''}',
  );
}

/// A question as shown to the candidate — deliberately without the answer.
///
/// [kind] is one of `single`, `multiple`, `judge`, `fill`, `text`.
class ExamQuestion {
  const ExamQuestion({
    required this.id,
    required this.kind,
    required this.content,
    required this.options,
    required this.difficulty,
    required this.score,
    required this.sortOrder,
    this.gradingMode = 'auto',
  });

  final String id;

  /// `single` | `multiple` | `judge` | `fill` | `text`.
  final String kind;
  final String content;
  final List<ExamOption> options;
  final int difficulty;
  final int score;
  final int sortOrder;

  /// `auto` or `manual` (free-text questions are always `manual`).
  final String gradingMode;

  bool get isJudge => kind == 'judge';
  bool get isSingle => kind == 'single';
  bool get isMultiple => kind == 'multiple';
  bool get isFill => kind == 'fill';
  bool get isText => kind == 'text';

  /// Answered by a human reviewer; the submit result may be `pending_review`.
  bool get isManual => gradingMode == 'manual' || kind == 'text';

  factory ExamQuestion.fromJson(Map<String, dynamic> json) {
    final raw = json['options'];
    return ExamQuestion(
      id: '${json['id'] ?? ''}',
      kind: '${json['kind'] ?? 'single'}',
      content: '${json['content'] ?? ''}',
      options: raw is List
          ? raw
                .whereType<Map>()
                .map((e) => ExamOption.fromJson(Map<String, dynamic>.from(e)))
                .toList(growable: false)
          : const [],
      difficulty: _asInt(json['difficulty'], 1),
      score: _asInt(json['score']),
      sortOrder: _asInt(json['sort_order']),
      gradingMode: '${json['grading_mode'] ?? 'auto'}',
    );
  }
}

/// An open attempt: the server has already snapshotted the questions.
class ExamAttempt {
  const ExamAttempt({
    required this.attemptId,
    required this.examId,
    required this.questions,
    required this.timeLimitMin,
    this.deadline,
    this.mode = 'certification',
    this.isTrial = false,
  });

  final String attemptId;
  final String examId;
  final List<ExamQuestion> questions;
  final int timeLimitMin;

  /// Only set for windowless exams; the service refuses late submissions on
  /// its own clock, so this drives the countdown, not the enforcement.
  final DateTime? deadline;

  /// `certification` | `competition` | `practice`.
  final String mode;

  /// True for shared trial attempts (not recorded against the exam).
  final bool isTrial;

  factory ExamAttempt.fromJson(Map<String, dynamic> json) {
    final questions = json['questions'];
    return ExamAttempt(
      attemptId: '${json['attempt_id'] ?? ''}',
      examId: '${json['exam_id'] ?? ''}',
      questions: questions is List
          ? questions
                .whereType<Map>()
                .map((e) => ExamQuestion.fromJson(Map<String, dynamic>.from(e)))
                .toList(growable: false)
          : const [],
      timeLimitMin: _asInt(json['time_limit_min']),
      deadline: _asLocal(json['deadline']),
      mode: '${json['mode'] ?? 'certification'}',
      isTrial: json['is_trial'] == true,
    );
  }
}

class ExamResult {
  const ExamResult({
    required this.attemptId,
    required this.examId,
    required this.score,
    required this.passScore,
    required this.passed,
    this.status = 'passed',
    this.pendingReview = false,
    this.unlockLevel,
    this.unlockRole,
    this.certificateId,
  });

  final String attemptId;
  final String examId;
  final int score;
  final int passScore;
  final bool passed;

  /// `passed` | `failed` | `pending_review`.
  final String status;

  /// True when manual questions await review; [passed] stays false until then.
  final bool pendingReview;
  final String? unlockLevel;
  final String? unlockRole;
  final String? certificateId;

  factory ExamResult.fromJson(Map<String, dynamic> json) => ExamResult(
    attemptId: '${json['attempt_id'] ?? ''}',
    examId: '${json['exam_id'] ?? ''}',
    score: _asInt(json['score']),
    passScore: _asInt(json['pass_score']),
    passed: json['passed'] == true,
    status: '${json['status'] ?? (json['passed'] == true ? 'passed' : 'failed')}',
    pendingReview: json['pending_review'] == true,
    unlockLevel: json['unlock_level'] as String?,
    unlockRole: json['unlock_role'] as String?,
    certificateId: json['certificate_id'] as String?,
  );
}

/// One graded question inside an attempt's result sheet.
class AttemptQuestionResult {
  const AttemptQuestionResult({
    required this.questionId,
    required this.kind,
    required this.content,
    required this.score,
    this.options = const [],
    this.value,
    this.isCorrect,
    this.awardedPoints,
    this.reviewNote,
    this.correctAnswer,
    this.analysis,
  });

  final String questionId;
  final String kind;
  final String content;
  final List<ExamOption> options;
  final int score;

  /// Submitted answer in the server's normalized JSON shape, e.g.
  /// `{"answer": "A"}` / `{"keys": ["A", "C"]}` / `{"text": "..."}`.
  final Object? value;
  final bool? isCorrect;
  final double? awardedPoints;
  final String? reviewNote;

  /// Only revealed after the attempt reaches a final state.
  final Object? correctAnswer;
  final String? analysis;

  factory AttemptQuestionResult.fromJson(Map<String, dynamic> json) {
    final raw = json['options'];
    return AttemptQuestionResult(
      questionId: '${json['question_id'] ?? ''}',
      kind: '${json['kind'] ?? 'single'}',
      content: '${json['content'] ?? ''}',
      options: raw is List
          ? raw
                .whereType<Map>()
                .map((e) => ExamOption.fromJson(Map<String, dynamic>.from(e)))
                .toList(growable: false)
          : const [],
      score: _asInt(json['score']),
      value: json['value'],
      isCorrect: json['is_correct'] as bool?,
      awardedPoints: _asNum(json['awarded_points'])?.toDouble(),
      reviewNote: json['review_note'] as String?,
      correctAnswer: json['correct_answer'],
      analysis: json['analysis'] as String?,
    );
  }
}

/// Full result sheet (`GET /exam/attempts/{id}/result`).
class AttemptResult {
  const AttemptResult({
    required this.attemptId,
    required this.examId,
    required this.status,
    required this.score,
    required this.passScore,
    required this.passed,
    required this.pendingReview,
    required this.startedAt,
    this.mode = 'certification',
    this.isTrial = false,
    this.submittedAt,
    this.deadlineAt,
    this.reviewedAt,
    this.questions = const [],
  });

  final String attemptId;
  final String examId;
  final String status;
  final int score;
  final int passScore;
  final bool passed;
  final bool pendingReview;
  final String mode;
  final bool isTrial;
  final DateTime startedAt;
  final DateTime? submittedAt;
  final DateTime? deadlineAt;
  final DateTime? reviewedAt;
  final List<AttemptQuestionResult> questions;

  factory AttemptResult.fromJson(Map<String, dynamic> json) {
    final raw = json['questions'];
    return AttemptResult(
      attemptId: '${json['attempt_id'] ?? ''}',
      examId: '${json['exam_id'] ?? ''}',
      status: '${json['status'] ?? ''}',
      score: _asInt(json['score']),
      passScore: _asInt(json['pass_score']),
      passed: json['passed'] == true,
      pendingReview: json['pending_review'] == true,
      mode: '${json['mode'] ?? 'certification'}',
      isTrial: json['is_trial'] == true,
      startedAt: _asLocal(json['started_at']) ?? DateTime(1970),
      submittedAt: _asLocal(json['submitted_at']),
      deadlineAt: _asLocal(json['deadline_at']),
      reviewedAt: _asLocal(json['reviewed_at']),
      questions: raw is List
          ? raw
                .whereType<Map>()
                .map(
                  (e) => AttemptQuestionResult.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList(growable: false)
          : const [],
    );
  }
}

class ExamCertificate {
  const ExamCertificate({
    required this.id,
    required this.examId,
    required this.examTitle,
    required this.score,
    required this.passed,
    required this.certNo,
    required this.issuedAt,
  });

  final String id;
  final String examId;
  final String examTitle;
  final int score;
  final bool passed;
  final String certNo;
  final DateTime issuedAt;

  factory ExamCertificate.fromJson(Map<String, dynamic> json) =>
      ExamCertificate(
        id: '${json['id'] ?? ''}',
        examId: '${json['exam_id'] ?? ''}',
        examTitle: '${json['exam_title'] ?? ''}',
        score: _asInt(json['score']),
        passed: json['passed'] == true,
        certNo: '${json['cert_no'] ?? ''}',
        issuedAt: _asLocal(json['issued_at']) ?? DateTime(1970),
      );
}

class ExamRanking {
  const ExamRanking({
    required this.userId,
    required this.displayName,
    required this.score,
    required this.certified,
  });

  final String userId;
  final String displayName;
  final int score;
  final bool certified;

  factory ExamRanking.fromJson(Map<String, dynamic> json) => ExamRanking(
    userId: '${json['user_id'] ?? ''}',
    displayName: '${json['display_name'] ?? ''}',
    score: _asInt(json['score']),
    certified: json['certified'] == true,
  );
}

/// One practice group (`GET /exam/practice/groups`).
class PracticeGroup {
  const PracticeGroup({
    required this.id,
    required this.key,
    required this.title,
    required this.questionCount,
    this.description,
    this.examIds = const [],
  });

  final String id;
  final String key;
  final String title;
  final String? description;
  final int questionCount;
  final List<String> examIds;

  factory PracticeGroup.fromJson(Map<String, dynamic> json) {
    final ids = json['exam_ids'];
    return PracticeGroup(
      id: '${json['id'] ?? ''}',
      key: '${json['key'] ?? ''}',
      title: '${json['title'] ?? ''}',
      description: json['description'] as String?,
      questionCount: _asInt(json['question_count']),
      examIds: ids is List
          ? ids.map((e) => '$e').toList(growable: false)
          : const [],
    );
  }
}

/// One wrong-answer book entry (`GET /exam/wrong-answers`).
class WrongAnswer {
  const WrongAnswer({
    required this.questionId,
    required this.kind,
    required this.content,
    required this.wrongCount,
    required this.correctStreak,
    required this.mastered,
    this.groupId,
    this.options = const [],
    this.difficulty = 1,
    this.unavailable = false,
  });

  final String questionId;
  final String? groupId;
  final String kind;
  final String content;
  final List<ExamOption> options;
  final int difficulty;
  final int wrongCount;
  final int correctStreak;
  final bool mastered;
  final bool unavailable;

  factory WrongAnswer.fromJson(Map<String, dynamic> json) {
    final raw = json['options'];
    return WrongAnswer(
      questionId: '${json['question_id'] ?? ''}',
      groupId: json['group_id'] as String?,
      kind: '${json['kind'] ?? 'single'}',
      content: '${json['content'] ?? ''}',
      options: raw is List
          ? raw
                .whereType<Map>()
                .map((e) => ExamOption.fromJson(Map<String, dynamic>.from(e)))
                .toList(growable: false)
          : const [],
      difficulty: _asInt(json['difficulty'], 1),
      wrongCount: _asInt(json['wrong_count']),
      correctStreak: _asInt(json['correct_streak']),
      mastered: json['mastered'] == true,
      unavailable: json['unavailable'] == true,
    );
  }
}

/// One shared trial (`GET /exam/trials/{key}`).
class ExamTrial {
  const ExamTrial({
    required this.id,
    required this.examId,
    required this.key,
    required this.title,
    required this.isPublished,
    this.description,
  });

  final String id;
  final String examId;
  final String key;
  final String title;
  final String? description;
  final bool isPublished;

  factory ExamTrial.fromJson(Map<String, dynamic> json) => ExamTrial(
    id: '${json['id'] ?? ''}',
    examId: '${json['exam_id'] ?? ''}',
    key: '${json['key'] ?? ''}',
    title: '${json['title'] ?? ''}',
    description: json['description'] as String?,
    isPublished: json['is_published'] == true,
  );
}

/// One question-bank group (`GET /exam/admin/groups`).
class ExamGroup {
  const ExamGroup({
    required this.id,
    required this.key,
    required this.title,
    required this.questionCount,
    this.description,
  });

  final String id;
  final String key;
  final String title;
  final String? description;
  final int questionCount;

  factory ExamGroup.fromJson(Map<String, dynamic> json) => ExamGroup(
    id: '${json['id'] ?? ''}',
    key: '${json['key'] ?? ''}',
    title: '${json['title'] ?? ''}',
    description: json['description'] as String?,
    questionCount: _asInt(json['question_count']),
  );
}

/// Admin-side question view (contains the answer; never render publicly).
class AdminExamQuestion {
  const AdminExamQuestion({
    required this.id,
    required this.kind,
    required this.content,
    required this.reviewStatus,
    required this.score,
    required this.difficulty,
    this.groupId,
    this.answer = '',
    this.options = const [],
    this.analysis,
  });

  final String id;
  final String? groupId;
  final String kind;
  final String content;
  final String reviewStatus;
  final int score;
  final int difficulty;
  final String answer;
  final List<ExamOption> options;
  final String? analysis;

  factory AdminExamQuestion.fromJson(Map<String, dynamic> json) {
    final raw = json['options'];
    return AdminExamQuestion(
      id: '${json['id'] ?? ''}',
      groupId: json['group_id'] as String?,
      kind: '${json['kind'] ?? 'single'}',
      content: '${json['content'] ?? ''}',
      reviewStatus: '${json['review_status'] ?? 'approved'}',
      score: _asInt(json['score']),
      difficulty: _asInt(json['difficulty'], 1),
      answer: '${json['answer'] ?? ''}',
      options: raw is List
          ? raw
                .whereType<Map>()
                .map((e) => ExamOption.fromJson(Map<String, dynamic>.from(e)))
                .toList(growable: false)
          : const [],
      analysis: json['analysis'] as String?,
    );
  }
}

/// One attempt row in the admin audit list (`GET /exam/admin/attempts`).
class AdminExamAttempt {
  const AdminExamAttempt({
    required this.attemptId,
    required this.examId,
    required this.examTitle,
    required this.userId,
    required this.status,
    required this.mode,
    required this.score,
    required this.passed,
    required this.isTrial,
    required this.startedAt,
    this.submittedAt,
    this.reviewedAt,
  });

  final String attemptId;
  final String examId;
  final String examTitle;
  final String userId;
  final String status;
  final String mode;
  final int score;
  final bool passed;
  final bool isTrial;
  final DateTime startedAt;
  final DateTime? submittedAt;
  final DateTime? reviewedAt;

  factory AdminExamAttempt.fromJson(Map<String, dynamic> json) =>
      AdminExamAttempt(
        attemptId: '${json['attempt_id'] ?? ''}',
        examId: '${json['exam_id'] ?? ''}',
        examTitle: '${json['exam_title'] ?? ''}',
        userId: '${json['user_id'] ?? ''}',
        status: '${json['status'] ?? ''}',
        mode: '${json['mode'] ?? ''}',
        score: _asInt(json['score']),
        passed: json['passed'] == true,
        isTrial: json['is_trial'] == true,
        startedAt: _asLocal(json['started_at']) ?? DateTime(1970),
        submittedAt: _asLocal(json['submitted_at']),
        reviewedAt: _asLocal(json['reviewed_at']),
      );
}

/// Reads and writes `/exam/*`: the hall, the attempt lifecycle, certificates
/// and the competition leaderboard.
class ExamApi {
  const ExamApi(this._client);

  final ApiClient _client;

  /// Public page; [type] is `exam` or `competition`, null for both.
  Future<ApiPage<Exam>> exams({
    String? type,
    int page = 1,
    int limit = 20,
  }) {
    return _client.getPage(
      '/exam',
      query: {'page': page, 'limit': limit, 'type': ?type},
      parseItem: Exam.fromJson,
    );
  }

  Future<Exam> exam(String id) async {
    final json = await _client.getObject('/exam/$id');
    return Exam.fromJson(json);
  }

  /// Registers for an exam that requires it; an existing registration answers
  /// with a domain error, so the UI checks [myRegistrations] first.
  Future<ExamRegistration> register(String examId) async {
    final json = await _client.post('/exam/$examId/registrations');
    if (json is! Map) throw _shape('POST', '/exam/$examId/registrations');
    return ExamRegistration.fromJson(Map<String, dynamic>.from(json));
  }

  Future<void> cancelRegistration(String examId) async {
    await _client.delete('/exam/$examId/registrations/me');
  }

  Future<List<ExamRegistration>> myRegistrations() {
    return _client.getList(
      '/exam/registrations/me',
      parseItem: ExamRegistration.fromJson,
    );
  }

  /// Starts (or restarts) an attempt; certification exams that are already
  /// passed answer with a domain error and must not be retried blindly.
  Future<ExamAttempt> startAttempt(String examId) async {
    final json = await _client.post('/exam/$examId/attempts');
    if (json is! Map) throw _shape('POST', '/exam/$examId/attempts');
    return ExamAttempt.fromJson(Map<String, dynamic>.from(json));
  }

  /// [answers] maps question ids to the raw answer for that question kind:
  /// `single`/`judge` send the option key (`A`/`T`), `multiple` sends
  /// `{'keys': [...]}`, `fill`/`text` send `{'text': '...'}`. Scoring happens
  /// on the service.
  Future<ExamResult> submitAttempt(
    String attemptId,
    Map<String, Object?> answers,
  ) async {
    final json = await _client.post(
      '/exam/attempts/$attemptId/submit',
      body: {'answers': answers},
    );
    if (json is! Map) throw _shape('POST', '/exam/attempts/$attemptId/submit');
    return ExamResult.fromJson(Map<String, dynamic>.from(json));
  }

  /// Full result sheet for one of the signed-in user's own attempts: score,
  /// per-question review state, revealed answers and analysis once final.
  Future<AttemptResult> attemptResult(String attemptId) async {
    final json = await _client.getObject('/exam/attempts/$attemptId/result');
    return AttemptResult.fromJson(json);
  }

  Future<List<ExamCertificate>> myCertificates() {
    return _client.getList(
      '/exam/certificates/mine',
      parseItem: ExamCertificate.fromJson,
    );
  }

  /// Empty for certification exams — the service only ranks `competition`.
  Future<ApiPage<ExamRanking>> leaderboard(
    String examId, {
    int page = 1,
    int limit = 20,
  }) {
    return _client.getPage(
      '/exam/$examId/leaderboard',
      query: {'page': page, 'limit': limit},
      parseItem: ExamRanking.fromJson,
    );
  }

  // --- practice / wrong answers / trials (candidate side) -------------------

  Future<List<PracticeGroup>> practiceGroups() => _client.getList(
    '/exam/practice/groups',
    parseItem: PracticeGroup.fromJson,
  );

  Future<ExamAttempt> startPractice({
    required String examId,
    String? groupId,
    bool wrongOnly = false,
  }) async {
    final json = await _client.post(
      '/exam/practice/start',
      body: {
        'exam_id': examId,
        'group_id': ?groupId,
        'wrong_only': wrongOnly,
      },
    );
    if (json is! Map) throw _shape('POST', '/exam/practice/start');
    return ExamAttempt.fromJson(Map<String, dynamic>.from(json));
  }

  Future<List<WrongAnswer>> wrongAnswers() => _client.getList(
    '/exam/wrong-answers',
    parseItem: WrongAnswer.fromJson,
  );

  Future<void> removeWrongAnswer(String questionId) =>
      _client.delete('/exam/wrong-answers/$questionId');

  Future<WrongAnswer> masterWrongAnswer(String questionId) async {
    final json = await _client.post('/exam/wrong-answers/$questionId/master');
    if (json is! Map) {
      throw _shape('POST', '/exam/wrong-answers/$questionId/master');
    }
    return WrongAnswer.fromJson(Map<String, dynamic>.from(json));
  }

  Future<ExamTrial> trial(String key) async {
    final json = await _client.getObject('/exam/trials/$key');
    return ExamTrial.fromJson(json);
  }

  Future<ExamAttempt> startTrial(String key) async {
    final json = await _client.post('/exam/trials/$key/attempts');
    if (json is! Map) throw _shape('POST', '/exam/trials/$key/attempts');
    return ExamAttempt.fromJson(Map<String, dynamic>.from(json));
  }

  // --- admin ----------------------------------------------------------------

  Future<ApiPage<Exam>> adminExams({
    String? type,
    int page = 1,
    int limit = 20,
  }) => _client.getPage(
    '/exam/admin/exams',
    query: {'page': page, 'limit': limit, 'type': ?type},
    parseItem: Exam.fromJson,
  );

  Future<ApiPage<ExamGroup>> adminGroups({int page = 1, int limit = 50}) =>
      _client.getPage(
        '/exam/admin/groups',
        query: {'page': page, 'limit': limit},
        parseItem: ExamGroup.fromJson,
      );

  Future<ExamGroup> adminCreateGroup(Map<String, Object?> body) async {
    final json = await _client.post('/exam/admin/groups', body: body);
    if (json is! Map) throw _shape('POST', '/exam/admin/groups');
    return ExamGroup.fromJson(Map<String, dynamic>.from(json));
  }

  Future<ExamGroup> adminUpdateGroup(
    String id,
    Map<String, Object?> body,
  ) async {
    final json = await _client.patch('/exam/admin/groups/$id', body: body);
    if (json is! Map) throw _shape('PATCH', '/exam/admin/groups/$id');
    return ExamGroup.fromJson(Map<String, dynamic>.from(json));
  }

  Future<void> adminDeleteGroup(String id) =>
      _client.delete('/exam/admin/groups/$id');

  Future<ApiPage<AdminExamQuestion>> adminQuestions({
    String? groupId,
    String? examId,
    String? reviewStatus,
    bool includeDeleted = false,
    int page = 1,
    int limit = 50,
  }) => _client.getPage(
    '/exam/admin/questions',
    query: {
      'page': page,
      'limit': limit,
      'group_id': ?groupId,
      'exam_id': ?examId,
      'review_status': ?reviewStatus,
      'include_deleted': includeDeleted,
    },
    parseItem: AdminExamQuestion.fromJson,
  );

  Future<AdminExamQuestion> adminCreateQuestion(Map<String, Object?> body) async {
    final json = await _client.post('/exam/admin/questions', body: body);
    if (json is! Map) throw _shape('POST', '/exam/admin/questions');
    return AdminExamQuestion.fromJson(Map<String, dynamic>.from(json));
  }

  Future<AdminExamQuestion> adminUpdateQuestion(
    String id,
    Map<String, Object?> body,
  ) async {
    final json = await _client.patch('/exam/admin/questions/$id', body: body);
    if (json is! Map) throw _shape('PATCH', '/exam/admin/questions/$id');
    return AdminExamQuestion.fromJson(Map<String, dynamic>.from(json));
  }

  Future<void> adminDeleteQuestion(String id) =>
      _client.delete('/exam/admin/questions/$id');

  Future<AdminExamQuestion> adminReviewQuestion(
    String id, {
    required bool approve,
  }) async {
    final json = await _client.post(
      '/exam/admin/questions/$id/review',
      body: {'action': approve ? 'approve' : 'reject'},
    );
    if (json is! Map) {
      throw _shape('POST', '/exam/admin/questions/$id/review');
    }
    return AdminExamQuestion.fromJson(Map<String, dynamic>.from(json));
  }

  Future<int> adminImportQuestions({
    required String groupId,
    required List<Map<String, Object?>> questions,
  }) async {
    final json = await _client.post(
      '/exam/admin/questions/import',
      body: {'group_id': groupId, 'questions': questions},
    );
    if (json is! Map) throw _shape('POST', '/exam/admin/questions/import');
    return _asInt(json['imported']);
  }

  Future<List<AdminExamQuestion>> adminExportQuestions({String? groupId}) =>
      _client.getList(
        '/exam/admin/questions/export',
        query: {'group_id': ?groupId},
        parseItem: AdminExamQuestion.fromJson,
      );

  Future<Exam> adminCreateExam(Map<String, Object?> body) async {
    final json = await _client.post('/exam/admin/exams', body: body);
    if (json is! Map) throw _shape('POST', '/exam/admin/exams');
    return Exam.fromJson(Map<String, dynamic>.from(json));
  }

  Future<Exam> adminUpdateExam(String id, Map<String, Object?> body) async {
    final json = await _client.patch('/exam/admin/exams/$id', body: body);
    if (json is! Map) throw _shape('PATCH', '/exam/admin/exams/$id');
    return Exam.fromJson(Map<String, dynamic>.from(json));
  }

  Future<Exam> adminAssignGroups(String id, List<String> groupIds) async {
    final json = await _client.post(
      '/exam/admin/exams/$id/groups',
      body: {'group_ids': groupIds},
    );
    if (json is! Map) throw _shape('POST', '/exam/admin/exams/$id/groups');
    return Exam.fromJson(Map<String, dynamic>.from(json));
  }

  Future<Exam> adminPublishExam(String id) async {
    final json = await _client.post('/exam/admin/exams/$id/publish');
    if (json is! Map) throw _shape('POST', '/exam/admin/exams/$id/publish');
    return Exam.fromJson(Map<String, dynamic>.from(json));
  }

  Future<Exam> adminArchiveExam(String id) async {
    final json = await _client.post('/exam/admin/exams/$id/archive');
    if (json is! Map) throw _shape('POST', '/exam/admin/exams/$id/archive');
    return Exam.fromJson(Map<String, dynamic>.from(json));
  }

  Future<Exam> adminPublishPractice(String id) async {
    final json = await _client.post('/exam/admin/exams/$id/publish-practice');
    if (json is! Map) {
      throw _shape('POST', '/exam/admin/exams/$id/publish-practice');
    }
    return Exam.fromJson(Map<String, dynamic>.from(json));
  }

  Future<ExamTrial> adminCreateTrial(
    String examId,
    Map<String, Object?> body,
  ) async {
    final json = await _client.post(
      '/exam/admin/exams/$examId/trials',
      body: body,
    );
    if (json is! Map) {
      throw _shape('POST', '/exam/admin/exams/$examId/trials');
    }
    return ExamTrial.fromJson(Map<String, dynamic>.from(json));
  }

  Future<ApiPage<AdminExamAttempt>> adminAttempts({
    String? examId,
    String? status,
    int page = 1,
    int limit = 20,
  }) => _client.getPage(
    '/exam/admin/attempts',
    query: {
      'page': page,
      'limit': limit,
      'exam_id': ?examId,
      'status': ?status,
    },
    parseItem: AdminExamAttempt.fromJson,
  );

  Future<ExamResult> adminReviewAnswer(
    String attemptId,
    String questionId, {
    required bool isCorrect,
    double? awardedPoints,
    String? note,
  }) async {
    final json = await _client.post(
      '/exam/admin/attempts/$attemptId/answers/$questionId/review',
      body: {
        'is_correct': isCorrect,
        'awarded_points': ?awardedPoints,
        'note': ?note,
      },
    );
    if (json is! Map) {
      throw _shape(
        'POST',
        '/exam/admin/attempts/$attemptId/answers/$questionId/review',
      );
    }
    return ExamResult.fromJson(Map<String, dynamic>.from(json));
  }

  static ApiException _shape(String method, String path) => ApiException(
    code: ApiCode.internalError,
    message: '考试响应格式错误',
    method: method,
    path: path,
  );
}

int _asInt(Object? value, [int fallback = 0]) =>
    value is num ? value.toInt() : fallback;

int? _asNullableInt(Object? value) => value is num ? value.toInt() : null;

num? _asNum(Object? value) => value is num ? value : null;

DateTime? _asLocal(Object? value) {
  final raw = '${value ?? ''}';
  if (raw.isEmpty || raw == 'null') return null;
  return DateTime.tryParse(raw)?.toLocal();
}
