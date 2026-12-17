import 'package:flutter_test/flutter_test.dart';
import 'package:island/files/models/library_query.dart';
import 'package:island/files/utils/file_presentation.dart';

void main() {
  test('filter changes reset pagination, equivalent queries do not', () {
    const page = LibraryQuery(page: 4, keyword: 'report');
    expect(page.copyWith(keyword: ' report ').page, 4);
    for (final query in [
      page.copyWith(keyword: ''),
      page.copyWith(status: 'pending'),
      page.copyWith(category: 'physics'),
      page.copyWith(mime: 'image/'),
      page.copyWith(sort: 'downloads'),
    ]) {
      expect(query.page, 1);
    }
    expect(page.copyWith(page: 0).page, 1);
    expect(page.copyWith(page: 5).keyword, 'report');
    expect(page.copyWith(keyword: ' report '), page);
  });

  test('file sizes retain useful units for large resources', () {
    expect(libraryFileSize(0), '0 B');
    expect(libraryFileSize(1024), '1.0 KB');
    expect(libraryFileSize(1024 * 1024 * 1024 * 2), '2.0 GB');
  });
  test(
    'Office preview uses converted PDF and unsupported files are explicit',
    () {
      expect(
        libraryPreviewExtension('LECTURE.PPTX', 'application/octet-stream'),
        'pdf',
      );
      expect(libraryPreviewExtension('notes.md', 'text/markdown'), 'txt');
      expect(libraryPreviewExtension('archive.zip', 'application/zip'), isNull);
    },
  );
}
