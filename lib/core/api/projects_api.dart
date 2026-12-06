import 'api_client.dart';

class ProjectMember {
  const ProjectMember({
    required this.id,
    required this.displayName,
    required this.roleInProject,
    this.userId,
  });

  final String id;
  final String displayName;
  final String roleInProject;
  final String? userId;

  factory ProjectMember.fromJson(Map<String, dynamic> json) {
    return ProjectMember(
      id: '${json['id'] ?? ''}',
      displayName: '${json['display_name'] ?? ''}',
      roleInProject: '${json['role_in_project'] ?? ''}',
      userId: json['user_id'] as String?,
    );
  }
}

/// One project progress entry (`/{id}/updates` and the detail payload).
class ProjectUpdate {
  const ProjectUpdate({
    required this.id,
    required this.kind,
    required this.title,
    required this.content,
    this.progress,
    this.createdAt,
  });

  final String id;
  final String kind;
  final String title;
  final String content;
  final int? progress;
  final DateTime? createdAt;

  factory ProjectUpdate.fromJson(Map<String, dynamic> json) {
    return ProjectUpdate(
      id: '${json['id'] ?? ''}',
      kind: '${json['kind'] ?? 'progress'}',
      title: '${json['title'] ?? ''}',
      content: '${json['content'] ?? ''}',
      progress: json['progress'] is num
          ? (json['progress'] as num).toInt()
          : null,
      createdAt: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
    );
  }
}

/// One pending/accepted project invite (`/projects/invites/me`).
class ProjectInvite {
  const ProjectInvite({
    required this.id,
    required this.projectId,
    required this.role,
    required this.status,
    this.createdAt,
  });

  final String id;
  final String projectId;
  final String role;
  final String status;
  final DateTime? createdAt;

  factory ProjectInvite.fromJson(Map<String, dynamic> json) {
    return ProjectInvite(
      id: '${json['id'] ?? ''}',
      projectId: '${json['project_id'] ?? ''}',
      role: '${json['role'] ?? ''}',
      status: '${json['status'] ?? ''}',
      createdAt: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
    );
  }
}

/// One viewer join request (`/projects/join-requests/me`).
class ProjectJoinRequest {
  const ProjectJoinRequest({
    required this.id,
    required this.projectId,
    required this.roleRequested,
    required this.status,
    this.message,
    this.createdAt,
  });

  final String id;
  final String projectId;
  final String roleRequested;
  final String status;
  final String? message;
  final DateTime? createdAt;

  factory ProjectJoinRequest.fromJson(Map<String, dynamic> json) {
    return ProjectJoinRequest(
      id: '${json['id'] ?? ''}',
      projectId: '${json['project_id'] ?? ''}',
      roleRequested: '${json['role_requested'] ?? ''}',
      status: '${json['status'] ?? ''}',
      message: json['message'] as String?,
      createdAt: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
    );
  }
}

class ProjectReport {
  const ProjectReport({
    required this.title,
    required this.content,
    required this.revision,
    required this.date,
  });

  final String title;
  final String content;
  final int revision;
  final String date;

  factory ProjectReport.fromJson(Map<String, dynamic> json) {
    return ProjectReport(
      title: '${json['title'] ?? ''}',
      content: '${json['content'] ?? ''}',
      revision: json['revision'] is num ? (json['revision'] as num).toInt() : 0,
      date: '${json['date'] ?? ''}',
    );
  }
}

/// One row of `/projects` (the project hall). Unlike the GraphQL projection
/// this carries the showcase fields (goals, progress, reports, members).
class ProjectSummary {
  const ProjectSummary({
    required this.id,
    required this.title,
    required this.summary,
    required this.description,
    required this.applicantName,
    required this.isIncubated,
    required this.isRecruiting,
    required this.isPinned,
    required this.progress,
    required this.recruitingRoles,
    required this.tags,
    required this.reports,
    required this.members,
    required this.updates,
    required this.status,
    this.background,
    this.goals,
    this.requirements,
    this.teamIntro,
    this.applicantId,
  });

  final String id;
  final String? applicantId;
  final String title;
  final String summary;
  final String description;
  final String applicantName;
  final bool isIncubated;
  final bool isRecruiting;
  final bool isPinned;
  final int progress;
  final List<String> recruitingRoles;
  final List<String> tags;
  final List<ProjectReport> reports;
  final List<ProjectMember> members;
  final List<ProjectUpdate> updates;
  final String status;
  final String? background;
  final String? goals;
  final String? requirements;
  final String? teamIntro;

  factory ProjectSummary.fromJson(Map<String, dynamic> json) {
    final roles = json['recruiting_roles'];
    final tags = json['tags'];
    final reports = json['reports'];
    final members = json['members'];
    final updates = json['updates'];
    return ProjectSummary(
      id: '${json['id'] ?? ''}',
      applicantId: json['applicant_id'] as String?,
      title: '${json['title'] ?? ''}',
      summary: '${json['summary'] ?? ''}',
      description: '${json['description'] ?? ''}',
      applicantName: '${json['applicant_name'] ?? ''}',
      isIncubated: json['is_incubated'] == true,
      isRecruiting: json['is_recruiting'] == true,
      isPinned: json['is_pinned'] == true,
      progress: json['progress'] is num ? (json['progress'] as num).toInt() : 0,
      recruitingRoles: roles is List
          ? roles.whereType<String>().toList(growable: false)
          : const [],
      tags: tags is List
          ? tags.whereType<String>().toList(growable: false)
          : const [],
      reports: reports is List
          ? reports
                .whereType<Map>()
                .map(
                  (e) => ProjectReport.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList(growable: false)
          : const [],
      members: members is List
          ? members
                .whereType<Map>()
                .map(
                  (e) => ProjectMember.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList(growable: false)
          : const [],
      updates: updates is List
          ? updates
                .whereType<Map>()
                .map(
                  (e) => ProjectUpdate.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList(growable: false)
          : const [],
      status: '${json['status'] ?? ''}',
      background: json['background'] as String?,
      goals: json['goals'] as String?,
      requirements: json['requirements'] as String?,
      teamIntro: json['team_intro'] as String?,
    );
  }
}

class ProjectApplication {
  const ProjectApplication({
    required this.id,
    required this.title,
    required this.summary,
    required this.status,
    this.reviewNote,
    this.reviewedAt,
    this.createdAt,
  });

  final String id;
  final String title;
  final String summary;
  final String status;
  final String? reviewNote;
  final DateTime? reviewedAt;
  final DateTime? createdAt;

  factory ProjectApplication.fromJson(Map<String, dynamic> json) {
    return ProjectApplication(
      id: '${json['id'] ?? ''}',
      title: '${json['title'] ?? ''}',
      summary: '${json['summary'] ?? ''}',
      status: '${json['status'] ?? ''}',
      reviewNote: json['review_note'] as String?,
      reviewedAt: DateTime.tryParse('${json['reviewed_at'] ?? ''}')?.toLocal(),
      createdAt: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
    );
  }
}

/// `/projects/*`: read the hall and submit an incubation application.
class ProjectsApi {
  const ProjectsApi(this._client);

  final ApiClient _client;

  Future<List<ProjectSummary>> projects() {
    return _client.getList('/projects', parseItem: ProjectSummary.fromJson);
  }

  Future<ProjectSummary> project(String id) async {
    final json = await _client.getObject('/projects/$id');
    return ProjectSummary.fromJson(json);
  }

  Future<List<ProjectApplication>> myApplications() {
    return _client.getList(
      '/projects/applications/me',
      parseItem: ProjectApplication.fromJson,
    );
  }

  Future<void> apply({
    required String title,
    required String summary,
    required String description,
    List<Map<String, String>> memberClaims = const [],
  }) async {
    await _client.post(
      '/projects/applications',
      body: {
        'title': title,
        'summary': summary,
        'description': description,
        if (memberClaims.isNotEmpty) 'member_claims': memberClaims,
      },
    );
  }

  /// `POST /projects/{id}/join-requests` — ask to join a recruiting project.
  Future<void> requestJoin(
    String projectId, {
    String role = 'viewer',
    String? message,
  }) async {
    await _client.post(
      '/projects/$projectId/join-requests',
      body: {
        'role_requested': role,
        if (message != null && message.trim().isNotEmpty)
          'message': message.trim(),
      },
    );
  }

  /// `POST /projects/{id}/leave` — leave a project the viewer belongs to.
  Future<void> leave(String projectId) async {
    await _client.post('/projects/$projectId/leave');
  }

  Future<List<ProjectInvite>> myInvites() {
    return _client.getList(
      '/projects/invites/me',
      parseItem: ProjectInvite.fromJson,
    );
  }

  Future<void> respondInvite(String inviteId, {required bool accept}) async {
    await _client.post(
      '/projects/invites/$inviteId/${accept ? 'accept' : 'decline'}',
    );
  }

  Future<List<ProjectJoinRequest>> myJoinRequests() {
    return _client.getList(
      '/projects/join-requests/me',
      parseItem: ProjectJoinRequest.fromJson,
    );
  }

  Future<List<ProjectUpdate>> updates(String projectId) {
    return _client.getList(
      '/projects/$projectId/updates',
      parseItem: ProjectUpdate.fromJson,
    );
  }

  /// `POST /projects/{id}/updates` — owner/member progress entry.
  Future<ProjectUpdate> addUpdate(
    String projectId, {
    String kind = 'progress',
    String title = '',
    required String content,
    int? progress,
  }) async {
    final json = await _client.post(
      '/projects/$projectId/updates',
      body: {
        'kind': kind,
        'title': title,
        'content': content,
        'progress': ?progress,
      },
    );
    if (json is! Map) {
      throw ApiException(
        code: ApiCode.internalError,
        message: '创建项目动态未返回对象',
        path: '/projects/$projectId/updates',
      );
    }
    return ProjectUpdate.fromJson(Map<String, dynamic>.from(json));
  }
}
