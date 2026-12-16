/// Immutable request state. Changing a filter always returns to the first page.
class LibraryQuery {
  const LibraryQuery({
    this.status = '',
    this.sort = 'newest',
    this.page = 1,
    this.category = '',
    this.mime = '',
    this.keyword = '',
  });

  final String status;
  final String sort;
  final int page;
  final String category;
  final String mime;
  final String keyword;

  bool get isFiltered =>
      status.isNotEmpty ||
      category.isNotEmpty ||
      mime.isNotEmpty ||
      keyword.isNotEmpty;

  LibraryQuery copyWith({
    String? status,
    String? sort,
    int? page,
    String? category,
    String? mime,
    String? keyword,
  }) {
    final nextStatus = status ?? this.status;
    final nextSort = sort ?? this.sort;
    final nextCategory = category ?? this.category;
    final nextMime = mime ?? this.mime;
    final nextKeyword = keyword?.trim() ?? this.keyword;
    final changed =
        nextStatus != this.status ||
        nextSort != this.sort ||
        nextCategory != this.category ||
        nextMime != this.mime ||
        nextKeyword != this.keyword;
    return LibraryQuery(
      status: nextStatus,
      sort: nextSort,
      category: nextCategory,
      mime: nextMime,
      keyword: nextKeyword,
      page: changed ? 1 : (page ?? this.page).clamp(1, 1 << 30),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LibraryQuery &&
      status == other.status &&
      sort == other.sort &&
      page == other.page &&
      category == other.category &&
      mime == other.mime &&
      keyword == other.keyword;

  @override
  int get hashCode => Object.hash(status, sort, page, category, mime, keyword);
}
