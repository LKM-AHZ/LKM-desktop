import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/screens/profile.dart' show accountProvider;
import 'package:island/posts/screens/publisher_profile.dart'
    show publisherProvider;
import 'package:island/shared/widgets/content/cloud_files.dart';
import 'package:island/shared/widgets/content/markdown.dart'
    show StickerSpanNode;
import 'package:network_foundation/network_foundation.dart' show ContentStyle;
import 'package:network_sdk/network_sdk.dart';

/// A layout-only substitution. A widget occupies one UTF-16 slot. Keep the
/// username editable and reserve the remaining sticker offsets with invisible
/// word joiners. Neither the joiners nor the widget enter the source document.
typedef MediaToken = ({String source, bool standalone});

String mediaTail(String source) {
  if (!source.startsWith('@')) return '\u2060' * (source.length - 1);
  // Account and publisher qualifiers belong to the wire format only.
  if (source.startsWith('@u/') ||
      source.startsWith('@p/') ||
      source.startsWith('@r/')) {
    return '\u2060\u2060${source.substring(3)}';
  }
  return source.substring(1);
}

InlineSpan? buildMediaSpan(String source, TextStyle style, bool standalone) {
  if (!RegExp(
    r'^(?:@[A-Za-z0-9_./-]+|:[a-z0-9_]+\+[a-z0-9_-]+:)$',
  ).hasMatch(source)) {
    return null;
  }
  return TextSpan(
    style: style,
    children: [
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: InlineMedia(token: (source: source, standalone: standalone)),
      ),
      TextSpan(text: mediaTail(source)),
    ],
  );
}

Widget? buildMediaWidget(
  BuildContext context,
  TextStyle style,
  Object placeholder,
) => placeholder is MediaToken ? InlineMedia(token: placeholder) : null;

class InlineMedia extends StatelessWidget {
  const InlineMedia({super.key, required this.token});
  final MediaToken token;
  @override
  Widget build(BuildContext context) {
    final source = token.source;
    final colors = Theme.of(context).colorScheme;
    final sticker = ContentStyle(colors).sticker(const TextStyle());
    return IgnorePointer(
      child: source.startsWith('@')
          ? _Avatar(key: ValueKey(source), alias: source.substring(1))
          : StickerSpanNode(
              placeholder: source.substring(1, source.length - 1),
              backgroundColor: sticker.backgroundColor!,
              foregroundColor: sticker.color!,
              isStandalone: token.standalone,
            ),
    );
  }
}

class _Avatar extends ConsumerStatefulWidget {
  const _Avatar({super.key, required this.alias});
  final String alias;
  @override
  ConsumerState<_Avatar> createState() => _AvatarState();
}

class _AvatarState extends ConsumerState<_Avatar> {
  Timer? _wait;
  @override
  void initState() {
    super.initState();
    // Don't issue a profile request for each keystroke during autocomplete.
    _wait = Timer(
      const Duration(milliseconds: 220),
      () => setState(() => _wait = null),
    );
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fallback = Text(
      '@',
      style: ContentStyle(theme.colorScheme).mention(ContentStyle.body(theme)),
    );
    if (_wait != null) return fallback;
    final parts = widget.alias.split('/');
    final type = parts.length == 1 ? 'u' : parts.first;
    final id = parts.last;
    if (id.isEmpty || (type != 'u' && type != 'p')) return fallback;
    final profile = type == 'u'
        ? ref.watch(accountProvider(id))
        : ref.watch(publisherProvider(id));
    return profile.when(
      data: (data) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: ProfilePictureWidget(
              file: type == 'u'
                  ? (data as SnAccount).profile.picture
                  : (data as SnPublisher).picture,
              radius: 9,
              fallbackIcon: type == 'u' ? Icons.person : Icons.storefront,
            ),
          ),
          fallback,
        ],
      ),
      loading: () => fallback,
      error: (_, _) => fallback,
    );
  }
}
