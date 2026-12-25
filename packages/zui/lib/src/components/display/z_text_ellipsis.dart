import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';

/// 多行文本折叠原语：直连冻结 [ZTokens]，支持受控/非受控展开收起与大字号精确截断。
class ZTextEllipsis extends StatefulWidget {
  const ZTextEllipsis({
    super.key,
    required this.text,
    this.rows = 3,
    this.expandText,
    this.collapseText,
    this.expanded,
    this.onExpandedChanged,
    this.style,
    this.maxExpandedLines,
    this.semanticLabel,
  }) : assert(rows >= 1, 'rows must be at least 1');

  final String text;
  final int rows;
  final String? expandText;
  final String? collapseText;

  /// 受控展开状态；为 `null` 时由组件内部维护。
  final bool? expanded;
  final ValueChanged<bool>? onExpandedChanged;
  final TextStyle? style;
  final int? maxExpandedLines;
  final String? semanticLabel;

  @override
  State<ZTextEllipsis> createState() => _ZTextEllipsisState();
}

class _ZTextEllipsisState extends State<ZTextEllipsis> {
  bool _internalExpanded = false;

  bool get _isExpanded => widget.expanded ?? _internalExpanded;

  void _handleToggle() {
    final next = !_isExpanded;
    if (widget.expanded == null) {
      setState(() => _internalExpanded = next);
    }
    widget.onExpandedChanged?.call(next);
  }

  Color _readableActionColor(ZTokens t) {
    final isDark = t.brightness == Brightness.dark;
    final lum = t.primary.computeLuminance();
    if (!isDark && lum > 0.45) {
      return Color.lerp(t.primary, t.textPrimary, 0.55)!;
    }
    if (isDark && lum < 0.12) {
      return Color.lerp(t.primary, t.textPrimary, 0.55)!;
    }
    return t.primary;
  }

  String _truncateToFit({
    required String fullText,
    required String ellipsis,
    required Size actionSize,
    required double actionBaseline,
    required TextStyle baseStyle,
    required TextDirection direction,
    required TextScaler textScaler,
    required double maxWidth,
    required int maxLines,
  }) {
    final painter = TextPainter(
      textDirection: direction,
      textScaler: textScaler,
      maxLines: maxLines,
      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
    );
    final dimensions = <PlaceholderDimensions>[
      PlaceholderDimensions(
        size: actionSize,
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        baselineOffset: actionBaseline,
      ),
    ];

    int low = 0;
    int high = fullText.length;
    int best = 0;

    while (low <= high) {
      final mid = (low + high) >> 1;
      final candidate = fullText.substring(0, mid).trimRight();
      painter.text = TextSpan(
        children: [
          TextSpan(text: '$candidate$ellipsis', style: baseStyle),
          const WidgetSpan(child: SizedBox.shrink()),
        ],
      );
      painter.setPlaceholderDimensions(dimensions);
      painter.layout(maxWidth: maxWidth);
      if (!painter.didExceedMaxLines) {
        best = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }

    return fullText.substring(0, best).trimRight();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final l10n = context.zL10n;
    final direction = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final baseStyle =
        widget.style ?? ZTextStyles.body.copyWith(color: t.textPrimary);
    final actionStyle = baseStyle.copyWith(
      color: _readableActionColor(t),
      fontWeight: FontWeight.w500,
    );
    final expandLabel = widget.expandText ?? l10n.textEllipsisExpand;
    final collapseLabel = widget.collapseText ?? l10n.textEllipsisCollapse;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;

        final measurePainter = TextPainter(
          text: TextSpan(text: widget.text, style: baseStyle),
          textDirection: direction,
          textScaler: textScaler,
          maxLines: widget.rows,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
        )..layout(maxWidth: maxWidth);

        final overflows = measurePainter.didExceedMaxLines;
        if (!overflows) {
          return Semantics(
            label: widget.semanticLabel,
            child: Text(
              widget.text,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: baseStyle,
            ),
          );
        }

        if (_isExpanded) {
          return Semantics(
            label: widget.semanticLabel,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: widget.text, style: baseStyle),
                  TextSpan(text: ' ', style: baseStyle),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: Semantics(
                      button: true,
                      label: collapseLabel,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _handleToggle,
                        child: Text(
                          collapseLabel,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: actionStyle,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              maxLines: widget.maxExpandedLines,
              overflow: widget.maxExpandedLines != null
                  ? TextOverflow.ellipsis
                  : TextOverflow.clip,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            ),
          );
        }

        final actionPainter = TextPainter(
          text: TextSpan(text: expandLabel, style: actionStyle),
          textDirection: direction,
          textScaler: textScaler,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
        )..layout();

        final truncated = _truncateToFit(
          fullText: widget.text,
          ellipsis: '… ',
          actionSize: Size(actionPainter.width + 2, actionPainter.height),
          actionBaseline: actionPainter.computeDistanceToActualBaseline(
            TextBaseline.alphabetic,
          ),
          baseStyle: baseStyle,
          direction: direction,
          textScaler: textScaler,
          maxWidth: (maxWidth - 2).clamp(0.0, maxWidth),
          maxLines: widget.rows,
        );

        return Semantics(
          label: widget.semanticLabel,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$truncated… ', style: baseStyle),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: Semantics(
                    button: true,
                    label: expandLabel,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _handleToggle,
                      child: Text(
                        expandLabel,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: actionStyle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          ),
        );
      },
    );
  }
}
