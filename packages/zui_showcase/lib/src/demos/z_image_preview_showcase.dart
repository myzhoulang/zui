import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZImagePreview`.
class ZImagePreviewShowcase extends StatefulWidget {
  const ZImagePreviewShowcase({super.key});

  @override
  State<ZImagePreviewShowcase> createState() => _ZImagePreviewShowcaseState();
}

class _ZImagePreviewShowcaseState extends State<ZImagePreviewShowcase> {
  int _lastIndex = 0;

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    final cards = <(String, String, Color)>[
      (
        s.pick('行程单凭证 #1', 'Itinerary Voucher #1'),
        s.pick('杭州东 → 北京南 · G12', 'Hangzhou E → Beijing S · G12'),
        t.primary,
      ),
      (
        s.pick('电子发票 #2', 'E-Invoice #2'),
        s.pick('金额 ¥538.00 · 已开具', 'Total ¥538.00 · Issued'),
        t.warning,
      ),
      (
        s.pick('报销审批单 #3', 'Approval Form #3'),
        s.pick('状态：已通过主管审批', 'Status: Manager Approved'),
        t.success,
      ),
    ];

    void openPreview(int initialIndex) {
      showZImagePreview(
        context: context,
        itemCount: cards.length,
        initialIndex: initialIndex,
        onPageChanged: (index) => setState(() => _lastIndex = index),
        footerBuilder: (_, index) => Padding(
          padding: const EdgeInsets.all(ZSpacing.s4),
          child: Text(
            '${cards[index].$1} · ${cards[index].$2}',
            textAlign: TextAlign.center,
            style: ZTextStyles.caption.copyWith(color: ZTokens.pureLight),
          ),
        ),
        itemBuilder: (_, index) {
          final (title, subtitle, accent) = cards[index];
          return Padding(
            padding: const EdgeInsets.all(ZSpacing.s6),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(ZRadius.lg),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.receipt_long_rounded, size: 48, color: accent),
                    const SizedBox(height: ZSpacing.s3),
                    Text(
                      title,
                      style: ZTextStyles.pageTitle.copyWith(
                        color: t.textPrimary,
                      ),
                    ),
                    const SizedBox(height: ZSpacing.s1),
                    Text(
                      subtitle,
                      style: ZTextStyles.body.copyWith(
                        color: t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('全屏缩放与多图画廊', 'Fullscreen Gallery'),
          description: s.pick(
            '最近预览第 ${_lastIndex + 1} 张，支持双击放大、左右滑动与 Esc 关闭',
            'Last viewed #${_lastIndex + 1}; double-tap to zoom, swipe or Esc.',
          ),
          child: ZShowcaseCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: ZSpacing.s2),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => openPreview(i),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: t.bgPage,
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(ZRadius.md),
                                ),
                                border: Border.all(
                                  color: t.border,
                                  width: 0.5,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.image_outlined,
                                    color: cards[i].$3,
                                  ),
                                  const SizedBox(height: ZSpacing.s1),
                                  Text(
                                    '#${i + 1}',
                                    style: ZTextStyles.caption.copyWith(
                                      color: t.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: ZSpacing.s3),
                ZBaseButton(
                  label: s.pick('打开全屏预览', 'Open Preview'),
                  type: ZBaseButtonType.primary,
                  block: true,
                  onPressed: () => openPreview(0),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
