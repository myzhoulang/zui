import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Tag 标签独立演示页。
class TagDemoPage extends StatefulWidget {
  const TagDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<TagDemoPage> createState() => _TagDemoPageState();
}

class _TagDemoPageState extends State<TagDemoPage> {
  static const _colorLabels = <(ZTagColor, String)>[
    (ZTagColor.defaultColor, '默认'),
    (ZTagColor.primary, '主色'),
    (ZTagColor.success, '通过'),
    (ZTagColor.warning, '待审批'),
    (ZTagColor.danger, '超标'),
    (ZTagColor.price, '特惠'),
  ];

  final List<String> _closableTags = ['可退改', '含早餐', '协议价', '靠近地铁'];

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Tag 标签' : 'Tag',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '语义色与浅底（Soft）' : 'Semantic Colors (Soft)',
            child: Wrap(
              spacing: ZSpacing.s2,
              runSpacing: ZSpacing.s2,
              children: [
                for (final (color, label) in _colorLabels)
                  ZTag(label: label, color: color),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '实心与描边（Solid / Outlined）' : 'Solid & Outlined',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    for (final (color, label) in _colorLabels)
                      ZTag(
                        label: label,
                        color: color,
                        variant: ZTagVariant.solid,
                      ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s3),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    for (final (color, label) in _colorLabels)
                      ZTag(
                        label: label,
                        color: color,
                        variant: ZTagVariant.outlined,
                      ),
                  ],
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '尺寸与形态' : 'Sizes & Shapes',
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ZTag(
                      label: '小号 sm',
                      size: ZTagSize.sm,
                      color: ZTagColor.primary,
                    ),
                    ZTag(
                      label: '中号 md',
                      size: ZTagSize.md,
                      color: ZTagColor.primary,
                    ),
                    ZTag(
                      label: '大号 lg',
                      size: ZTagSize.lg,
                      color: ZTagColor.primary,
                    ),
                  ],
                ),
                SizedBox(height: ZSpacing.s3),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ZTag(
                      label: '圆角 rounded',
                      shape: ZTagShape.rounded,
                      color: ZTagColor.success,
                      icon: Icon(Icons.verified_outlined),
                    ),
                    ZTag(
                      label: '胶囊 pill',
                      shape: ZTagShape.pill,
                      color: ZTagColor.price,
                      variant: ZTagVariant.solid,
                    ),
                    ZTag(
                      label: '标记 mark',
                      shape: ZTagShape.mark,
                      color: ZTagColor.warning,
                      variant: ZTagVariant.solid,
                    ),
                  ],
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '可点击、可关闭与禁用' : 'Interactive, Closable & Disabled',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final label in _closableTags)
                      ZTag(
                        label: label,
                        color: ZTagColor.primary,
                        closable: true,
                        onTap: () => showZToast(context, '点击了标签：$label'),
                        onClose: () => setState(
                          () => _closableTags.remove(label),
                        ),
                      ),
                    if (_closableTags.isEmpty)
                      ZBaseButton(
                        label: isZh ? '重置标签' : 'Reset Tags',
                        size: ZBaseButtonSize.sm,
                        type: ZBaseButtonType.secondary,
                        onPressed: () => setState(() {
                          _closableTags.addAll(['可退改', '含早餐', '协议价', '靠近地铁']);
                        }),
                      ),
                    const ZTag(
                      label: '已禁用',
                      color: ZTagColor.danger,
                      disabled: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
