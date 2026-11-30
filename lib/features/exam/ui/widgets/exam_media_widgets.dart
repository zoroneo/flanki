import 'dart:convert';

import 'package:material_ui/material_ui.dart' as m;
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/services/exam_media_helper.dart';
import '../../../../core/theme/app_tokens.dart';

/// Displays an exam image (Part 1 photo or Part 3/4/7 graphic) with local-first
/// cache lookup and tap-to-zoom modal.
class ExamMediaImage extends StatelessWidget {
  final String imageUrl;
  final double maxHeight;

  const ExamMediaImage({
    super.key,
    required this.imageUrl,
    this.maxHeight = 260,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAsset = ExamMediaHelper.isBundledAsset(imageUrl);
    final cached = isAsset ? null : ExamMediaHelper.resolveCachedFile(imageUrl);
    final Widget img = isAsset
        ? m.Image.asset(
            imageUrl.trim(),
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Image unavailable',
                style: theme.typography.xSmall.copyWith(
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ),
          )
        : cached != null
        ? m.Image.file(cached, fit: BoxFit.contain)
        : m.Image.network(
            ExamMediaHelper.resolvePublicUrl(imageUrl),
            fit: BoxFit.contain,
            loadingBuilder: (_, child, progress) => progress == null
                ? child
                : const SizedBox(
                    height: 120,
                    child: Center(child: CircularProgressIndicator()),
                  ),
            errorBuilder: (_, _, _) => Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Image unavailable',
                style: theme.typography.xSmall.copyWith(
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ),
          );

    return GestureDetector(
      onTap: () => _showZoomDialog(context, isAsset, cached != null),
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: theme.colorScheme.muted.withValues(alpha: 0.2),
          borderRadius: AppRadius.borderMd,
          border: Border.all(color: theme.colorScheme.border),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            img,
            Positioned(
              right: AppSpacing.xs,
              bottom: AppSpacing.xs,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: theme.colorScheme.background.withValues(alpha: 0.8),
                  borderRadius: AppRadius.borderSm,
                ),
                child: Icon(
                  LucideIcons.zoomIn,
                  size: AppIconSize.xs,
                  color: theme.colorScheme.foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showZoomDialog(BuildContext context, bool isAsset, bool useFile) {
    final cached = isAsset ? null : ExamMediaHelper.resolveCachedFile(imageUrl);
    m.showDialog<void>(
      context: context,
      builder: (ctx) => m.Dialog(
        insetPadding: const EdgeInsets.all(AppSpacing.md),
        child: m.InteractiveViewer(
          minScale: 0.8,
          maxScale: 4.0,
          child: isAsset
              ? m.Image.asset(imageUrl.trim(), fit: BoxFit.contain)
              : useFile && cached != null
              ? m.Image.file(cached, fit: BoxFit.contain)
              : m.Image.network(
                  ExamMediaHelper.resolvePublicUrl(imageUrl),
                  fit: BoxFit.contain,
                ),
        ),
      ),
    );
  }
}

/// Renders TOEIC Markdown/HTML passages and questions (tables, bold, headings,
/// lists, and inline `![Image](...)`) via [HtmlWidget].
class ExamRichText extends StatelessWidget {
  final String content;
  final TextStyle? style;

  const ExamRichText({super.key, required this.content, this.style});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final html = _markdownToHtml(content);
    final baseStyle = (style ?? theme.typography.small).copyWith(
      color: style?.color ?? theme.colorScheme.foreground,
      height: AppTypography.lineHeightNormal,
    );

    return HtmlWidget(
      html,
      textStyle: baseStyle,
      customWidgetBuilder: (element) {
        if (element.localName == 'img') {
          final src = element.attributes['src'] ?? '';
          if (src.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: ExamMediaImage(imageUrl: src, maxHeight: 220),
          );
        }
        return null;
      },
    );
  }

  static String _markdownToHtml(String md) {
    final lines = const LineSplitter().convert(md);
    final out = StringBuffer();
    var inTable = false;
    var tableHeaderDone = false;

    void closeTable() {
      if (inTable) {
        out.write('</tbody></table>');
        inTable = false;
        tableHeaderDone = false;
      }
    }

    for (final rawLine in lines) {
      final line = rawLine.trimRight();
      final trimmed = line.trim();

      if (trimmed.startsWith('|') && trimmed.endsWith('|')) {
        final cells = trimmed
            .substring(1, trimmed.length - 1)
            .split('|')
            .map((c) => c.trim())
            .toList();
        if (cells.every((c) => RegExp(r'^:?-{2,}:?$').hasMatch(c))) {
          continue;
        }
        if (!inTable) {
          out.write(
            '<table border="1" style="border-collapse:collapse;width:100%;margin:6px 0">',
          );
          inTable = true;
          tableHeaderDone = false;
        }
        if (!tableHeaderDone) {
          out.write('<thead><tr>');
          for (final c in cells) {
            out.write(
              '<th style="padding:4px 6px;text-align:left">${_inline(c)}</th>',
            );
          }
          out.write('</tr></thead><tbody>');
          tableHeaderDone = true;
        } else {
          out.write('<tr>');
          for (final c in cells) {
            out.write('<td style="padding:4px 6px">${_inline(c)}</td>');
          }
          out.write('</tr>');
        }
        continue;
      }

      closeTable();
      if (trimmed.isEmpty) {
        out.write('<br/>');
      } else if (trimmed.startsWith('### ')) {
        out.write('<p><strong>${_inline(trimmed.substring(4))}</strong></p>');
      } else if (trimmed.startsWith('## ')) {
        out.write('<p><strong>${_inline(trimmed.substring(3))}</strong></p>');
      } else if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        out.write(
          '<p style="margin:2px 0">• ${_inline(trimmed.substring(2))}</p>',
        );
      } else {
        out.write('<p style="margin:3px 0">${_inline(trimmed)}</p>');
      }
    }
    closeTable();
    return out.toString();
  }

  static String _inline(String text) {
    final escaped = const HtmlEscape(HtmlEscapeMode.element).convert(text);
    return escaped
        .replaceAllMapped(
          RegExp(r'!\[([^\]]*)\]\(([^)]+)\)'),
          (m) => '<img src="${m.group(2)}" alt="${m.group(1)}"/>',
        )
        .replaceAllMapped(
          RegExp(r'\*\*(.+?)\*\*'),
          (m) => '<strong>${m.group(1)}</strong>',
        )
        .replaceAllMapped(
          RegExp(r'\*(.+?)\*'),
          (m) => '<em>${m.group(1)}</em>',
        );
  }
}
