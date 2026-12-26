import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZWatermark`.
class ZWatermarkShowcase extends StatefulWidget {
  const ZWatermarkShowcase({super.key});

  static const Key actionButtonKey = Key('z_watermark_showcase_action');

  @override
  State<ZWatermarkShowcase> createState() => _ZWatermarkShowcaseState();
}

class _ZWatermarkShowcaseState extends State<ZWatermarkShowcase> {
  bool _multiLine = true;
  bool _tilted = true;
  double _opacity = 0.14;
  int _clicks = 0;

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    final lines = _multiLine
        ? <String>[
            s.pick('ZUI 企业内部资料', 'ZUI Confidential'),
            '2026-12-26',
          ]
        : <String>[s.pick('仅供内部查阅', 'Internal Only')];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('多行防截屏水印', 'Multi-line Watermark'),
          description: s.pick(
            '切换样式后仍可穿透点击下方卡片按钮',
            'Interactions pass straight through the watermark overlay',
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: ZSpacing.s2,
                runSpacing: ZSpacing.s2,
                children: [
                  ZFilterChip(
                    label: s.pick('多行', 'Multi-line'),
                    selected: _multiLine,
                    onTap: () => setState(() => _multiLine = !_multiLine),
                  ),
                  ZFilterChip(
                    label: s.pick('倾斜', 'Tilted'),
                    selected: _tilted,
                    onTap: () => setState(() => _tilted = !_tilted),
                  ),
                  for (final (labelZh, labelEn, value) in const [
                    ('淡', 'Light', 0.08),
                    ('中', 'Medium', 0.14),
                    ('浓', 'Strong', 0.24),
                  ])
                    ZFilterChip(
                      label: s.pick(labelZh, labelEn),
                      selected: _opacity == value,
                      onTap: () => setState(() => _opacity = value),
                    ),
                ],
              ),
              const SizedBox(height: ZSpacing.s3),
              ZWatermark(
                lines: lines,
                gapX: 48,
                gapY: 40,
                rotateDegrees: _tilted ? -22 : 0,
                opacity: _opacity,
                child: ZCard(
                  variant: ZCardVariant.outlined,
                  title: s.pick('差旅报销审批摘要', 'Expense Summary'),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.pick(
                          '本区域包含敏感费用信息，仅限授权审批人查阅。',
                          'Sensitive expense data for authorized reviewers.',
                        ),
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.body.copyWith(
                          color: t.textSecondary,
                        ),
                      ),
                      const SizedBox(height: ZSpacing.s4),
                      Row(
                        children: [
                          ZBaseButton(
                            key: ZWatermarkShowcase.actionButtonKey,
                            label: s.pick('可正常点击操作', 'Clickable Underneath'),
                            size: ZBaseButtonSize.sm,
                            onPressed: () {
                              setState(() => _clicks++);
                              showZToast(
                                context,
                                s.pick(
                                  '穿透点击成功（第 $_clicks 次）',
                                  'Pass-through tap #$_clicks',
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: ZSpacing.s3),
                          Flexible(
                            child: Text(
                              s.pick(
                                '已穿透点击 $_clicks 次',
                                'Tapped $_clicks times',
                              ),
                              textHeightBehavior:
                                  ZTextStyles.defaultTextHeightBehavior,
                              style: ZTextStyles.caption.copyWith(
                                color: t.textTertiary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
