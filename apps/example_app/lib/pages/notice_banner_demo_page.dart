import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// NoticeBanner 通知横幅独立演示页。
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
            title: isZh ? '模式（单行截断 / 跑马灯）' : 'Single Line & Marquee',
            child: const Column(
              children: [
                ZNoticeBanner(
                  text: '这是一条较长的单行截断通知横幅提示文本，超出可用宽度时自动显示省略号。',
                  mode: ZNoticeBannerMode.singleLine,
                  tone: ZNoticeBannerTone.info,
                  isLink: true,
                  rounded: true,
                ),
                SizedBox(height: ZSpacing.s2),
                ZNoticeBanner(
                  text: '跑马灯公告：2026 年度商旅报销截止日期为 12 月 31 日 18:00，请及时提交待处理行程。',
                  mode: ZNoticeBannerMode.marquee,
                  tone: ZNoticeBannerTone.warning,
                  rounded: true,
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '可关闭与右侧操作' : 'Closable & Action',
            child: _showClosable
                ? ZNoticeBanner(
                    text: '可关闭通知横幅，右侧附带操作入口',
                    tone: ZNoticeBannerTone.warning,
                    actionText: '详情',
                    closable: true,
                    rounded: true,
                    onActionTap: () => showZToast(context, '查看公告详情'),
                    onClose: () => setState(() => _showClosable = false),
                  )
                : Align(
                    alignment: Alignment.centerLeft,
                    child: ZBaseButton(
                      label: isZh ? '恢复横幅' : 'Restore Banner',
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () => setState(() => _showClosable = true),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
