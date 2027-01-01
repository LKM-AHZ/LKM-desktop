import 'package:material_ui/material_ui.dart' show IconData;
import 'package:material_symbols_icons/symbols.dart';

/// Sections of the universal search page, in the order shown by the scope menu
/// and by the result tab strip.
enum SearchScope {
  all('all', '全部', Symbols.search),
  board('board', '板块', Symbols.grid_view),
  post('post', '帖子', Symbols.forum),
  article('article', '文章', Symbols.article),
  project('project', '项目', Symbols.rocket_launch),
  column('column', '专栏', Symbols.menu_book),
  file('file', '文件', Symbols.folder_open),
  account('account', '账号', Symbols.person_search),
  info('info', '信息', Symbols.chat);

  const SearchScope(this.id, this.label, this.icon);

  final String id;
  final String label;
  final IconData icon;

  /// Backend content type for the scopes the existing `/search` endpoint can
  /// filter. The remaining scopes are resolved from their own list endpoints
  /// on the client until a unified endpoint exists.
  String? get contentType => switch (this) {
    SearchScope.post => 'discussion',
    SearchScope.article => 'article',
    SearchScope.file => 'library_file',
    _ => null,
  };

  bool get isContentScope => switch (this) {
    SearchScope.all ||
    SearchScope.post ||
    SearchScope.article ||
    SearchScope.file => true,
    _ => false,
  };

  static SearchScope fromId(String? id) {
    for (final scope in SearchScope.values) {
      if (scope.id == id) return scope;
    }
    return SearchScope.all;
  }
}

/// Default scope when the global desktop search is opened from a root tab.
SearchScope defaultSearchScopeForTab(String tabId) => switch (tabId) {
  'chat' => SearchScope.info,
  _ => SearchScope.all,
};
