import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// NoticeBanner 通知横幅独立演示页（覆盖 5 语义色调、单行/多行/跑马灯、通栏与圆角、关闭跳转与图标定制）。
class NoticeBannerDemoPage extends StatefulWidget {
  const NoticeBannerDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<NoticeBannerDemoPage> createState() => _NoticeBannerDemoPageState();
}

class _NoticeBannerDemoPageState extends State<NoticeBannerDemoPage> {
  bool _showClosable = true;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'NoticeBanner 通知横幅' : 'NoticeBanner',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '语义色调（5 Tones）' : 'Semantic Tones',
            description: isZh
                ? '覆盖 warning、info、danger、success 与 neutral 五种标准语义色'
                : 'Five semantic tones matching ZTokens palette',
            child: const Column(
              children: [
                ZNoticeBanner(
                  text: '预警：受恶劣天气影响，部分航班与高铁可能延误。',
                  tone: ZNoticeBannerTone.warning,
                  rounded: true,
                ),
                SizedBox(height: ZSpacing.s2),
                ZNoticeBanner(
                  text: '提示：已自动匹配企业差旅协议价，免审批预订。',
                  tone: ZNoticeBannerTone.info,
                  rounded: true,
                ),
                SizedBox(height: ZSpacing.s2),
                ZNoticeBanner(
                  text: '异常：当前行程超出差标上限，请补充说明。',
                  tone: ZNoticeBannerTone.danger,
                  rounded: true,
                ),
                SizedBox(height: ZSpacing.s2),
                ZNoticeBanner(
                  text: '成功：报销凭证已同步至企业财务系统。',
                  tone: ZNoticeBannerTone.success,
                  rounded: true,
                ),
                SizedBox(height: ZSpacing.s2),
                ZNoticeBanner(
                  text: '公告：系统将于周日凌晨 02:00 进行例行维护。',
                  tone: ZNoticeBannerTone.neutral,
                  rounded: true,
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '单行省略 vs 多行自适应换行' : 'Single Line vs Wrapped',
            description: isZh
                ? '默认 wrapped 自动换行避免截断关键规则；空间受限时切换 singleLine'
                : 'Compare default wrapping mode against single-line ellipsis',
            child: const Column(
              children: [
                ZNoticeBanner(
                  text: '默认多行换行：当公告内容包含重要差标上限与报销截止说明时，建议保持完整显示避免遗漏关键信息。',
                  mode: ZNoticeBannerMode.wrapped,
                  tone: ZNoticeBannerTone.warning,
                  rounded: true,
                ),
                SizedBox(height: ZSpacing.s2),
                ZNoticeBanner(
                  text: '这是一条较长的单行截断通知横幅提示文本，超出可用宽度时自动显示省略号。',
                  mode: ZNoticeBannerMode.singleLine,
                  tone: ZNoticeBannerTone.info,
                  isLink: true,
                  rounded: true,
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '跑马灯滚动播报（Marquee）' : 'Marquee Scrolling',
            description: isZh
                ? '适合页头单行滚动展示时效性公告或航变提示'
                : 'Continuous horizontal scroll for compact announcement bars',
            child: const ZNoticeBanner(
              text: '跑马灯公告：2026 年度商旅报销截止日期为 12 月 31 日 18:00，请及时提交待处理行程。',
              mode: ZNoticeBannerMode.marquee,
              tone: ZNoticeBannerTone.warning,
              rounded: true,
            ),
          ),
          DemoSection(
            title: isZh ? '通栏模式 vs 圆角卡片模式' : 'Full-Bleed vs Rounded',
            description: isZh
                ? 'rounded: false 适用于页面顶栏下方通栏贴边公告'
                : 'Use full-bleed banners beneath app bars and rounded inside cards',
            child: const Column(
              children: [
                ZNoticeBanner(
                  text: '通栏贴边横幅（rounded: false）',
                  tone: ZNoticeBannerTone.info,
                  rounded: false,
                ),
                SizedBox(height: ZSpacing.s2),
                ZNoticeBanner(
                  text: '圆角卡片横幅（rounded: true）',
                  tone: ZNoticeBannerTone.info,
                  rounded: true,
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '可关闭与整条跳转（isLink）' : 'Closable & Linkable',
            description: isZh
                ? '点击右侧关闭按钮收起横幅，下方提供一键恢复按钮'
                : 'Dismiss with closable or make the entire banner tappable',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_showClosable)
                  ZNoticeBanner(
                    text: '可关闭通知横幅，右侧附带操作入口',
                    tone: ZNoticeBannerTone.warning,
                    actionText: '详情',
                    closable: true,
                    rounded: true,
                    onActionTap: () => showZToast(context, '查看公告详情'),
                    onClose: () => setState(() => _showClosable = false),
                  )
                else
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ZBaseButton(
                      label: isZh ? '恢复横幅' : 'Restore Banner',
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () => setState(() => _showClosable = true),
                    ),
                  ),
                const SizedBox(height: ZSpacing.s2),
                ZNoticeBanner(
                  text: '点击整条横幅跳转查看最新差旅报销标准',
                  tone: ZNoticeBannerTone.success,
                  isLink: true,
                  rounded: true,
                  onTap: () => showZToast(context, '跳转差标文档'),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '右侧操作文字与图标定制' : 'Action Text & Icon Customization',
            description: isZh
                ? '支持传入自定义 icon 或通过 showIcon: false 隐藏左侧图标'
                : 'Customize the leading icon or hide it completely',
            child: Column(
              children: [
                ZNoticeBanner(
                  text: '航班 CZ3582 预计延误 35 分钟',
                  tone: ZNoticeBannerTone.danger,
                  icon: const Icon(Icons.flight_takeoff_rounded),
                  actionText: '改签',
                  rounded: true,
                  onActionTap: () => showZToast(context, '进入改签流程'),
                ),
                const SizedBox(height: ZSpacing.s2),
                const ZNoticeBanner(
                  text: '无图标极简通知提示，适合嵌入紧凑表单底部',
                  tone: ZNoticeBannerTone.neutral,
                  showIcon: false,
                  rounded: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
