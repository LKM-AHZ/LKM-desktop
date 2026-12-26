import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';
import 'admin_models.dart';
export 'admin_models.dart';

/// Keys holding the admin panel's cookie session.
///
/// The admin panel is a **separate** cookie session from the bearer session
/// (`/admin/auth/*` is served by the auth process, every `/admin/*` endpoint
/// reads `admin_session` only). Native builds have no cookie jar, so the two
/// cookie values are persisted here and replayed as an explicit `Cookie`
/// header. On web the browser owns the HttpOnly cookies (JS cannot read
/// `set-cookie`) and attaches them automatically; only a non-secret "signed
/// in" marker is kept so reloads still enter the panel.
const String kAdminAccessTokenKey = 'lkm_admin_access_token';
const String kAdminRefreshTokenKey = 'lkm_admin_refresh_token';
const String kAdminWebSessionKey = 'lkm_admin_web_session';

String adminWebSessionStoreKey(String baseUrl) =>
    '$kAdminWebSessionKey:$baseUrl';

const String _accessCookie = 'admin_session';
const String _refreshCookie = 'admin_refresh';

/// `GET /admin/auth/me`: the logged-in admin and the permission points their
/// active roles grant. The permission list only hides empty menus; every
/// endpoint still enforces its own check.
class AdminSessionInfo {
  const AdminSessionInfo({
    required this.id,
    required this.accountLevel,
    required this.role,
    required this.permissions,
    this.admissionMode = 'open',
  });

  final String id;
  final String accountLevel;
  final String role;
  final List<String> permissions;

  /// `open` | `apply`：apply 是申请制注册，才需要「准入待审」入口。
  final String admissionMode;

  bool can(String permission) => permissions.contains(permission);

  factory AdminSessionInfo.fromJson(Map<String, dynamic> json) {
    final raw = json['permissions'];
    return AdminSessionInfo(
      id: '${json['id'] ?? ''}',
      accountLevel: '${json['account_level'] ?? ''}',
      role: '${json['role'] ?? ''}',
      permissions: raw is List
          ? raw.whereType<String>().toList(growable: false)
          : const [],
      admissionMode: '${json['admission_mode'] ?? 'open'}',
    );
  }
}

class AdminRule {
  const AdminRule({
    required this.id,
    required this.pattern,
    required this.isRegex,
    required this.action,
    required this.weight,
    required this.scope,
    required this.enabled,
  });

  final String id;
  final String pattern;
  final bool isRegex;

  /// `derank` or `hide`.
  final String action;
  final double weight;
  final String scope;
  final bool enabled;

  factory AdminRule.fromJson(Map<String, dynamic> json) => AdminRule(
    id: '${json['id'] ?? ''}',
    pattern: '${json['pattern'] ?? ''}',
    isRegex: json['is_regex'] == true,
    action: '${json['action'] ?? 'derank'}',
    weight: _asDouble(json['weight']),
    scope: '${json['scope'] ?? 'content'}',
    enabled: json['enabled'] != false,
  );
}

class AdminRuleHit {
  const AdminRuleHit({
    required this.pattern,
    required this.isRegex,
    required this.action,
    required this.weight,
    required this.scope,
  });

  final String pattern;
  final bool isRegex;
  final String action;
  final double weight;
  final String scope;

  factory AdminRuleHit.fromJson(Map<String, dynamic> json) => AdminRuleHit(
    pattern: '${json['pattern'] ?? ''}',
    isRegex: json['is_regex'] == true,
    action: '${json['action'] ?? ''}',
    weight: _asDouble(json['weight']),
    scope: '${json['scope'] ?? ''}',
  );
}

class AdminRuleTestResult {
  const AdminRuleTestResult({
    required this.matched,
    required this.penalty,
    required this.shouldHide,
    required this.hits,
    required this.totalRules,
  });

  final bool matched;
  final double penalty;
  final bool shouldHide;
  final List<AdminRuleHit> hits;
  final int totalRules;

  factory AdminRuleTestResult.fromJson(Map<String, dynamic> json) {
    final raw = json['hits'];
    return AdminRuleTestResult(
      matched: json['matched'] == true,
      penalty: _asDouble(json['penalty']),
      shouldHide: json['should_hide'] == true,
      hits: raw is List
          ? raw
                .whereType<Map>()
                .map((e) => AdminRuleHit.fromJson(Map<String, dynamic>.from(e)))
                .toList(growable: false)
          : const [],
      totalRules: _asInt(json['total_rules']),
    );
  }
}

/// One row of `/admin/content/items` (the website's admin posts page).
class AdminContentItem {
  const AdminContentItem({
    required this.id,
    required this.contentType,
    required this.title,
    required this.authorName,
    required this.status,
    required this.createdAt,
    required this.viewCount,
    required this.likeCount,
    required this.commentCount,
    required this.isPinned,
    required this.isFeatured,
  });

  final String id;

  /// `discussion` / `article` / `column_post` / `blog_post` / `qa`.
  final String contentType;
  final String title;
  final String authorName;
  final String status;
  final DateTime createdAt;
  final int viewCount;
  final int likeCount;
  final int commentCount;
  final bool isPinned;
  final bool isFeatured;

  factory AdminContentItem.fromJson(Map<String, dynamic> json) =>
      AdminContentItem(
        id: '${json['id'] ?? ''}',
        contentType: '${json['content_type'] ?? ''}',
        title: '${json['title'] ?? ''}',
        authorName: '${json['author_name'] ?? ''}',
        status: '${json['status'] ?? ''}',
        createdAt: _asLocal(json['created_at']) ?? DateTime(1970),
        viewCount: _asInt(json['view_count']),
        likeCount: _asInt(json['like_count']),
        commentCount: _asInt(json['comment_count']),
        isPinned: json['is_pinned'] == true,
        isFeatured: json['is_featured'] == true,
      );
}

class AdminReport {
  const AdminReport({
    required this.id,
    required this.type,
    required this.targetId,
    required this.targetTitle,
    required this.reporterName,
    required this.reason,
    required this.status,
    required this.createdAt,
    this.handledAt,
  });

  final String id;
  final String type;
  final String targetId;
  final String targetTitle;
  final String reporterName;
  final String reason;
  final String status;
  final DateTime createdAt;
  final DateTime? handledAt;

  factory AdminReport.fromJson(Map<String, dynamic> json) => AdminReport(
    id: '${json['id'] ?? ''}',
    type: '${json['type'] ?? ''}',
    targetId: '${json['target_id'] ?? ''}',
    targetTitle: '${json['target_title'] ?? ''}',
    reporterName: '${json['reporter_name'] ?? ''}',
    reason: '${json['reason'] ?? ''}',
    status: '${json['status'] ?? ''}',
    createdAt: _asLocal(json['created_at']) ?? DateTime(1970),
    handledAt: _asLocal(json['handled_at']),
  );
}

/// One row of the public `/files` listing filtered to the review queue.
class AdminFile {
  const AdminFile({
    required this.id,
    required this.originalName,
    required this.uploaderName,
    required this.mimeType,
    required this.size,
    required this.status,
    required this.classification,
    required this.createdAt,
    this.reviewComment,
  });

  final String id;
  final String originalName;
  final String uploaderName;
  final String mimeType;
  final int size;
  final String status;
  final String classification;
  final DateTime createdAt;
  final String? reviewComment;

  factory AdminFile.fromJson(Map<String, dynamic> json) => AdminFile(
    id: '${json['id'] ?? ''}',
    originalName: '${json['original_name'] ?? ''}',
    uploaderName: '${json['uploader_name'] ?? ''}',
    mimeType: '${json['mime_type'] ?? ''}',
    size: _asInt(json['size']),
    status: '${json['status'] ?? ''}',
    classification: '${json['classification'] ?? 'public'}',
    createdAt: _asLocal(json['created_at']) ?? DateTime(1970),
    reviewComment: json['review_comment'] as String?,
  );
}

class AdminBatchReviewItem {
  const AdminBatchReviewItem({
    required this.fileId,
    required this.ok,
    this.status,
    this.error,
  });

  final String fileId;
  final bool ok;
  final String? status;
  final String? error;

  factory AdminBatchReviewItem.fromJson(Map<String, dynamic> json) =>
      AdminBatchReviewItem(
        fileId: '${json['file_id'] ?? ''}',
        ok: json['ok'] == true,
        status: json['status'] as String?,
        error: json['error'] as String?,
      );
}

class AdminBatchReviewResult {
  const AdminBatchReviewResult({
    required this.results,
    required this.succeeded,
    required this.failed,
  });

  final List<AdminBatchReviewItem> results;
  final int succeeded;
  final int failed;

  factory AdminBatchReviewResult.fromJson(Map<String, dynamic> json) {
    final raw = json['results'];
    return AdminBatchReviewResult(
      results: raw is List
          ? raw
                .whereType<Map>()
                .map(
                  (e) => AdminBatchReviewItem.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList(growable: false)
          : const [],
      succeeded: _asInt(json['succeeded']),
      failed: _asInt(json['failed']),
    );
  }
}

/// `GET /admin/bot/overview` — aggregated bot state for the native tab.
class AdminBotOverview {
  const AdminBotOverview({
    required this.configured,
    required this.available,
    this.reason,
    this.version,
    this.dashboardVersion,
    this.platformCount,
    this.providerCount,
    this.pluginCount,
    this.messageCount,
    this.cpuPercent,
    this.memoryProcessMb,
    this.memorySystemMb,
    this.threadCount,
  });

  final bool configured;
  final bool available;
  final String? reason;
  final String? version;
  final String? dashboardVersion;
  final int? platformCount;
  final int? providerCount;
  final int? pluginCount;
  final int? messageCount;
  final double? cpuPercent;
  final int? memoryProcessMb;
  final int? memorySystemMb;
  final int? threadCount;

  factory AdminBotOverview.fromJson(Map<String, dynamic> json) =>
      AdminBotOverview(
        configured: json['configured'] == true,
        available: json['available'] == true,
        reason: json['reason'] as String?,
        version: json['version'] as String?,
        dashboardVersion: json['dashboard_version'] as String?,
        platformCount: _asIntOrNull(json['platform_count']),
        providerCount: _asIntOrNull(json['provider_count']),
        pluginCount: _asIntOrNull(json['plugin_count']),
        messageCount: _asIntOrNull(json['message_count']),
        cpuPercent: (json['cpu_percent'] as num?)?.toDouble(),
        memoryProcessMb: _asIntOrNull(json['memory_process_mb']),
        memorySystemMb: _asIntOrNull(json['memory_system_mb']),
        threadCount: _asIntOrNull(json['thread_count']),
      );
}

/// One platform/provider row of the bot admin projections.
class AdminBotResource {
  const AdminBotResource({
    required this.id,
    required this.enabled,
    this.type,
    this.displayName,
    this.model,
  });

  final String id;
  final bool enabled;
  final String? type;
  final String? displayName;
  final String? model;

  factory AdminBotResource.fromJson(Map<String, dynamic> json) =>
      AdminBotResource(
        id: '${json['id'] ?? ''}',
        enabled: json['enabled'] == true,
        type: json['type'] as String?,
        displayName: json['display_name'] as String?,
        model: json['model'] as String?,
      );
}

/// One plugin/knowledge/config row (`AdminBotList.items`).
class AdminBotListItem {
  const AdminBotListItem({
    required this.id,
    required this.name,
    this.subtitle,
    this.enabled,
  });

  final String id;
  final String name;
  final String? subtitle;
  final bool? enabled;

  factory AdminBotListItem.fromJson(Map<String, dynamic> json) =>
      AdminBotListItem(
        id: '${json['id'] ?? ''}',
        name: '${json['name'] ?? ''}',
        subtitle: json['subtitle'] as String?,
        enabled: json['enabled'] as bool?,
      );
}

/// `configured/available` envelope shared by the bot list projections.
class AdminBotListResult {
  const AdminBotListResult({
    required this.configured,
    required this.available,
    this.reason,
    this.items = const [],
  });

  final bool configured;
  final bool available;
  final String? reason;
  final List<AdminBotListItem> items;

  factory AdminBotListResult.fromJson(Map<String, dynamic> json) {
    final raw = json['items'];
    return AdminBotListResult(
      configured: json['configured'] == true,
      available: json['available'] == true,
      reason: json['reason'] as String?,
      items: raw is List
          ? raw
                .whereType<Map>()
                .map(
                  (e) =>
                      AdminBotListItem.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList(growable: false)
          : const [],
    );
  }
}

class AdminDlqItem {
  const AdminDlqItem({
    required this.id,
    required this.routingKey,
    required this.status,
    required this.attempts,
    this.reason,
    this.createdAt,
    this.payload,
  });

  final String id;
  final String routingKey;
  final String status;
  final int attempts;
  final String? reason;
  final String? createdAt;
  final Object? payload;

  factory AdminDlqItem.fromJson(Map<String, dynamic> json) => AdminDlqItem(
    id: '${json['id'] ?? ''}',
    routingKey: '${json['routing_key'] ?? ''}',
    status: '${json['status'] ?? ''}',
    attempts: _asInt(json['attempts']),
    reason: json['reason'] as String?,
    createdAt: json['created_at'] as String?,
    payload: json['payload'],
  );
}

/// Reads the admin panel and owns its cookie session.
///
/// Lifecycle: [login] stores the `admin_session`/`admin_refresh` pair; every
/// call then goes out with an explicit `Cookie` header. The access cookie is
/// short-lived (15 min) and refresh rotates **both** cookies, so refresh is
/// single-flight — a second concurrent rotation would present a stale refresh
/// token and revoke the live session.
class AdminApi {
  AdminApi({required ApiClient client, required SharedPreferences prefs})
    : _client = client,
      _prefs = prefs;

  final ApiClient _client;
  final SharedPreferences _prefs;

  String? _access;
  String? _refresh;
  bool _webSession = false;
  Future<void>? _refreshInFlight;

  bool get isSignedIn =>
      kIsWeb ? _webSession : (_access != null && _refresh != null);

  // Sessions belong to a deployment. Legacy unscoped pairs cannot safely be
  // assigned to a server, so restoration deliberately requires a fresh login.
  String get accessStoreKey => '$kAdminAccessTokenKey:${_client.baseUrl}';
  String get refreshStoreKey => '$kAdminRefreshTokenKey:${_client.baseUrl}';
  String get webSessionStoreKey => adminWebSessionStoreKey(_client.baseUrl);

  /// Loads a persisted pair, if one exists.
  void restore() {
    if (kIsWeb) {
      _webSession = _prefs.getBool(webSessionStoreKey) ?? false;
      if (!_webSession) _clearLocal();
      return;
    }
    _access = _prefs.getString(accessStoreKey);
    _refresh = _prefs.getString(refreshStoreKey);
    if (_access == null || _refresh == null) _clearLocal();
  }

  /// Signs in with the admin panel's own username/password.
  Future<AdminSessionInfo> login(String username, String password) async {
    final response = await _client.dio.post<dynamic>(
      '/admin/auth/login',
      data: {'username': username, 'password': password},
      options: Options(validateStatus: (_) => true),
    );
    _unwrap(response, 'POST', '/admin/auth/login');
    _adoptCookies(response);
    if (!isSignedIn) {
      throw ApiException(
        code: ApiCode.forbidden,
        message: '后台登录未返回会话',
        method: 'POST',
        path: '/admin/auth/login',
      );
    }
    try {
      return await me();
    } catch (_) {
      await _clearRemote();
      rethrow;
    }
  }

  /// Exchanges the signed-in app account's admin bearer + TOTP for an admin
  /// cookie session, skipping the admin password prompt.
  Future<AdminSessionInfo> loginWithTotp(
    String code, {
    required String bearerToken,
  }) async {
    final response = await _client.dio.post<dynamic>(
      '/admin/auth/2fa',
      data: {'code': code},
      options: Options(
        validateStatus: (_) => true,
        headers: {'Authorization': 'Bearer $bearerToken'},
      ),
    );
    _unwrap(response, 'POST', '/admin/auth/2fa');
    _adoptCookies(response);
    if (!isSignedIn) {
      throw ApiException(
        code: ApiCode.forbidden,
        message: '后台登录未返回会话',
        method: 'POST',
        path: '/admin/auth/2fa',
      );
    }
    try {
      return await me();
    } catch (_) {
      await _clearRemote();
      rethrow;
    }
  }

  Future<AdminSessionInfo> me() async {
    return _authed(() async {
      final json = await _client.getObject(
        '/admin/auth/me',
        headers: _headers(),
      );
      return AdminSessionInfo.fromJson(json);
    });
  }

  /// TOTP step-up for dangerous writes (`ApiCode.mfaRequired`).
  Future<void> verify2fa(String code) async {
    await _ensureFresh();
    final response = await _client.dio.post<dynamic>(
      '/admin/auth/2fa',
      data: {'code': code},
      options: Options(
        validateStatus: (_) => true,
        headers: _headers(refresh: true),
      ),
    );
    _unwrap(response, 'POST', '/admin/auth/2fa');
    _adoptCookies(response);
  }

  Future<void> logout() async {
    if (isSignedIn) {
      try {
        await _client.dio.post<dynamic>(
          '/admin/auth/logout',
          options: Options(validateStatus: (_) => true, headers: _headers()),
        );
      } catch (_) {
        // Best effort: local state is cleared either way.
      }
    }
    await _clearRemote();
  }

  Future<AdminStats> stats() => _authed(
    () async => AdminStats.fromJson(
      await _client.getObject('/admin/stats', headers: _headers()),
    ),
  );

  Future<List<AdminTrend>> trend() => _authed(
    () => _client.getList(
      '/admin/stats/trend',
      query: {'days': 14},
      headers: _headers(),
      parseItem: AdminTrend.fromJson,
    ),
  );

  Future<AdminReviewSummary> reviewSummary() => _authed(
    () async => AdminReviewSummary.fromJson(
      await _client.getObject('/admin/review-summary', headers: _headers()),
    ),
  );

  // --- role assignment (requires the admin:super_admin active role) ---------

  /// `GET /admin/auth/roles` — assignable role names.
  Future<List<String>> assignableRoles() async {
    final json = await _authed(
      () => _client.getObject('/admin/auth/roles', headers: _headers()),
    );
    final raw = json['roles'];
    return raw is List
        ? raw.whereType<String>().toList(growable: false)
        : const [];
  }

  /// `GET /admin/auth/users/{id}/roles` — direct (user-assigned) roles.
  Future<List<String>> userRoles(String userId) async {
    final json = await _authed(
      () => _client.getObject(
        '/admin/auth/users/$userId/roles',
        headers: _headers(),
      ),
    );
    final raw = json['roles'];
    return raw is List
        ? raw.whereType<String>().toList(growable: false)
        : const [];
  }

  /// `PUT /admin/auth/users/{id}/roles/{role}`.
  Future<void> assignRole(String userId, String role) async {
    await _authed(
      () => _client.put(
        '/admin/auth/users/$userId/roles/${Uri.encodeComponent(role)}',
        headers: _headers(),
      ),
    );
  }

  /// `DELETE /admin/auth/users/{id}/roles/{role}`.
  Future<void> revokeRole(String userId, String role) async {
    await _authed(
      () => _client.delete(
        '/admin/auth/users/$userId/roles/${Uri.encodeComponent(role)}',
        headers: _headers(),
      ),
    );
  }

  Future<ApiPage<AdminUser>> users({
    int page = 1,
    int limit = 20,
    String? keyword,
    bool includePii = false,
  }) => _authed(
    () => _client.getPage(
      '/admin/users',
      query: {
        'page': page,
        'limit': limit,
        'include_pii': includePii,
        if (keyword != null && keyword.trim().isNotEmpty)
          'keyword': keyword.trim(),
      },
      headers: _headers(),
      parseItem: AdminUser.fromJson,
    ),
  );

  Future<List<AdmissionUser>> admissionUsers() => _authed(
    () => _client.getList(
      '/admin/admission/users',
      query: {'status': 'pending'},
      headers: _headers(),
      parseItem: AdmissionUser.fromJson,
    ),
  );

  Future<AdmissionUser> decideAdmission(
    String id, {
    required bool approve,
    String? reason,
  }) async {
    final trimmed = reason?.trim();
    if (!approve && (trimmed == null || trimmed.isEmpty) ||
        (trimmed?.length ?? 0) > 500) {
      throw ArgumentError('A rejection requires a reason (1–500 characters)');
    }
    final json = await _authed(
      () => _client.post(
        '/admin/admission/users/${Uri.encodeComponent(id)}/decision',
        headers: _headers(),
        body: {
          'action': approve ? 'approve' : 'reject',
          if (trimmed != null && trimmed.isNotEmpty) 'reason': trimmed,
        },
      ),
    );
    if (json is! Map) throw _shape('POST', '/admin/admission/users/decision');
    return AdmissionUser.fromJson(Map<String, dynamic>.from(json));
  }

  Future<String> botTicket() async {
    final json = await _authed(
      () => _client.post('/admin/bot/sso-ticket', headers: _headers()),
    );
    if (json is! Map ||
        json['ticket'] is! String ||
        (json['ticket'] as String).trim().isEmpty) {
      throw _shape('POST', '/admin/bot/sso-ticket');
    }
    return json['ticket'] as String;
  }

  /// 为内嵌面板换一张 bot JWT：后台签一次性票据，再由 bot 的 JSON SSO 端点换票。
  ///
  /// 面板运行在 WebF / 沙箱 iframe 里，读不到 bot 的 HttpOnly cookie，故不能复用
  /// 浏览器 302 流程；票据走服务端一次性兑换，令牌只交给当前面板进程。
  /// 未登录后台或缺少 `admin.bot_panel` 时返回无令牌会话（宿主显示“无法打开面板”，
  /// 面板没有自带登录页可回落）。
  Future<AdminBotSession> botPanelSession() async {
    final origin = Uri.parse(_client.baseUrl).origin;
    final apiBase = '$origin/bot';
    String? token;
    String? username;
    try {
      final ticket = await botTicket();
      // 独立 Dio：不能把社区后台的 Bearer/cookie 带到 bot 域；复用底层
      // adapter 只为保持测试/代理注入生效。
      const timeout = Duration(seconds: 15);
      final dio = Dio(
        BaseOptions(
          connectTimeout: timeout,
          receiveTimeout: timeout,
          sendTimeout: timeout,
        ),
      )..httpClientAdapter = _client.dio.httpClientAdapter;
      final response = await dio.get<Object?>(
        '$apiBase/api/v1/auth/sso/token',
        queryParameters: {'ticket': ticket},
        options: Options(
          headers: {'Accept': 'application/json'},
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      final body = response.data;
      if (body is Map) {
        final data = body['data'];
        if (data is Map && data['token'] is String) {
          token = data['token'] as String;
          username = data['username'] as String?;
        }
      }
    } on ApiException {
      // 后台会话缺失/无权限（403）：保持无令牌，宿主显示“无法打开面板”。
    } catch (_) {
      // 网络或 bot 未接入：同样不阻塞面板加载。
    }
    return AdminBotSession(apiBase: apiBase, token: token, username: username);
  }

  // --- bot proxy (requires admin.bot_panel) ---------------------------------

  /// `GET /admin/bot/overview` — aggregates from the bot process.
  Future<AdminBotOverview> botOverview() => _authed(
    () async => AdminBotOverview.fromJson(
      await _client.getObject('/admin/bot/overview', headers: _headers()),
    ),
  );

  /// `GET /admin/bot/logs/history` — recent log lines.
  Future<List<Map<String, dynamic>>> botLogHistory() async {
    final json = await _authed(
      () => _client.getObject('/admin/bot/logs/history', headers: _headers()),
    );
    final raw = json['logs'];
    return raw is List
        ? raw
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList(growable: false)
        : const <Map<String, dynamic>>[];
  }

  Future<List<AdminBotResource>> botPlatforms() => _authed(() async {
    final json = await _client.getObject(
      '/admin/bot/platforms',
      headers: _headers(),
    );
    final raw = json['items'];
    return raw is List
        ? raw
              .whereType<Map>()
              .map(
                (e) => AdminBotResource.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList(growable: false)
        : const <AdminBotResource>[];
  });

  Future<void> botUpdatePlatform(String id, {required bool enabled}) async {
    await _authed(
      () => _client.patch(
        '/admin/bot/platforms/${Uri.encodeComponent(id)}',
        headers: _headers(),
        body: {'enabled': enabled},
      ),
    );
  }

  Future<List<AdminBotResource>> botProviders() => _authed(() async {
    final json = await _client.getObject(
      '/admin/bot/providers',
      headers: _headers(),
    );
    final raw = json['items'];
    return raw is List
        ? raw
              .whereType<Map>()
              .map(
                (e) => AdminBotResource.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList(growable: false)
        : const <AdminBotResource>[];
  });

  Future<void> botUpdateProvider(String id, {required bool enabled}) async {
    await _authed(
      () => _client.patch(
        '/admin/bot/providers/${Uri.encodeComponent(id)}',
        headers: _headers(),
        body: {'enabled': enabled},
      ),
    );
  }

  Future<AdminBotListResult> _botList(String path) => _authed(
    () async => AdminBotListResult.fromJson(
      await _client.getObject(path, headers: _headers()),
    ),
  );

  Future<AdminBotListResult> botPlugins() => _botList('/admin/bot/plugins');
  Future<AdminBotListResult> botKnowledge() => _botList('/admin/bot/knowledge');
  Future<AdminBotListResult> botConfig() => _botList('/admin/bot/config');

  Future<void> botUpdatePlugin(String name, {required bool enabled}) async {
    await _authed(
      () => _client.patch(
        '/admin/bot/plugins/${Uri.encodeComponent(name)}',
        headers: _headers(),
        body: {'enabled': enabled},
      ),
    );
  }

  /// `POST /admin/bot/pip/install` — install a package into the bot env.
  Future<Map<String, dynamic>> botPipInstall({
    String? package,
    String? mirror,
  }) async {
    final raw = await _authed(
      () => _client.post(
        '/admin/bot/pip/install',
        headers: _headers(),
        body: {'package': ?package, 'mirror': ?mirror},
      ),
    );
    return raw is Map
        ? Map<String, dynamic>.from(raw)
        : const <String, dynamic>{};
  }

  /// `GET /admin/bot/logs/live` — raw SSE byte stream from the bot.
  Future<Stream<List<int>>> botLogsLive() async {
    await _ensureFresh();
    final response = await _client.dio.get<ResponseBody>(
      '/admin/bot/logs/live',
      options: Options(
        responseType: ResponseType.stream,
        headers: {
          ..._headers(),
          'Accept': 'text/event-stream',
          'Cache-Control': 'no-cache',
        },
      ),
    );
    return response.data?.stream ?? const Stream<List<int>>.empty();
  }

  /// `GET /admin/bot/logs/export` — diagnostic ZIP (redacted by default).
  Future<List<int>> botExportLogs({bool redact = true}) async {
    await _ensureFresh();
    final response = await _client.dio.get<List<int>>(
      '/admin/bot/logs/export',
      queryParameters: {'redact': redact},
      options: Options(responseType: ResponseType.bytes, headers: _headers()),
    );
    return response.data ?? const [];
  }

  // --- analytics / reports -------------------------------------------------

  /// `GET /admin/analytics/{dataset}/summary` — dataset-specific aggregates.
  Future<List<Map<String, dynamic>>> analyticsSummary(String dataset) =>
      _authed(
        () => _client.getList(
          '/admin/analytics/${Uri.encodeComponent(dataset)}/summary',
          headers: _headers(),
          parseItem: (row) => row,
        ),
      );

  /// `GET /admin/analytics/{dataset}` — raw rows (ClickHouse).
  Future<ApiPage<Map<String, dynamic>>> analyticsRows(
    String dataset, {
    int page = 1,
    int limit = 50,
  }) => _authed(
    () => _client.getPage(
      '/admin/analytics/${Uri.encodeComponent(dataset)}',
      query: {'page': page, 'limit': limit},
      headers: _headers(),
      parseItem: (row) => row,
    ),
  );

  /// `GET /admin/points-report` — daily points buckets (TimescaleDB cagg).
  Future<Map<String, dynamic>> pointsReport({int days = 30, String? reason}) =>
      _authed(
        () => _client.getObject(
          '/admin/points-report',
          query: {
            'days': days,
            if (reason != null && reason.isNotEmpty) 'reason': reason,
          },
          headers: _headers(),
        ),
      );

  /// `GET /admin/user-dim` — offline user dimension table (may lag).
  Future<ApiPage<AdminDimUser>> userDim({
    int page = 1,
    int limit = 20,
    String? query,
  }) => _authed(
    () => _client.getPage(
      '/admin/user-dim',
      query: {
        'page': page,
        'limit': limit,
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      },
      headers: _headers(),
      parseItem: AdminDimUser.fromJson,
    ),
  );

  /// `GET /admin/event-failures` — archived (dead-lettered) events.
  Future<List<AdminEventFailure>> eventFailures({int limit = 100}) => _authed(
    () => _client.getList(
      '/admin/event-failures',
      query: {'limit': limit},
      headers: _headers(),
      parseItem: AdminEventFailure.fromJson,
    ),
  );

  Future<void> replayEventFailure(String id) => _authed(
    () => _client.post(
      '/admin/event-failures/${Uri.encodeComponent(id)}/replay',
      headers: _headers(),
    ),
  );

  // --- chat governance -----------------------------------------------------

  Future<List<AdminChatBan>> chatBans({int limit = 100}) => _authed(() async {
    final data = await _client.get(
      '/admin/chat/bans',
      query: {'limit': limit},
      headers: _headers(),
    );
    final raw = data is Map ? data['items'] : null;
    if (raw is! List) return const <AdminChatBan>[];
    return [
      for (final row in raw)
        if (row is Map) AdminChatBan.fromJson(Map<String, dynamic>.from(row)),
    ];
  });

  Future<void> liftChatBan(String userId) => _authed(
    () => _client.delete(
      '/admin/chat/bans/${Uri.encodeComponent(userId)}',
      headers: _headers(),
    ),
  );

  // --- content -------------------------------------------------------------

  Future<ApiPage<AdminContentItem>> contentItems({
    int page = 1,
    int limit = 20,
    String? contentType,
  }) {
    return _authed(
      () => _client.getPage(
        '/admin/content/items',
        query: {'page': page, 'limit': limit, 'content_type': ?contentType},
        headers: _headers(),
        parseItem: AdminContentItem.fromJson,
      ),
    );
  }

  /// `DELETE /admin/content/article-comment/{id}` — remove one comment.
  Future<void> deleteContentComment(String id) => _authed(
    () => _client.delete(
      '/admin/content/article-comment/${Uri.encodeComponent(id)}',
      headers: _headers(),
    ),
  );

  /// `DELETE /admin/content/series/{id}` — remove a series (and its chapters).
  Future<void> deleteContentSeries(String id) => _authed(
    () => _client.delete(
      '/admin/content/series/${Uri.encodeComponent(id)}',
      headers: _headers(),
    ),
  );

  Future<void> deleteContentItem(String id) async {
    await _authed(
      () => _client.delete('/admin/content/item/$id', headers: _headers()),
    );
  }

  // --- reports -------------------------------------------------------------

  Future<ApiPage<AdminReport>> reports({
    int page = 1,
    int limit = 20,
    String? status,
  }) {
    return _authed(
      () => _client.getPage(
        '/admin/reports',
        query: {'page': page, 'limit': limit, 'status': ?status},
        headers: _headers(),
        parseItem: AdminReport.fromJson,
      ),
    );
  }

  // --- moderation rules ----------------------------------------------------

  Future<List<AdminRule>> rules() {
    return _authed(
      () => _client.getList(
        '/admin/moderation/rules',
        headers: _headers(),
        parseItem: AdminRule.fromJson,
      ),
    );
  }

  Future<AdminRule> createRule({
    required String pattern,
    required bool isRegex,
    required String action,
    required double weight,
    required bool enabled,
  }) async {
    final json = await _authed(
      () => _client.post(
        '/admin/moderation/rules',
        headers: _headers(),
        body: {
          'pattern': pattern,
          'is_regex': isRegex,
          'action': action,
          'weight': weight,
          'enabled': enabled,
        },
      ),
    );
    if (json is! Map) throw _shape('POST', '/admin/moderation/rules');
    return AdminRule.fromJson(Map<String, dynamic>.from(json));
  }

  Future<AdminRule> updateRule(
    String id, {
    String? pattern,
    bool? isRegex,
    String? action,
    double? weight,
    bool? enabled,
  }) async {
    final json = await _authed(
      () => _client.patch(
        '/admin/moderation/rules/$id',
        headers: _headers(),
        body: {
          'pattern': ?pattern,
          'is_regex': ?isRegex,
          'action': ?action,
          'weight': ?weight,
          'enabled': ?enabled,
        },
      ),
    );
    if (json is! Map) throw _shape('PATCH', '/admin/moderation/rules/$id');
    return AdminRule.fromJson(Map<String, dynamic>.from(json));
  }

  Future<void> deleteRule(String id) async {
    await _authed(
      () => _client.delete('/admin/moderation/rules/$id', headers: _headers()),
    );
  }

  Future<AdminRuleTestResult> testRules(String text) async {
    final json = await _authed(
      () => _client.post(
        '/admin/moderation/rules/test',
        headers: _headers(),
        body: {'text': text},
      ),
    );
    if (json is! Map) throw _shape('POST', '/admin/moderation/rules/test');
    return AdminRuleTestResult.fromJson(Map<String, dynamic>.from(json));
  }

  // --- files ---------------------------------------------------------------

  /// The review queue is the public `/files` listing with a status filter; it
  /// is visibility-filtered by the caller's bearer session, so the admin must
  /// also be signed in to the desktop app (the panel's entry gate requires it).
  Future<ApiPage<AdminFile>> files({
    int page = 1,
    int limit = 50,
    String status = 'pending',
  }) {
    return _authed(
      () => _client.getPage(
        '/files',
        query: {'page': page, 'limit': limit, 'status': status},
        headers: _headers(),
        parseItem: AdminFile.fromJson,
      ),
    );
  }

  Future<AdminBatchReviewResult> reviewFiles({
    required List<String> fileIds,
    required String status,
    String? comment,
  }) async {
    final json = await _authed(
      () => _client.post(
        '/files/review-batch',
        headers: _headers(),
        body: {
          'file_ids': fileIds,
          'status': status,
          if (comment != null && comment.isNotEmpty) 'review_comment': comment,
        },
      ),
    );
    if (json is! Map) throw _shape('POST', '/files/review-batch');
    return AdminBatchReviewResult.fromJson(Map<String, dynamic>.from(json));
  }

  /// `POST /files/{id}/review` — single-file approve/reject (multipart form).
  Future<void> reviewFile(
    String fileId, {
    required String status,
    String? comment,
  }) async {
    final form = FormData.fromMap({
      'status': status,
      if (comment != null && comment.isNotEmpty) 'review_comment': comment,
    });
    await _authed(
      () => _client.postForm(
        '/files/$fileId/review',
        form: form,
        headers: _headers(),
      ),
    );
  }

  // --- application review actions -------------------------------------------

  /// `POST /content/boards/applications/{id}/review` — approve/moderate a board
  /// application. Requires the admin cookie session plus step-up 2FA.
  Future<void> reviewBoardApplication(
    String id, {
    required bool approve,
    String? note,
  }) async {
    await _authed(
      () => _client.post(
        '/content/boards/applications/$id/review',
        headers: _headers(),
        body: {
          'approve': approve,
          if (note != null && note.isNotEmpty) 'note': note,
        },
      ),
    );
  }

  /// `POST /content/columns/applications/{id}/review`.
  Future<void> reviewColumnApplication(
    String id, {
    required bool approve,
    String? note,
  }) async {
    await _authed(
      () => _client.post(
        '/content/columns/applications/$id/review',
        headers: _headers(),
        body: {
          'status': approve ? 'approved' : 'rejected',
          if (note != null && note.isNotEmpty) 'review_note': note,
        },
      ),
    );
  }

  /// `POST /projects/applications/{id}/review`.
  Future<void> reviewProjectApplication(
    String id, {
    required bool approve,
    String? note,
  }) async {
    await _authed(
      () => _client.post(
        '/projects/applications/$id/review',
        headers: _headers(),
        body: {
          'approve': approve,
          if (note != null && note.isNotEmpty) 'note': note,
        },
      ),
    );
  }

  // --- dlq -----------------------------------------------------------------

  Future<List<AdminDlqItem>> dlq({String status = 'pending', int limit = 100}) {
    return _authed(
      () => _client.getList(
        '/admin/dlq',
        query: {'status': status, 'limit': limit},
        headers: _headers(),
        parseItem: AdminDlqItem.fromJson,
      ),
    );
  }

  Future<void> requeueDlq(String id) async {
    await _authed(
      () => _client.post('/admin/dlq/$id/requeue', headers: _headers()),
    );
  }

  Future<void> discardDlq(String id) async {
    await _authed(
      () => _client.post('/admin/dlq/$id/discard', headers: _headers()),
    );
  }

  // --- session internals ---------------------------------------------------

  Map<String, String> _headers({bool refresh = false}) {
    if (kIsWeb) return const {};
    final parts = <String>[
      if (_access != null) '$_accessCookie=$_access',
      if (refresh && _refresh != null) '$_refreshCookie=$_refresh',
    ];
    return {'Cookie': parts.join('; ')};
  }

  Future<T> _authed<T>(Future<T> Function() run) async {
    await _ensureFresh();
    try {
      return await run();
    } on ApiException catch (error) {
      // Admin session failures come back as FORBIDDEN (cookie guard), not
      // 401. Refresh once and replay; a genuine permission denial simply
      // fails again and is surfaced unchanged.
      if (error.code == ApiCode.forbidden || error.isUnauthenticated) {
        await _refreshOnce();
        return await run();
      }
      rethrow;
    }
  }

  Future<void> _ensureFresh() async {
    final access = _access;
    if (access == null) return;
    final expiry = _jwtExpiry(access);
    if (expiry == null ||
        expiry.difference(DateTime.now().toUtc()) <
            const Duration(minutes: 1)) {
      await _refreshOnce();
    }
  }

  Future<void> _refreshOnce() {
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;
    final future = _doRefresh();
    _refreshInFlight = future;
    return future.whenComplete(() {
      if (identical(_refreshInFlight, future)) _refreshInFlight = null;
    });
  }

  Future<void> _doRefresh() async {
    final refreshToken = _refresh;
    if (!kIsWeb && refreshToken == null) {
      await _clearRemote();
      throw const ApiException(
        code: ApiCode.forbidden,
        message: '后台会话已失效',
        method: 'POST',
        path: '/admin/auth/refresh',
      );
    }
    final Response<dynamic> response;
    try {
      response = await _client.dio.post<dynamic>(
        '/admin/auth/refresh',
        options: Options(
          validateStatus: (_) => true,
          headers: kIsWeb
              ? const {}
              : {'Cookie': '$_refreshCookie=$refreshToken'},
        ),
      );
    } catch (_) {
      // Transport failure: keep the local pair so a later call can retry.
      rethrow;
    }
    try {
      _unwrap(response, 'POST', '/admin/auth/refresh');
    } on ApiException {
      await _clearRemote();
      rethrow;
    }
    _adoptCookies(response);
    if (!isSignedIn) {
      await _clearRemote();
      throw const ApiException(
        code: ApiCode.forbidden,
        message: '后台会话已失效',
        method: 'POST',
        path: '/admin/auth/refresh',
      );
    }
  }

  void _adoptCookies(Response<dynamic> response) {
    if (kIsWeb) {
      _webSession = true;
      _prefs.setBool(webSessionStoreKey, true);
      return;
    }
    final raw = response.headers['set-cookie'];
    if (raw == null) return;
    var access = _access;
    var refresh = _refresh;
    for (final line in raw) {
      for (final match in _cookiePattern.allMatches(line)) {
        final name = match.group(1);
        final value = match.group(2);
        if (value == null || value.isEmpty) continue;
        if (name == _accessCookie) access = value;
        if (name == _refreshCookie) refresh = value;
      }
    }
    _access = access;
    _refresh = refresh;
    if (access != null) _prefs.setString(accessStoreKey, access);
    if (refresh != null) _prefs.setString(refreshStoreKey, refresh);
  }

  Future<void> _clearRemote() async {
    _clearLocal();
    await _prefs.remove(accessStoreKey);
    await _prefs.remove(refreshStoreKey);
    await _prefs.remove(webSessionStoreKey);
  }

  void _clearLocal() {
    _access = null;
    _refresh = null;
    _webSession = false;
  }

  /// Unwraps the `{code,message,data}` envelope without applying the bearer
  /// client's error mapping (the admin endpoints share the envelope, but these
  /// raw calls need the `set-cookie` headers that [ApiClient] hides).
  Object? _unwrap(Response<dynamic> response, String method, String path) {
    final body = response.data;
    final status = response.statusCode ?? 0;
    if (body is Map) {
      final code = body['code'];
      if (code is int) {
        if (code == ApiCode.ok) return body['data'];
        throw ApiException(
          code: code,
          message: '${body['message'] ?? '请求失败（$code）'}',
          statusCode: status,
          method: method,
          path: path,
        );
      }
    }
    if (status >= 200 && status < 300) return body;
    throw ApiException(
      code: status == 401
          ? ApiCode.unauthorized
          : status == 403
          ? ApiCode.forbidden
          : status >= 500
          ? ApiCode.internalError
          : ApiCode.badRequest,
      message: 'HTTP $status',
      statusCode: status,
      method: method,
      path: path,
    );
  }

  static ApiException _shape(String method, String path) => ApiException(
    code: ApiCode.internalError,
    message: '后台响应格式错误',
    method: method,
    path: path,
  );

  static DateTime? _jwtExpiry(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final decoded = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final payload = jsonDecode(decoded);
      if (payload is! Map) return null;
      final exp = payload['exp'];
      if (exp is! num) return null;
      return DateTime.fromMillisecondsSinceEpoch(
        exp.toInt() * 1000,
        isUtc: true,
      );
    } catch (_) {
      return null;
    }
  }
}

final RegExp _cookiePattern = RegExp(
  r'(?:^|[,;]\s*)(admin_session|admin_refresh)=([^;,\s]+)',
);

int _asInt(Object? value, [int fallback = 0]) =>
    value is num ? value.toInt() : fallback;

int? _asIntOrNull(Object? value) => value is num ? value.toInt() : null;

double _asDouble(Object? value, [double fallback = 0]) =>
    value is num ? value.toDouble() : fallback;

DateTime? _asLocal(Object? value) {
  final raw = '${value ?? ''}';
  if (raw.isEmpty || raw == 'null') return null;
  return DateTime.tryParse(raw)?.toLocal();
}

/// One row of `/admin/user-dim` (offline ETL copy; may lag minutes).
class AdminDimUser {
  const AdminDimUser({
    required this.userId,
    required this.username,
    required this.accountLevel,
    required this.isBanned,
    required this.isLocked,
    this.nickname,
    this.role,
    this.createdAt,
    this.syncTs,
  });

  final String userId;
  final String username;
  final String accountLevel;
  final bool isBanned;
  final bool isLocked;
  final String? nickname;
  final String? role;
  final DateTime? createdAt;
  final DateTime? syncTs;

  factory AdminDimUser.fromJson(Map<String, dynamic> json) => AdminDimUser(
    userId: '${json['user_id'] ?? ''}',
    username: '${json['username'] ?? ''}',
    accountLevel: '${json['account_level'] ?? ''}',
    isBanned: json['is_banned'] == true,
    isLocked: json['is_locked'] == true,
    nickname: json['nickname'] as String?,
    role: json['role'] as String?,
    createdAt: _asLocal(json['created_at']),
    syncTs: _asLocal(json['sync_ts']),
  );
}

/// One archived event from `/admin/event-failures`.
class AdminEventFailure {
  const AdminEventFailure({
    required this.id,
    required this.eventId,
    required this.routingKey,
    required this.attemptCount,
    required this.reason,
    this.replayedAt,
  });

  final String id;
  final String eventId;
  final String routingKey;
  final int attemptCount;
  final String reason;
  final String? replayedAt;

  bool get replayed => replayedAt != null && replayedAt!.isNotEmpty;

  factory AdminEventFailure.fromJson(Map<String, dynamic> json) =>
      AdminEventFailure(
        id: '${json['id'] ?? ''}',
        eventId: '${json['event_id'] ?? ''}',
        routingKey: '${json['routing_key'] ?? ''}',
        attemptCount: _asInt(json['attempt_count']),
        reason: '${json['reason'] ?? ''}',
        replayedAt: json['replayed_at'] as String?,
      );
}

/// One chat ban from `/admin/chat/bans`.
class AdminChatBan {
  const AdminChatBan({
    required this.userId,
    required this.username,
    required this.reason,
    required this.active,
    this.nickname,
    this.bannedUntil,
    this.createdBy,
    this.createdAt,
  });

  final String userId;
  final String username;
  final String reason;
  final bool active;
  final String? nickname;
  final String? bannedUntil;
  final String? createdBy;
  final DateTime? createdAt;

  factory AdminChatBan.fromJson(Map<String, dynamic> json) => AdminChatBan(
    userId: '${json['user_id'] ?? ''}',
    username: '${json['username'] ?? ''}',
    reason: '${json['reason'] ?? ''}',
    active: json['active'] == true,
    nickname: json['nickname'] as String?,
    bannedUntil: json['banned_until'] as String?,
    createdBy: json['created_by'] as String?,
    createdAt: _asLocal(json['created_at']),
  );
}
