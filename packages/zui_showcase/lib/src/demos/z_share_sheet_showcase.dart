import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZShareSheet`.
class ZShareSheetShowcase extends StatefulWidget {
  const ZShareSheetShowcase({super.key});

  @override
  State<ZShareSheetShowcase> createState() => _ZShareSheetShowcaseState();
}

class _ZShareSheetShowcaseState extends State<ZShareSheetShowcase> {
  String _lastShared = '-';

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    final rows = <List<ZShareOption>>[
      [
        ZShareOption(
          id: 'im',
          label: s.pick('企业消息', 'Team Chat'),
          icon: const Icon(Icons.chat_bubble_outline_rounded),
          iconColor: t.primary,
          iconBackgroundColor: t.primarySoft,
        ),
        ZShareOption(
          id: 'mail',
          label: s.pick('邮件转发', 'Email'),
          icon: const Icon(Icons.mail_outline_rounded),
        ),
        ZShareOption(
          id: 'calendar',
          label: s.pick('添加日程', 'Calendar'),
          icon: const Icon(Icons.event_outlined),
        ),
        ZShareOption(
          id: 'more',
          label: s.pick('更多渠道', 'More'),
          icon: const Icon(Icons.more_horiz_rounded),
        ),
      ],
      [
        ZShareOption(
          id: 'copy',
          label: s.pick('复制链接', 'Copy Link'),
          description: s.pick('7天有效', '7d valid'),
          icon: const Icon(Icons.link_rounded),
        ),
        ZShareOption(
          id: 'pdf',
          label: s.pick('导出 PDF', 'Export PDF'),
          icon: const Icon(Icons.picture_as_pdf_outlined),
        ),
        ZShareOption(
          id: 'disabled',
          label: s.pick('暂不可用', 'Disabled'),
          icon: const Icon(Icons.block_rounded),
          disabled: true,
        ),
      ],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('单行与多行分享面板', 'Single & Multi-Row Share Sheet'),
          description: s.pick(
            '最近选择：$_lastShared',
            'Last selected: $_lastShared',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZBaseButton(
                  label: s.pick('弹出多行分享面板', 'Open Multi-Row Sheet'),
                  type: ZBaseButtonType.primary,
                  block: true,
                  onPressed: () async {
                    final selected = await showZShareSheet(
                      context: context,
                      title: s.pick('分享当前行程', 'Share Itinerary'),
                      subtitle: s.pick(
                        '请选择转发或导出渠道',
                        'Choose a channel or export option',
                      ),
                      rows: rows,
                    );
                    if (!mounted || selected == null) return;
                    setState(() => _lastShared = selected.label);
                  },
                ),
                const SizedBox(height: ZSpacing.s3),
                ClipRRect(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(ZRadius.lg),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: t.border, width: 0.5),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(ZRadius.lg),
                      ),
                    ),
                    child: ZShareSheet(
                      title: s.pick('内联预览', 'Inline Preview'),
                      showCancel: false,
                      options: rows.first,
                      onSelect: (option) =>
                          setState(() => _lastShared = option.label),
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
