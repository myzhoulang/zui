import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZPopover`.
class ZPopoverShowcase extends StatefulWidget {
  const ZPopoverShowcase({super.key});

  @override
  State<ZPopoverShowcase> createState() => _ZPopoverShowcaseState();
}

class _ZPopoverShowcaseState extends State<ZPopoverShowcase> {
  String _lastAction = '-';

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('浅色与深色气泡菜单', 'Light & Dark Popover'),
          description: s.pick(
            '最近选择：$_lastAction',
            'Last action: $_lastAction',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              children: [
                ZPopover(
                  theme: ZPopoverTheme.light,
                  placement: ZOverlayPlacement.bottomStart,
                  actions: [
                    ZPopoverAction(
                      text: s.pick('分享行程', 'Share Trip'),
                      icon: const Icon(Icons.share_outlined),
                      onTap: () => setState(
                        () => _lastAction = s.pick('分享行程', 'Share Trip'),
                      ),
                    ),
                    ZPopoverAction(
                      text: s.pick('导出凭证', 'Export Receipt'),
                      icon: const Icon(Icons.receipt_long_outlined),
                      onTap: () => setState(
                        () => _lastAction = s.pick('导出凭证', 'Export Receipt'),
                      ),
                    ),
                    ZPopoverAction(
                      text: s.pick('暂不可用', 'Unavailable'),
                      icon: const Icon(Icons.block_rounded),
                      disabled: true,
                    ),
                  ],
                  child: IgnorePointer(
                    child: ZBaseButton(
                      label: s.pick('浅色气泡', 'Light'),
                      type: ZBaseButtonType.secondary,
                      onPressed: () {},
                    ),
                  ),
                ),
                ZPopover(
                  theme: ZPopoverTheme.dark,
                  placement: ZOverlayPlacement.bottomEnd,
                  actions: [
                    ZPopoverAction(
                      text: s.pick('复制单号', 'Copy ID'),
                      icon: const Icon(Icons.copy_rounded),
                      onTap: () => setState(
                        () => _lastAction = s.pick('复制单号', 'Copy ID'),
                      ),
                    ),
                    ZPopoverAction(
                      text: s.pick('联系客服', 'Support'),
                      icon: const Icon(Icons.support_agent_outlined),
                      onTap: () => setState(
                        () => _lastAction = s.pick('联系客服', 'Support'),
                      ),
                    ),
                  ],
                  child: IgnorePointer(
                    child: ZBaseButton(
                      label: s.pick('深色气泡', 'Dark'),
                      type: ZBaseButtonType.primary,
                      onPressed: () {},
                    ),
                  ),
                ),
                ZPopover(
                  placement: ZOverlayPlacement.top,
                  contentBuilder: (popoverContext, close) => Padding(
                    padding: const EdgeInsets.all(ZSpacing.s3),
                    child: SizedBox(
                      width: 190,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.pick('自定义内容插槽', 'Custom Content Slot'),
                            style: ZTextStyles.body.copyWith(
                              color: t.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: ZSpacing.s1),
                          Text(
                            s.pick(
                              '支持任意 Widget 与显式关闭回调',
                              'Embed any widget with explicit close.',
                            ),
                            style: ZTextStyles.caption.copyWith(
                              color: t.textSecondary,
                            ),
                          ),
                          const SizedBox(height: ZSpacing.s2),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ZBaseButton(
                              label: s.pick('知道了', 'Got it'),
                              size: ZBaseButtonSize.sm,
                              onPressed: close,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  child: IgnorePointer(
                    child: ZBaseButton(
                      label: s.pick('自定义气泡', 'Custom Slot'),
                      type: ZBaseButtonType.defaultType,
                      onPressed: () {},
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
