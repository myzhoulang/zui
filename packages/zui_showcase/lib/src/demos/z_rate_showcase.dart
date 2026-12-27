import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZRate`.
class ZRateShowcase extends StatefulWidget {
  const ZRateShowcase({super.key});

  @override
  State<ZRateShowcase> createState() => _ZRateShowcaseState();
}

class _ZRateShowcaseState extends State<ZRateShowcase> {
  double _full = 4;
  double _half = 3.5;
  double _heart = 3;
  double _feedbackScore = 4;
  double _clearableScore = 2;
  double _formScore = 0;
  final ZFormController _formController = ZFormController();

  (String, ZTagColor) _describeScore(double score, ZShowcaseStrings s) {
    if (score >= 5) return (s.pick('非常满意', 'Excellent'), ZTagColor.success);
    if (score >= 4) return (s.pick('满意', 'Good'), ZTagColor.primary);
    if (score >= 3) return (s.pick('一般', 'Fair'), ZTagColor.warning);
    if (score > 0) return (s.pick('待改进', 'Poor'), ZTagColor.danger);
    return (s.pick('未评分', 'Unrated'), ZTagColor.defaultColor);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final s = ZShowcaseStrings.of(context);
    final (descLabel, descColor) = _describeScore(_feedbackScore, s);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('全星与半星评分', 'Full & Half Star Rating'),
          description: s.pick(
            '支持点击、横向滑动、半星精确命中与键盘方向键步进',
            'Supports tap, drag scrub, half-star hit testing and arrow keys',
          ),
          child: ZFormGroup(
            children: [
              ZFormRow(
                label: s.pick('酒店卫生', 'Cleanliness'),
                trailing: ZRate(
                  value: _full,
                  onChanged: (v) => setState(() => _full = v),
                ),
              ),
              ZFormRow(
                label: s.pick('出行体验（半星）', 'Trip (Half)'),
                trailing: ZRate(
                  value: _half,
                  allowHalf: true,
                  onChanged: (v) => setState(() => _half = v),
                ),
              ),
              ZFormRow(
                label: s.pick('只读展示', 'Readonly'),
                showDivider: false,
                trailing: const ZRate(
                  value: 4.5,
                  allowHalf: true,
                  readonly: true,
                ),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('自定义图标、尺寸与间距', 'Custom Icon, Size & Gutter'),
          description: s.pick(
            '可替换为心形/点赞等任意 IconData 并调节视觉大小',
            'Swap icons and tune size and spacing freely',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZRate(
                  value: _heart,
                  icon: Icons.favorite_rounded,
                  voidIcon: Icons.favorite_border_rounded,
                  size: 32,
                  gutter: 8,
                  onChanged: (v) => setState(() => _heart = v),
                ),
                const SizedBox(height: ZSpacing.s2),
                Text(
                  s.pick(
                    '当前喜爱度：${_heart.round()} / 5',
                    'Favorites: ${_heart.round()} / 5',
                  ),
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(
                    color: t.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('评分文案与 ZTag 联动', 'Live Feedback Tag'),
          description: s.pick(
            '按分值动态映射评价文案与语义色标',
            'Map star values to localized sentiment tags',
          ),
          child: ZFormGroup(
            children: [
              ZFormRow(
                label: s.pick('服务评价', 'Service'),
                showDivider: false,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ZRate(
                      value: _feedbackScore,
                      onChanged: (v) => setState(() => _feedbackScore = v),
                    ),
                    const SizedBox(width: ZSpacing.s2),
                    ZTag(
                      label: descLabel,
                      color: descColor,
                      variant: ZTagVariant.soft,
                      size: ZTagSize.sm,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('支持再次点击清零', 'Allow Clear'),
          description: s.pick(
            '开启 allowClear 后再次点击当前星级可重置为 0',
            'Tap the active value again to reset back to 0',
          ),
          child: ZFormGroup(
            children: [
              ZFormRow(
                label: s.pick('司机准点率', 'Punctuality'),
                helperText: s.pick(
                  '当前：${_clearableScore.round()} 星',
                  'Score: ${_clearableScore.round()}',
                ),
                showDivider: false,
                trailing: ZRate(
                  value: _clearableScore,
                  allowClear: true,
                  onChanged: (v) => setState(() => _clearableScore = v),
                ),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('紧凑只读卡片与禁用态', 'Compact List & Disabled'),
          description: s.pick(
            '适合列表卡片内嵌展示（size: 16）与冻结不可编辑态',
            'Compact readonly rating badges and disabled state',
          ),
          child: ZFormGroup(
            children: [
              ZFormRow(
                label: s.pick('西湖商务酒店', 'West Lake Hotel'),
                helperText: s.pick('4.8 分 · 1,286 条点评', '4.8 · 1,286 reviews'),
                trailing: const ZRate(
                  value: 4.5,
                  allowHalf: true,
                  readonly: true,
                  size: 16,
                  gutter: 2,
                ),
              ),
              ZFormRow(
                label: s.pick('已过期评价（禁用）', 'Expired (disabled)'),
                showDivider: false,
                trailing: const ZRate(value: 3, disabled: true, size: 20),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('与 ZForm 满意度表单联动', 'ZForm Evaluation Submit'),
          description: s.pick(
            '提交前校验必填评分，配合 ZFormRow 备注输入',
            'Required rating check paired with ZFormRow feedback input',
          ),
          child: ZForm(
            controller: _formController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZFormGroup(
                  children: [
                    ZFormRow(
                      label: s.pick('综合满意度', 'Overall'),
                      required: true,
                      trailing: ZRate(
                        name: 'trip_rating',
                        value: _formScore,
                        validator: (v) => (v ?? 0) <= 0
                            ? s.pick('请先点亮星级评分', 'Please select a rating')
                            : null,
                        onChanged: (v) => setState(() => _formScore = v),
                      ),
                    ),
                    ZFormRow(
                      label: s.pick('改进建议', 'Comments'),
                      placeholder: s.pick('可选填本次出行反馈', 'Optional feedback'),
                      layout: ZFormRowLayout.vertical,
                      showDivider: false,
                    ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s3),
                ZBaseButton(
                  label: s.pick('提交评价', 'Submit Review'),
                  onPressed: () {
                    if (_formController.validate()) {
                      showZToast(
                        context,
                        s.pick(
                          '感谢您的 ${_formScore.round()} 星评价',
                          'Thanks for ${_formScore.round()} stars!',
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
