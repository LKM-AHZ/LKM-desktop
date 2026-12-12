import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/content_api.dart';

class BlogSeries {
  const BlogSeries(this.id, this.title, this.ownerId, this.paths);
  final String id;
  final String title;
  final String ownerId;
  final List<String> paths;

  factory BlogSeries.fromJson(Map<String, dynamic> json) {
    final paths = <String>[];
    void walk(Object? nodes, String prefix) {
      if (nodes is! List) return;
      for (final node in nodes.whereType<Map>()) {
        final name = node['name'];
        if (name is! String) continue;
        final path = '$prefix$name';
        if (node['type'] == 'blob' &&
            RegExp(r'\.mdx?$', caseSensitive: false).hasMatch(path)) {
          paths.add(path);
        } else if (node['type'] == 'tree') {
          walk(node['children'], '$path/');
        }
      }
    }

    walk(json['fileTree'], '');
    return BlogSeries(
      '${json['id']}',
      '${json['title']}',
      '${json['ownerId']}',
      paths,
    );
  }
}

/// One blog-series comment (`GET /blog/series/{id}/comments`).
class BlogComment {
  const BlogComment({
    required this.id,
    required this.userId,
    required this.content,
    required this.createdAt,
    this.parentId,
    this.displayName = '',
  });

  final String id;
  final String userId;
  final String content;
  final String? parentId;
  final DateTime createdAt;
  final String displayName;

  factory BlogComment.fromJson(Map<String, dynamic> json) {
    final profile = json['profile'];
    final nickname = profile is Map ? '${profile['nickname'] ?? ''}' : '';
    return BlogComment(
      id: '${json['id'] ?? ''}',
      userId: '${json['user_id'] ?? ''}',
      content: '${json['content'] ?? ''}',
      parentId: json['parent_id'] as String?,
      createdAt:
          DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal() ??
          DateTime(1970),
      displayName: nickname,
    );
  }
}

class BlogFile {
  const BlogFile({required this.content, required this.version});
  final String content;
  final int version;

  factory BlogFile.fromJson(Object? raw) {
    if (raw is! Map ||
        raw['content'] is! String ||
        raw['version'] is! int ||
        (raw['version'] as int) < 1) {
      throw const FormatException('Invalid blog file response');
    }
    return BlogFile(
      content: raw['content'] as String,
      version: raw['version'] as int,
    );
  }
}

class BlogRevision {
  const BlogRevision({
    required this.version,
    required this.createdAt,
    this.message,
  });
  final int version;
  final String createdAt;
  final String? message;

  factory BlogRevision.fromJson(Map<String, dynamic> raw) => BlogRevision(
    version: raw['version'] as int,
    createdAt: raw['created_at'] as String,
    message: raw['message'] as String?,
  );
}

class BlogApi {
  const BlogApi(this.client);
  final ApiClient client;

  Future<BlogSeries> detail(String id) async {
    // Same six-level file tree selection as the website.
    var tree = 'name type';
    for (var i = 0; i < 5; i++) {
      tree = 'name type children { $tree }';
    }
    final data = await graphqlRequest(
      client,
      'query BlogSeriesDetail(\$id: ID!) { blogSeriesDetail(seriesId: \$id) { id title ownerId fileTree { $tree } } }',
      {'id': id},
    );
    final raw = data['blogSeriesDetail'];
    if (raw is! Map) throw const FormatException('Series not found');
    return BlogSeries.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<String> content(String id, String path) async {
    validatePath(path);
    final data = await graphqlRequest(
      client,
      r'''query BlogFileContent($seriesId: ID!, $filepath: String!) {
      blogFileContent(seriesId: $seriesId, filepath: $filepath) { filepath content }
    }''',
      {'seriesId': id, 'filepath': path},
    );
    final raw = data['blogFileContent'];
    if (raw is! Map || raw['content'] is! String) {
      throw const FormatException('File not found');
    }
    return raw['content'] as String;
  }

  Future<String> createSeries(String title) async {
    final raw = await client.post('/blog/series', body: {'title': title});
    if (raw is! Map || raw['id'] is! String) {
      throw const FormatException('Invalid series response');
    }
    return raw['id'] as String;
  }

  String _filePath(String id, String path) {
    validatePath(path);
    return '/blog/series/${Uri.encodeComponent(id)}/files/${path.split('/').map(Uri.encodeComponent).join('/')}';
  }

  Future<BlogFile> file(String id, String path) async =>
      BlogFile.fromJson(await client.get(_filePath(id, path)));

  Future<BlogFile> save(
    String id,
    String path,
    String content, {
    required int baseVersion,
  }) async => BlogFile.fromJson(
    await client.put(
      _filePath(id, path),
      body: {
        'content': content,
        'base_version': baseVersion,
        'message': 'save',
      },
    ),
  );

  Future<List<BlogRevision>> revisions(
    String id,
    String path, {
    int? before,
  }) async {
    validatePath(path);
    final raw = await client.get(
      '/blog/series/${Uri.encodeComponent(id)}/revisions',
      query: {'filepath': path, if (before != null) 'before_version': before},
    );
    if (raw is! Map || raw['items'] is! List) {
      throw const FormatException('Invalid blog history response');
    }
    return [
      for (final item in raw['items'] as List)
        BlogRevision.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  Future<BlogFile> revision(String id, String path, int version) async {
    validatePath(path);
    return BlogFile.fromJson(
      await client.get(
        '/blog/series/${Uri.encodeComponent(id)}/revisions/$version',
        query: {'filepath': path},
      ),
    );
  }

  Future<BlogFile> restore(
    String id,
    String path,
    int version, {
    required int baseVersion,
  }) async {
    validatePath(path);
    return BlogFile.fromJson(
      await client.post(
        '/blog/series/${Uri.encodeComponent(id)}/restore',
        body: {
          'filepath': path,
          'version': version,
          'base_version': baseVersion,
        },
      ),
    );
  }

  Future<void> publish(
    String id,
    String path,
    String title, {
    required int baseVersion,
  }) async {
    validatePath(path);
    await client.post(
      '/blog/series/${Uri.encodeComponent(id)}/publish',
      body: {
        'filepath': path,
        'base_version': baseVersion,
        if (title.trim().isNotEmpty) 'override': {'title': title},
      },
    );
  }

  /// `POST /blog/series/{id}/star` — toggle the viewer's star.
  Future<bool> star(String id) async {
    final raw = await client.post(
      '/blog/series/${Uri.encodeComponent(id)}/star',
    );
    if (raw is! Map) throw const FormatException('Invalid star response');
    return raw['starred'] == true;
  }

  /// `GET /blog/series/{id}/comments`.
  Future<List<BlogComment>> comments(String id) => client.getList(
    '/blog/series/${Uri.encodeComponent(id)}/comments',
    parseItem: BlogComment.fromJson,
  );

  Future<BlogComment> addComment(
    String id,
    String content, {
    String? parentId,
  }) async {
    final raw = await client.post(
      '/blog/series/${Uri.encodeComponent(id)}/comments',
      body: {'content': content, 'parent_id': ?parentId},
    );
    if (raw is! Map) throw const FormatException('Invalid comment response');
    return BlogComment.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> deleteComment(String id, String commentId) => client.delete(
    '/blog/series/${Uri.encodeComponent(id)}/comments/$commentId',
  );

  static void validatePath(String path) {
    if (path.isEmpty ||
        path.startsWith('/') ||
        path.contains('\\') ||
        path.split('/').any((s) => s.isEmpty || s == '..' || s == '.') ||
        !RegExp(r'\.mdx?$', caseSensitive: false).hasMatch(path)) {
      throw ArgumentError.value(
        path,
        'path',
        'Expected relative Markdown path',
      );
    }
  }
}
