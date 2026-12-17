import 'package:flutter_test/flutter_test.dart';
import 'package:island/auth/models/web_auth_app_info.dart';

/// The AUTH process answers `/develop/apps/{slug}` with this shape (see
/// `auth/router_develop.py::app_info`); a key rename breaks the consent sheet,
/// so pin the parser against it.
void main() {
  test('parses the LKM /develop/apps payload', () {
    final info = WebAuthAppInfo.fromJson({
      'id': '11111111-1111-1111-1111-111111111111',
      'slug': 'demo',
      'name': 'Demo',
      'description': 'test app',
      'status': 0,
      'picture': null,
      'background': null,
      'verification': null,
      'links': <String, String?>{},
      'project_id': '11111111-1111-1111-1111-111111111111',
      'project': {
        'id': '11111111-1111-1111-1111-111111111111',
        'slug': 'demo',
        'name': 'Demo',
        'description': 'test app',
        'developer': {
          'id': '11111111-1111-1111-1111-111111111111',
          'publisher_id': '',
          'publisher': null,
        },
        'developer_id': '',
        'created_at': '2026-01-01T00:00:00Z',
        'updated_at': '2026-01-01T00:00:00Z',
        'deleted_at': null,
      },
      'resource_identifier': 'https://app.example',
      'created_at': '2026-01-01T00:00:00Z',
      'updated_at': '2026-01-01T00:00:00Z',
      'deleted_at': null,
    });

    expect(info.slug, 'demo');
    expect(info.name, 'Demo');
    expect(info.project?.developer.publisher, isNull);
  });
  test('accepts an application without a linked project', () {
    final info = WebAuthAppInfo.fromJson({
      'id': '11111111-1111-1111-1111-111111111111',
      'slug': 'unlinked',
      'name': 'Unlinked',
      'description': '',
      'status': 0,
      'picture': null,
      'background': null,
      'verification': null,
      'links': {},
      'project_id': null,
      'project': null,
      'resource_identifier': '',
      'created_at': '2026-01-01T00:00:00Z',
      'updated_at': '2026-01-01T00:00:00Z',
      'deleted_at': null,
    });
    expect(info.project, isNull);
    expect(info.projectId, isNull);
    expect(WebAuthAppInfo.fromJson(info.toJson()).slug, 'unlinked');
  });
}
