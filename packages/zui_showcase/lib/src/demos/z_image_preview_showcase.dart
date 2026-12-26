import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_sample_images.dart';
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

    final cards = <(String, String, ImageProvider)>[
      (
        s.pick('行程单凭证 #1', 'Itinerary Voucher #1'),
        s.pick('杭州东 → 北京南 · G12', 'Hangzhou E → Beijing S · G12'),
        MemoryImage(zSampleScenicBlueBytes),
      ),
      (
        s.pick('电子发票 #2', 'E-Invoice #2'),
        s.pick('金额 ¥538.00 · 已开具', 'Total ¥538.00 · Issued'),
        MemoryImage(zSampleScenicGreenBytes),
      ),
      (
        s.pick('报销审批单 #3', 'Approval Form #3'),
        s.pick('状态：已通过主管审批', 'Status: Manager Approved'),
        MemoryImage(zSampleScenicAmberBytes),
      ),
    ];

    void openPreview(int initialIndex) {
      showZImagePreview(
        context: context,
        images: [for (final card in cards) card.$3],
        initialIndex: initialIndex,
        onPageChanged: (index) => setState(() => _lastIndex = index),
        footerBuilder: (_, index) => Padding(
          padding: const EdgeInsets.all(ZSpacing.s4),
          child: Text(
            '${cards[index].$1} · ${cards[index].$2}',
            textAlign: TextAlign.center,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.caption.copyWith(color: ZTokens.pureLight),
          ),
        ),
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
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: ZSpacing.s2),
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 4 / 3,
                          child: ZImage(
                            image: cards[i].$3,
                            shape: ZImageShape.rounded,
                            semanticLabel: cards[i].$1,
                            onTap: () => openPreview(i),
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
