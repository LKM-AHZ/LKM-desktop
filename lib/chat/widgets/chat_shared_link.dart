import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/services/deeplink_service.dart';
import 'package:island/core/theme.dart';
import 'package:island/files/screens/file_detail.dart';
import 'package:island/posts/screens/post_detail.dart';
import 'package:island/route.gr.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

const chatSharedLinkTag = 'chat-shared-link';

({String id, bool file})? parseChatSharedLink(Uri uri) {
  final parts = lkmLinkPathSegments(uri);
  if (parts == null) return null;
  String? id;
  bool file = false;
  if (parts.length == 2 && (parts[0] == 'files' || parts[0] == 'content')) {
    id = parts[1];
    file = parts[0] == 'files';
  } else if (parts.length == 3 && parts[0] == 'forum' && parts[1] == 'post') {
    id = parts[2];
  }
  if (id == null ||
      !RegExp(
        r'^[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}$',
        caseSensitive: false,
      ).hasMatch(id)) {
    return null;
  }
  return (id: id, file: file);
}

class ChatSharedLinkSyntax extends md.BlockSyntax {
  const ChatSharedLinkSyntax();

  @override
  RegExp get pattern => RegExp(r'^ {0,3}\S+ *$');

  @override
  bool canParse(md.BlockParser parser) {
    if (parser.currentSyntax is md.ParagraphSyntax) return false;
    final next = parser.peek(1);
    if (next != null && next.content.trim().isNotEmpty) return false;
    final uri = Uri.tryParse(parser.current.content.trim());
    return uri != null && parseChatSharedLink(uri) != null;
  }

  @override
  bool canEndBlock(md.BlockParser parser) =>
      parser.currentSyntax is! md.ParagraphSyntax;

  @override
  md.Node? parse(md.BlockParser parser) {
    final href = parser.current.content.trim();
    final link = parseChatSharedLink(Uri.parse(href));
    if (link == null) return null;
    parser.advance();
    return md.Element.withTag(chatSharedLinkTag)
      ..attributes['id'] = link.id
      ..attributes['file'] = '${link.file}';
  }
}

class ChatSharedLinkBuilder extends MarkdownElementBuilder {
  @override
  bool isBlockElement() => true;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) => ChatSharedLink(
    id: element.attributes['id']!,
    file: element.attributes['file'] == 'true',
  );
}

/// Read the resource as the recipient. No embedded snapshot bypasses its ACL or expiry.
class ChatSharedLink extends ConsumerWidget {
  const ChatSharedLink({super.key, required this.id, required this.file});
  final String id;
  final bool file;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<({String title, String subtitle})?> resource = file
        ? ref
              .watch(fileDetailProvider(id))
              .whenData(
                (f) => (
                  title: f.originalName,
                  subtitle: f.expiresAt == null
                      ? 'chatSharing.permanent'.tr()
                      : 'chatSharing.expires'.tr(
                          args: [
                            DateFormat('yyyy-MM-dd HH:mm').format(f.expiresAt!),
                          ],
                        ),
                ),
              )
        : ref
              .watch(contentItemProvider(id))
              .whenData(
                (p) => p == null
                    ? null
                    : (
                        title: p.title,
                        subtitle: p.excerpt.isEmpty ? p.authorName : p.excerpt,
                      ),
              );
    final theme = Theme.of(context);
    void retry() {
      if (file) {
        ref.invalidate(fileDetailProvider(id));
      } else {
        ref.invalidate(contentItemProvider(id));
      }
    }

    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: SolRadius.cardRadius,
      clipBehavior: Clip.antiAlias,
      child: resource.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(SolSpace.lg),
          child: LinearProgressIndicator(),
        ),
        error: (_, _) => _unavailable(retry),
        data: (data) => data == null
            ? _unavailable(retry)
            : InkWell(
                onTap: () {
                  final router = StackRouterScope.of(context)?.controller;
                  if (router == null) return;
                  router.root.push(
                    file ? FileDetailRoute(id: id) : ContentDetailRoute(id: id),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(SolSpace.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        file ? Symbols.description : Symbols.article,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: SolSpace.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              file
                                  ? 'chatSharing.file'.tr()
                                  : 'chatSharing.post'.tr(),
                              style: theme.textTheme.labelSmall,
                            ),
                            Text(
                              data.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                            if (data.subtitle.isNotEmpty)
                              Text(
                                data.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      const Icon(Symbols.chevron_right, size: 18),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _unavailable(VoidCallback retry) => Padding(
    padding: const EdgeInsets.all(SolSpace.md),
    child: Row(
      children: [
        Expanded(child: Text('chatSharing.unavailable'.tr())),
        IconButton(
          tooltip: 'retry'.tr(),
          onPressed: retry,
          icon: const Icon(Symbols.refresh),
        ),
      ],
    ),
  );
}
