import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Tag 标签独立演示页（覆盖语义色、变体、尺寸形态、可关闭、动态增删、可勾选与长文案截断）。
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
  final List<String> _dynamicTags = ['差旅优选', '可开专票'];
  final TextEditingController _newTagCtrl = TextEditingController();
  bool _adding = false;

  static const _checkableOptions = ['高铁优先', '直飞航班', '含早酒店', '免费取消'];
  final Set<String> _checkedTags = {'高铁优先', '含早酒店'};

  @override
  void dispose() {
    _newTagCtrl.dispose();
    super.dispose();
  }

  void _confirmAddTag() {
    final text = _newTagCtrl.text.trim();
    if (text.isNotEmpty && !_dynamicTags.contains(text)) {
      setState(() {
        _dynamicTags.add(text);
        _newTagCtrl.clear();
        _adding = false;
      });
      showZToast(context, '已添加标签：$text');
    } else {
      setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Tag 标签' : 'Tag',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '语义色与浅底（Soft）' : 'Semantic Colors (Soft)',
            description: isZh
                ? '默认浅底风格，涵盖默认、主色、通过、待审批、超标与特惠 6 种语义色'
                : 'Default soft variant across all 6 ZTagColor semantic tokens',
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
            description: isZh
                ? '实心适合强状态强调，描边适合轻量级辅助标记'
                : 'Compare filled solid and bordered outlined variants',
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
            description: isZh
                ? '支持 sm / md / lg 三档高度及 rounded / pill / mark 三种圆角形状'
                : 'Three sizes and rounded, pill, or mark corner styles',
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
            description: isZh
                ? '启用 onTap 或 closable 时自动扩展为 ≥44×44 触控热区'
                : 'Tappable and closable tags automatically meet 44px touch targets',
            child: Wrap(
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
          ),
          DemoSection(
            title: isZh ? '动态新增与删除（Editable Tag Group）' : 'Editable Tag Group',
            description: isZh
                ? '参考 Ant Design 动态标签组，支持点击“+ 新增标签”录入自定义标签'
                : 'Add custom tags inline and remove them via the close icon',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ZSpacing.s3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: ZSpacing.s2,
                      runSpacing: ZSpacing.s2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (final tag in _dynamicTags)
                          ZTag(
                            label: tag,
                            color: ZTagColor.success,
                            variant: ZTagVariant.outlined,
                            closable: true,
                            onClose: () =>
                                setState(() => _dynamicTags.remove(tag)),
                          ),
                        if (!_adding)
                          ZTag(
                            label: '新增标签',
                            icon: const Icon(Icons.add),
                            variant: ZTagVariant.outlined,
                            onTap: () => setState(() => _adding = true),
                          ),
                      ],
                    ),
                    if (_adding) ...[
                      const SizedBox(height: ZSpacing.s3),
                      Row(
                        children: [
                          Expanded(
                            child: ZSearchBar(
                              controller: _newTagCtrl,
                              autofocus: true,
                              placeholder: '输入标签名称后回车',
                              shape: ZSearchBarShape.rounded,
                              onSubmitted: (_) => _confirmAddTag(),
                            ),
                          ),
                          const SizedBox(width: ZSpacing.s2),
                          ZBaseButton(
                            label: '添加',
                            size: ZBaseButtonSize.sm,
                            type: ZBaseButtonType.primary,
                            onPressed: _confirmAddTag,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '可勾选标签（Checkable Tag）' : 'Checkable Tags',
            description: isZh
                ? '点击切换 solid 主色选中态与 outlined 未选态，适合轻量偏好筛选'
                : 'Toggle between solid and outlined states for quick tag selection',
            child: Wrap(
              spacing: ZSpacing.s2,
              runSpacing: ZSpacing.s2,
              children: [
                for (final opt in _checkableOptions)
                  ZTag(
                    label: opt,
                    color: _checkedTags.contains(opt)
                        ? ZTagColor.primary
                        : ZTagColor.defaultColor,
                    variant: _checkedTags.contains(opt)
                        ? ZTagVariant.solid
                        : ZTagVariant.outlined,
                    shape: ZTagShape.pill,
                    onTap: () {
                      setState(() {
                        if (!_checkedTags.remove(opt)) {
                          _checkedTags.add(opt);
                        }
                      });
                    },
                  ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '长文案截断与最大宽度保护' : 'Long Copy Ellipsis',
            description: isZh
                ? '单行标签在有限宽度内自动省略号收尾，多行需显式设置 maxLines'
                : 'Single-line ellipsis prevents overflow on constrained cards',
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 180,
                  child: ZTag(
                    label: '企业年度框架协议特惠专享标签',
                    color: ZTagColor.price,
                    variant: ZTagVariant.soft,
                  ),
                ),
                SizedBox(height: ZSpacing.s2),
                SizedBox(
                  width: 180,
                  child: ZTag(
                    label: '设置 maxLines: 2 允许长标签换行展示完整说明',
                    color: ZTagColor.primary,
                    variant: ZTagVariant.outlined,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
