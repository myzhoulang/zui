import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZBackTop`.
class ZBackTopShowcase extends StatefulWidget {
  const ZBackTopShowcase({super.key});

  @override
  State<ZBackTopShowcase> createState() => _ZBackTopShowcaseState();
}

class _ZBackTopShowcaseState extends State<ZBackTopShowcase> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('滚动阈值浮现与回到顶部', 'Scroll Threshold & Back Top'),
          description: s.pick(
            '向下滚动列表超过 120px 后右下角出现返回顶部按钮',
            'Scroll past 120px to reveal the BackTop button.',
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: ZBaseButton(
                  label: s.pick('一键滚到底部', 'Jump to Bottom'),
                  size: ZBaseButtonSize.sm,
                  type: ZBaseButtonType.secondary,
                  onPressed: () {
                    if (!_scrollController.hasClients) return;
                    _scrollController.animateTo(
                      _scrollController.position.maxScrollExtent,
                      duration: ZMotion.resolve(context, ZMotion.normal),
                      curve: Curves.easeOutCubic,
                    );
                  },
                ),
              ),
              const SizedBox(height: ZSpacing.s3),
              ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.surface,
                    border: Border.all(color: t.border, width: 0.5),
                    borderRadius: const BorderRadius.all(
                      Radius.circular(ZRadius.lg),
                    ),
                  ),
                  child: SizedBox(
                    height: 320,
                    child: Stack(
                      children: [
                        ListView.builder(
                          controller: _scrollController,
                          itemCount: 24,
                          itemBuilder: (_, index) => ZListTile(
                            title: s.pick(
                              '历史行程记录 #${index + 1}',
                              'Trip Record #${index + 1}',
                            ),
                            subtitle:
                                '2026-12-${(index % 28 + 1).toString().padLeft(2, '0')}',
                            showDivider: index < 23,
                          ),
                        ),
                        ZBackTop(
                          controller: _scrollController,
                          visibilityOffset: 120,
                          bottom: ZSpacing.s4,
                          label: s.pick('顶部', 'Top'),
                        ),
                      ],
                    ),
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
