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
