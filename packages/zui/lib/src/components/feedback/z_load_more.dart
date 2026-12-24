import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 列表底部加载更多状态。
enum ZLoadMoreStatus { idle, loading, noMore, error }

/// 跨端通用列表底部加载状态条（1A 轻盈留白 + 2B 三端统一按压反馈）。
/// 支持空闲可点加载、加载中转圈、到底无更多（带两侧短线）与失败重试。
/// 仅引用组件层 tokens（`context.zTokens.loadMore`）。
class ZLoadMore extends StatelessWidget {
  const ZLoadMore({
    super.key,
    required this.status,
    this.idleText,
    this.loadingText,
    this.noMoreText,
    this.errorText,
    this.showDividerLines = true,
    this.onLoadMore,
    this.onRetry,
  });

  final ZLoadMoreStatus status;
  final String? idleText;
  final String? loadingText;
  final String? noMoreText;
  final String? errorText;
  final bool showDividerLines;
  final VoidCallback? onLoadMore;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.loadMore;
    final l10n = context.zL10n;

    final effectiveText = switch (status) {
      ZLoadMoreStatus.idle => idleText ?? l10n.loadMoreIdle,
      ZLoadMoreStatus.loading => loadingText ?? l10n.loadMoreLoading,
      ZLoadMoreStatus.noMore => noMoreText ?? l10n.loadMoreNoMore,
      ZLoadMoreStatus.error => errorText ?? l10n.loadMoreError,
    };

    final textColor = switch (status) {
      ZLoadMoreStatus.idle =>
        onLoadMore != null ? t.actionTextColor : t.textColor,
      ZLoadMoreStatus.loading => t.textColor,
      ZLoadMoreStatus.noMore => t.textColor,
      ZLoadMoreStatus.error => t.errorTextColor,
    };

    final dividerLine = SizedBox(
      width: t.dividerWidth,
      height: t.dividerHeight,
      child: ColoredBox(color: t.dividerColor),
    );

    final inner = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: t.paddingH,
        vertical: t.paddingV,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (status == ZLoadMoreStatus.noMore && showDividerLines) ...[
            dividerLine,
            SizedBox(width: t.gap),
          ],
          if (status == ZLoadMoreStatus.loading) ...[
            SizedBox(
              width: t.indicatorSize,
              height: t.indicatorSize,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: t.indicatorColor,
              ),
            ),
            SizedBox(width: t.gap),
          ],
          Flexible(
            child: Text(
              effectiveText,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.caption.copyWith(color: textColor),
            ),
          ),
          if (status == ZLoadMoreStatus.noMore && showDividerLines) ...[
            SizedBox(width: t.gap),
            dividerLine,
          ],
        ],
      ),
    );

    final VoidCallback? action = switch (status) {
      ZLoadMoreStatus.idle => onLoadMore,
      ZLoadMoreStatus.error => onRetry ?? onLoadMore,
      ZLoadMoreStatus.loading || ZLoadMoreStatus.noMore => null,
    };

    if (action == null) {
      return Semantics(
        liveRegion: status == ZLoadMoreStatus.loading,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: t.minHeight),
          child: Center(child: inner),
        ),
      );
    }

    return ZPressable(
      onTap: action,
      minHeight: t.minHeight,
      pressedColor: t.pressedBg,
      child: Center(child: inner),
    );
  }
}
