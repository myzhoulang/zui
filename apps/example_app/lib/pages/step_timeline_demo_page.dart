import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// StepTimeline 步骤时间轴独立演示页。
class StepTimelineDemoPage extends StatefulWidget {
  const StepTimelineDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<StepTimelineDemoPage> createState() => _StepTimelineDemoPageState();
}

class _StepTimelineDemoPageState extends State<StepTimelineDemoPage> {
  int _current = 1;

  static const _steps = <ZStepItem>[
    ZStepItem(
      title: '提交出差申请',
      subtitle: '员工张三 · 杭州东 → 北京南',
      time: '09:30',
    ),
    ZStepItem(
      title: '直属主管审批',
      subtitle: '当前正在等待部门主管确认',
      time: '10:05',
      trailing: ZTag(label: '处理中', color: ZTagColor.primary),
    ),
    ZStepItem(
      title: '自动预订出票',
      subtitle: '审批通过后自动出票',
    ),
    ZStepItem(
      title: '行程结束报销',
      subtitle: '自动归集电子发票',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'StepTimeline 步骤时间轴' : 'StepTimeline',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: ZSpacing.s2,
            children: [
              for (var i = 0; i < _steps.length; i++)
                ZFilterChip(
                  label: '节点 ${i + 1}',
                  selected: _current == i,
                  onTap: () => setState(() => _current = i),
                ),
            ],
          ),
          DemoSection(
            title: isZh ? '竖向时间轴（审批流）' : 'Vertical Timeline',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ZSpacing.s4),
                child: ZStepTimeline(
                  steps: _steps,
                  currentStep: _current,
                  onStepTap: (i) => showZToast(context, '点击了节点 ${i + 1}'),
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '横向步骤条（含异常态）' : 'Horizontal Steps',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.all(ZSpacing.s4),
                child: ZStepTimeline(
                  direction: ZStepTimelineDirection.horizontal,
                  currentStep: 2,
                  steps: [
                    ZStepItem(title: '下单', time: '09:30'),
                    ZStepItem(title: '审批', time: '09:42'),
                    ZStepItem(
                      title: '出票失败',
                      time: '09:45',
                      status: ZStepStatus.error,
                    ),
                    ZStepItem(title: '完成'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
