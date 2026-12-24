import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// StepTimeline 步骤时间轴独立演示页（覆盖竖向审批、横向步骤、多步滚动、异常态、插槽与点击交互）。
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
  int _horizontalStep = 1;
  int _tappableStep = 2;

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

  Widget _card(BuildContext context, Widget child) {
    final t = context.zTokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(ZSpacing.s4),
        child: child,
      ),
    );
  }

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
            runSpacing: ZSpacing.s2,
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
            description: isZh
                ? '点击上方节点标签实时推进或回退当前审批步骤'
                : 'Switch currentStep using the chips above',
            child: _card(
              context,
              ZStepTimeline(
                steps: _steps,
                currentStep: _current,
                onStepTap: (i) => showZToast(context, '点击了节点 ${i + 1}'),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '横向步骤条（3 步流程）' : 'Horizontal 3-Step Flow',
            description: isZh
                ? '通过底部按钮切换当前所处阶段，适用于下单与引导条'
                : 'Step forward and backward across a 3-step horizontal bar',
            child: _card(
              context,
              Column(
                children: [
                  ZStepTimeline(
                    direction: ZStepTimelineDirection.horizontal,
                    currentStep: _horizontalStep,
                    steps: const [
                      ZStepItem(title: '填写行程', time: '第 1 步'),
                      ZStepItem(title: '确认差标', time: '第 2 步'),
                      ZStepItem(title: '提交审批', time: '第 3 步'),
                    ],
                  ),
                  const SizedBox(height: ZSpacing.s4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ZBaseButton(
                        label: '上一步',
                        size: ZBaseButtonSize.sm,
                        variant: ZBaseButtonVariant.outlined,
                        disabled: _horizontalStep == 0,
                        onPressed: () => setState(() => _horizontalStep -= 1),
                      ),
                      const SizedBox(width: ZSpacing.s3),
                      ZBaseButton(
                        label: '下一步',
                        size: ZBaseButtonSize.sm,
                        color: ZBaseButtonColor.primary,
                        variant: ZBaseButtonVariant.solid,
                        disabled: _horizontalStep == 2,
                        onPressed: () => setState(() => _horizontalStep += 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '多步骤横向滚动（>4 步）' : 'Scrollable Horizontal Steps',
            description: isZh
                ? '节点超过 4 个时自动启用横向滚动，避免窄屏文字挤压'
                : 'Automatically enables horizontal scroll when steps exceed 4',
            child: _card(
              context,
              const ZStepTimeline(
                direction: ZStepTimelineDirection.horizontal,
                currentStep: 2,
                steps: [
                  ZStepItem(title: '新建', time: '09:00'),
                  ZStepItem(title: '主管审批', time: '09:15'),
                  ZStepItem(title: '财务复核', time: '09:30'),
                  ZStepItem(title: '行政出票'),
                  ZStepItem(title: '行程执行'),
                  ZStepItem(title: '报销归档'),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '异常/驳回节点覆盖' : 'Error Node Override',
            description: isZh
                ? '单节点显式传入 status: ZStepStatus.error 覆盖自动计算状态'
                : 'Override an individual step with ZStepStatus.error',
            child: _card(
              context,
              const ZStepTimeline(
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
          DemoSection(
            title: isZh ? '自定义图标与内容插槽' : 'Custom Icons & Content Slot',
            description: isZh
                ? '通过 icon、trailing 和 content 插入审批意见卡片与操作按钮'
                : 'Use icon, trailing, and content slots for rich approval notes',
            child: _card(
              context,
              ZStepTimeline(
                currentStep: 1,
                steps: [
                  const ZStepItem(
                    title: '已提交行程与预算',
                    time: '昨天 18:20',
                    icon: Icon(Icons.description_outlined),
                  ),
                  ZStepItem(
                    title: '财务复核超标理由',
                    subtitle: '请补充酒店超出差标的具体说明',
                    time: '今天 10:12',
                    trailing: const ZTag(
                      label: '待补充',
                      color: ZTagColor.warning,
                      size: ZTagSize.sm,
                    ),
                    content: DecoratedBox(
                      decoration: BoxDecoration(
                        color: t.bgPage,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(ZRadius.md),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(ZSpacing.s3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '审批意见：会展期间周边协议酒店已满房，请上传报价截图。',
                              textHeightBehavior:
                                  ZTextStyles.defaultTextHeightBehavior,
                              style: ZTextStyles.caption.copyWith(
                                color: t.textSecondary,
                              ),
                            ),
                            const SizedBox(height: ZSpacing.s2),
                            ZBaseButton(
                              label: '补充说明',
                              size: ZBaseButtonSize.sm,
                              color: ZBaseButtonColor.primary,
                              variant: ZBaseButtonVariant.outlined,
                              onPressed: () => showZToast(context, '打开补充说明表单'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const ZStepItem(
                    title: '通知行政出票',
                    subtitle: '预计 10 分钟内完成出票',
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '可点击节点切换查看' : 'Interactive Tappable Steps',
            description: isZh
                ? '点击任意节点直接切换高亮并弹出对应步骤提示'
                : 'Tap any step row to jump focus and show toast feedback',
            child: _card(
              context,
              ZStepTimeline(
                currentStep: _tappableStep,
                onStepTap: (index) {
                  setState(() => _tappableStep = index);
                  showZToast(context, '已定位至第 ${index + 1} 步');
                },
                steps: const [
                  ZStepItem(title: '杭州萧山机场 T4 値机', time: '06:50'),
                  ZStepItem(title: 'CA1712 登机', time: '07:40'),
                  ZStepItem(title: '北京首都机场 T3 到达', time: '10:05'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
