import 'package:flutter/material.dart';
import 'package:network_foundation/network_foundation.dart' show ContentStyle;
import 'package:super_editor/super_editor.dart' as se;

import 'inline_media.dart';

/// Decorate a copy of the layout text. The editable document, IME offsets,
/// clipboard and Markdown serializer keep the original source characters.
class InlineStyles extends se.SingleColumnLayoutStylePhase {
  InlineStyles(this.colors, {required this.editable});

  final ColorScheme colors;
  final bool editable;
  static const _highlight = se.NamedAttribution('highlight');
  static const _spoiler = se.NamedAttribution('spoiler');
  static const _mention = se.NamedAttribution('mention');
  static const _sticker = se.NamedAttribution('sticker');
  static final _syntax = RegExp(
    r'(==[^=\n]+==)|(=![^!\n]+!=)|(:[a-z0-9_]+\+[a-z0-9_-]+:)|'
    r'(?<![A-Za-z0-9._%+\-/\[])@[A-Za-z0-9_./-]+',
  );

  @override
  se.SingleColumnLayoutViewModel style(
    se.Document document,
    se.SingleColumnLayoutViewModel viewModel,
  ) => se.SingleColumnLayoutViewModel(
    padding: viewModel.padding,
    componentViewModels: [
      for (final model in viewModel.componentViewModels)
        _decorate(document, model.copy()),
    ],
  );

  se.SingleColumnLayoutComponentViewModel _decorate(
    se.Document document,
    se.SingleColumnLayoutComponentViewModel model,
  ) {
    if (model is! se.TextComponentViewModel ||
        document
                .getNodeById(model.nodeId)
                ?.metadata[se.NodeMetadata.blockType] ==
            se.codeAttribution) {
      return model;
    }
    final source = model.text;
    se.AttributedText? decorated;
    final plain = source.toPlainText();
    final media = <int, MediaToken>{};
    for (final match in _syntax.allMatches(plain)) {
      final attributes = source.getAllAttributionsAt(match.start);
      if (attributes.contains(se.codeAttribution) ||
          attributes.whereType<se.LinkAttribution>().isNotEmpty) {
        continue;
      }
      final kind = match[1] != null
          ? _highlight
          : match[2] != null
          ? _spoiler
          : match[3] != null
          ? _sticker
          : _mention;
      if (kind == _mention || kind == _sticker) {
        media[match.start] = (
          source: match[0]!,
          standalone: plain.trim() == match[0],
        );
      }
      decorated ??= source.copy();
      decorated.addAttribution(kind, se.SpanRange(match.start, match.end - 1));
    }
    if (decorated == null) return model;
    if (media.isNotEmpty) {
      // AttributedText expects the text *without* placeholder characters,
      // but placeholder keys and attribution ranges use document offsets.
      final buffer = StringBuffer();
      for (var i = 0; i < plain.length; i++) {
        final token = media[i];
        if (token != null) {
          buffer.write(mediaTail(token.source));
          i += token.source.length - 1;
        } else if (!source.placeholders.containsKey(i)) {
          buffer.writeCharCode(plain.codeUnitAt(i));
        }
      }
      decorated = se.AttributedText(buffer.toString(), decorated.spans, {
        ...source.placeholders,
        ...media,
      });
      model.inlineWidgetBuilders = [
        buildMediaWidget,
        ...model.inlineWidgetBuilders,
      ];
    }
    model.text = decorated;
    final base = model.textStyleBuilder;
    final styles = ContentStyle(colors);
    model.textStyleBuilder = (attrs) {
      final style = base(attrs);
      if (attrs.contains(_highlight)) return styles.highlight(style);
      if (attrs.contains(_spoiler)) {
        return styles.spoiler(style, revealed: editable);
      }
      if (attrs.contains(_mention)) return styles.mention(style);
      if (attrs.contains(_sticker)) return styles.sticker(style);
      return style;
    };
    return model;
  }
}
