import 'package:flutter_test/flutter_test.dart';
import 'package:island/discovery/models/search_scope.dart';

void main() {
  test('search scopes keep the agreed order', () {
    expect(SearchScope.values.map((scope) => scope.label).toList(), [
      '全部',
      '板块',
      '帖子',
      '文章',
      '项目',
      '专栏',
      '文件',
      '账号',
      '信息',
    ]);
  });

  test('only scopes the backend can filter expose a content type', () {
    expect(SearchScope.post.contentType, 'discussion');
    expect(SearchScope.article.contentType, 'article');
    expect(SearchScope.file.contentType, 'library_file');
    expect(SearchScope.all.contentType, isNull);
    // 目录型范围走统一 /search 的服务端检索（PR #3 曾在前端本地过滤列表）。
    expect(SearchScope.board.contentType, 'board');
    expect(SearchScope.project.contentType, 'project');
    expect(SearchScope.column.contentType, 'column');
    expect(SearchScope.board.isContentScope, isTrue);
    expect(SearchScope.project.isContentScope, isTrue);
    expect(SearchScope.column.isContentScope, isTrue);
    expect(SearchScope.board.isContentScope, isFalse);
    expect(SearchScope.info.isContentScope, isFalse);
  });

  test('contextual default scopes follow the active page', () {
    expect(defaultSearchScopeForTab('dashboard'), SearchScope.all);
    expect(defaultSearchScopeForTab('explore'), SearchScope.all);
    expect(defaultSearchScopeForTab('chat'), SearchScope.info);
    expect(SearchScope.fromId('project'), SearchScope.project);
    expect(SearchScope.fromId('missing'), SearchScope.all);
  });
}
