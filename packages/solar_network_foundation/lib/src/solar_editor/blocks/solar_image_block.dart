/// Image blocks keep more than a URL: alternative text, a visible caption and
/// the editor's layout (width/height/alignment).
library;

import 'package:flutter/material.dart';
import 'package:island_editor/island_editor.dart';
import 'package:markdown/markdown.dart' as md;

class SolarImageMeta {
  const SolarImageMeta({
    this.align = 'center',
    this.width,
    this.height,
    this.caption = '',
  });

  final String align;
  final double? width;
  final double? height;
  final String caption;

  bool get isEmpty =>
      align == 'center' && width == null && height == null && caption.isEmpty;
}

/// The title prefix that carries the layout/caption metadata.
const String kSolarImageTitlePrefix = 'lkm:';

/// Parses the Solar metadata title. Anything that is not an `lkm:` title —
/// including a user-written markdown title — is ignored.
SolarImageMeta parseSolarImageTitle(String? title) {
  final trimmed = (title ?? '').trim();
  if (!trimmed.startsWith(kSolarImageTitlePrefix)) {
    return const SolarImageMeta();
  }

  var align = 'center';
  double? width;
  double? height;
  var caption = '';
  for (final part
      in trimmed.substring(kSolarImageTitlePrefix.length).split(';')) {
    final eq = part.indexOf('=');
    if (eq <= 0) continue;
    final key = part.substring(0, eq);
    final value = part.substring(eq + 1);
    switch (key) {
      case 'w':
        width = double.tryParse(value);
      case 'h':
        height = double.tryParse(value);
      case 'align':
        if (value == 'left' || value == 'right' || value == 'center') {
          align = value;
        }
      case 'caption':
        try {
          caption = Uri.decodeComponent(value);
        } on ArgumentError {
          caption = value;
        }
    }
  }
  return SolarImageMeta(
    align: align,
    width: width,
    height: height,
    caption: caption,
  );
}

String encodeSolarImageTitle({
  required String align,
  double? width,
  double? height,
  String caption = '',
}) {
  final parts = <String>[
    if (align != 'center') 'align=$align',
    if (width != null) 'w=${width.round()}',
    if (height != null) 'h=${height.round()}',
    if (caption.isNotEmpty) 'caption=${Uri.encodeComponent(caption)}',
  ];
  return parts.isEmpty ? '' : '$kSolarImageTitlePrefix${parts.join(';')}';
}

/// Decodes `![alt](src "title")` into an image node with the alt/caption and
/// layout attributes. Runs before the stock image parser, which drops both.
class SolarImageMarkdownParser extends CustomMarkdownParser {
  const SolarImageMarkdownParser();

  @override
  List<Node> transform(
    md.Node element,
    List<CustomMarkdownParser> parsers, {
    MarkdownListType listType = MarkdownListType.unknown,
    int? startNumber,
  }) {
    if (element is! md.Element) return const [];
    md.Element? img;
    if (element.tag == 'img' && element.attributes['src'] != null) {
      img = element;
    } else {
      final children = element.children;
      if (children?.length == 1 && children!.first is md.Element) {
        final only = children.first as md.Element;
        if (only.tag == 'img') img = only;
      }
    }
    if (img == null) return const [];

    final src = img.attributes['src'] ?? '';
    if (src.isEmpty) return const [];
    final meta = parseSolarImageTitle(img.attributes['title']);
    final alt = (img.attributes['alt'] ?? '').trim();
    return [
      imageNode(
        url: src,
        align: meta.align,
        width: meta.width,
        height: meta.height,
        alt: alt.isEmpty ? null : alt,
        caption: meta.caption.isEmpty ? null : meta.caption,
      ),
    ];
  }
}

/// Encodes an image node back to `![alt](src "lkm:…")`.
class SolarImageNodeParser extends NodeParser {
  const SolarImageNodeParser();

  @override
  String get id => ImageBlockKeys.type;

  @override
  String transform(Node node, DocumentMarkdownEncoder? encoder) {
    final url = node.attributes[ImageBlockKeys.url] as String? ?? '';
    final alt = _escapeAlt(node.attributes[ImageBlockKeys.alt] as String? ?? '');
    final title = encodeSolarImageTitle(
      align: node.attributes[ImageBlockKeys.align] as String? ?? 'center',
      width: (node.attributes[ImageBlockKeys.width] as num?)?.toDouble(),
      height: (node.attributes[ImageBlockKeys.height] as num?)?.toDouble(),
      caption: node.attributes[ImageBlockKeys.caption] as String? ?? '',
    );
    return '![$alt]($url${title.isEmpty ? '' : ' "$title"'})';
  }

  /// Alt lives inside `[...]`; escape the characters that would end it early.
  String _escapeAlt(String alt) => alt
      .replaceAll('\\', '\\\\')
      .replaceAll('[', '\\[')
      .replaceAll(']', '\\]')
      .replaceAll('\n', ' ');
}

/// Hover menu for an image block: alignment plus alt/caption editing.
Widget buildSolarImageMenu(Node node, ImageBlockComponentWidgetState state) {
  if (!state.editorState.editable) return const SizedBox.shrink();
  final scheme = Theme.of(state.context).colorScheme;
  return Positioned(
    top: 8,
    right: 8,
    child: Material(
      elevation: 2,
      color: scheme.surfaceContainerHigh,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _alignButton(state, 'left', Icons.format_align_left),
          _alignButton(state, 'center', Icons.format_align_center),
          _alignButton(state, 'right', Icons.format_align_right),
          IconButton(
            iconSize: 18,
            visualDensity: VisualDensity.compact,
            tooltip: 'Alt text & caption',
            icon: const Icon(Icons.edit_note),
            onPressed: () => _editImageText(state),
          ),
        ],
      ),
    ),
  );
}

Widget _alignButton(
  ImageBlockComponentWidgetState state,
  String align,
  IconData icon,
) {
  return IconButton(
    iconSize: 18,
    visualDensity: VisualDensity.compact,
    tooltip: 'Align $align',
    icon: Icon(icon),
    onPressed: () => _updateImage(state, {ImageBlockKeys.align: align}),
  );
}

void _updateImage(
  ImageBlockComponentWidgetState state,
  Map<String, dynamic> attributes,
) {
  final editorState = state.editorState;
  editorState.apply(editorState.transaction..updateNode(state.node, attributes));
}

Future<void> _editImageText(ImageBlockComponentWidgetState state) async {
  final result = await showDialog<({String alt, String caption})>(
    context: state.context,
    builder: (context) => _SolarImageTextDialog(
      alt: state.node.attributes[ImageBlockKeys.alt] as String? ?? '',
      caption: state.node.attributes[ImageBlockKeys.caption] as String? ?? '',
    ),
  );
  if (result == null) return;
  _updateImage(state, {
    ImageBlockKeys.alt: result.alt,
    ImageBlockKeys.caption: result.caption,
  });
}

class _SolarImageTextDialog extends StatefulWidget {
  const _SolarImageTextDialog({required this.alt, required this.caption});

  final String alt;
  final String caption;

  @override
  State<_SolarImageTextDialog> createState() => _SolarImageTextDialogState();
}

class _SolarImageTextDialogState extends State<_SolarImageTextDialog> {
  late final _alt = TextEditingController(text: widget.alt);
  late final _caption = TextEditingController(text: widget.caption);

  @override
  void dispose() {
    _alt.dispose();
    _caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Image text'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _alt,
            decoration: const InputDecoration(
              labelText: 'Alt text',
              hintText: 'Describes the image for screen readers',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _caption,
            decoration: const InputDecoration(
              labelText: 'Caption',
              hintText: 'Shown under the image',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((
            alt: _alt.text.trim(),
            caption: _caption.text.trim(),
          )),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
