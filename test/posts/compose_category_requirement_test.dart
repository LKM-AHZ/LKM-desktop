import 'package:flutter_test/flutter_test.dart';
import 'package:island/posts/widgets/compose/compose_shared.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

SnPublisher _publisher() => SnPublisher.fromJson({
  'id': 'publisher-1',
  'type': 0,
  'name': 'tester',
  'nick': 'Tester',
  'created_at': '2026-01-01T00:00:00Z',
  'updated_at': '2026-01-01T00:00:00Z',
});

void main() {
  group('compose category requirement', () {
    test('posts and articles need a category, linked blogs do not', () {
      for (final postType in [0, 1]) {
        final state = ComposeLogic.createState(postType: postType);
        addTearDown(() => ComposeLogic.dispose(state));
        expect(ComposeLogic.requiresCategory(state), isTrue);

        state.currentPublisher.value = _publisher();
        expect(ComposeLogic.canPublish(state), isFalse);

        state.categories.value = const [
          SnPostCategory(id: 'cat-math', slug: 'math', name: '数学'),
        ];
        expect(ComposeLogic.canPublish(state), isTrue);
      }

      final blog = ComposeLogic.createState(postType: 2);
      addTearDown(() => ComposeLogic.dispose(blog));
      expect(ComposeLogic.requiresCategory(blog), isFalse);
      blog.currentPublisher.value = _publisher();
      expect(ComposeLogic.canPublish(blog), isTrue);
    });
  });
}
