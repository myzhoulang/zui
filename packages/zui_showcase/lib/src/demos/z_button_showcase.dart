import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZBaseButton` and `ZBaseButtonGroup`.
///
/// Every interactive button updates a visible localized feedback banner and
/// optionally emits a toast so no button is left unresponsive.
class ZButtonShowcase extends StatefulWidget {
  const ZButtonShowcase({
    super.key,
    this.asyncDuration = const Duration(seconds: 2),
    this.showToastOnTap = true,
  });

  final Duration asyncDuration;
  final bool showToastOnTap;

  static const Key feedbackBannerKey = Key('z_button_showcase_feedback');
  static const Key circleAddButtonKey = Key('z_button_showcase_circle_add');
  static const Key iconOnlyAddButtonKey = Key('z_button_showcase_icon_add');

  @override
  State<ZButtonShowcase> createState() => _ZButtonShowcaseState();
}

class _ZButtonShowcaseState extends State<ZButtonShowcase> {
  bool _asyncLoading = false;
  Timer? _loadingTimer;
  String? _lastTappedLabel;
  int _tapCount = 0;

  @override
  void dispose() {
    _loadingTimer?.cancel();
    super.dispose();
  }

  void _handleTap(BuildContext context, String label) {
    final s = ZShowcaseStrings.of(context);
    setState(() {
      _lastTappedLabel = label;
      _tapCount += 1;
    });
    if (widget.showToastOnTap) {
      showZToast(context, s.tappedToast(label));
    }
  }

  void _triggerAsyncLoading(BuildContext context, String label) {
    _handleTap(context, label);
    setState(() => _asyncLoading = true);
    _loadingTimer?.cancel();
    _loadingTimer = Timer(widget.asyncDuration, () {
      if (mounted) {
        setState(() => _asyncLoading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final s = ZShowcaseStrings.of(context);

    final primaryLabel = s.pick('主要按钮', 'Primary');
    final successLabel = s.pick('成功按钮', 'Success');
    final defaultLabel = s.pick('默认按钮', 'Default');
    final darkSolidLabel = s.pick('深色实底', 'Dark Solid');
    final dangerLabel = s.pick('危险按钮', 'Danger');
    final warningLabel = s.pick('警告按钮', 'Warning');

    final outlinedPrimaryLabel = s.pick('朴素主色', 'Outlined Primary');
    final outlinedSuccessLabel = s.pick('朴素成功', 'Outlined Success');
    final filledPrimaryLabel = s.pick('浅底主色', 'Filled Primary');
    final dashedLabel = s.pick('虚线按钮', 'Dashed');
    final textLabel = s.pick('文本按钮', 'Text');
    final linkLabel = s.pick('链接按钮', 'Link');

    final primaryGradientLabel = s.pick('主题渐变', 'Primary Gradient');
    final dangerGradientLabel = s.pick('危险渐变', 'Danger Gradient');
    final warningGradientLabel = s.pick('警告渐变', 'Warning Gradient');

    final asyncButtonLabel = _asyncLoading
        ? s.pick('提交中...', 'Submitting...')
        : s.pick('点击延迟加载', 'Delayed Loading');

    final squareLabel = s.pick('方形按钮', 'Square');
    final roundLabel = s.pick('圆形按钮', 'Round');
    final circleIconFeedback = s.pick('圆形图标按钮', 'Circle Icon');

    final iconOnlyFeedback = s.pick('纯图标按钮', 'Icon Only');
    final iconWithTextLabel = s.pick('按钮', 'Button');
    final nextStepLabel = s.pick('下一步', 'Next');

    final largeBlockLabel = s.pick('大号按钮（通栏）', 'Large (Block)');
    final mediumLabel = s.pick('普通按钮', 'Medium');
    final smallLabel = s.pick('小型按钮', 'Small');

    final defaultGhostLabel = s.pick('默认幽灵', 'Default Ghost');
    final primaryGhostLabel = s.pick('主色幽灵', 'Primary Ghost');
    final dangerGhostLabel = s.pick('危险幽灵', 'Danger Ghost');

    final prevPageLabel = s.pick('上一页', 'Prev');
    final currentPageLabel = s.pick('当前页', 'Current');
    final nextPageLabel = s.pick('下一页', 'Next');
    final cancelLabel = s.pick('取消', 'Cancel');
    final confirmLabel = s.pick('确认', 'Confirm');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseCard(
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpacing.s4,
            vertical: ZSpacing.s3,
          ),
          child: Row(
            children: [
              Icon(
                Icons.touch_app_outlined,
                size: 18,
                color: t.primary,
              ),
              const SizedBox(width: ZSpacing.s2),
              Expanded(
                child: Text(
                  _lastTappedLabel == null
                      ? s.tapAnyButtonHint
                      : s.lastTappedBanner(_lastTappedLabel!, _tapCount),
                  key: ZButtonShowcase.feedbackBannerKey,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(color: t.textSecondary),
                ),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('按钮类型', 'Types'),
          child: Wrap(
            spacing: ZSpacing.s3,
            runSpacing: ZSpacing.s3,
            children: [
              ZBaseButton(
                label: primaryLabel,
                type: ZBaseButtonType.primary,
                onPressed: () => _handleTap(context, primaryLabel),
              ),
              ZBaseButton(
                label: successLabel,
                color: ZBaseButtonColor.success,
                variant: ZBaseButtonVariant.solid,
                onPressed: () => _handleTap(context, successLabel),
              ),
              ZBaseButton(
                label: defaultLabel,
                type: ZBaseButtonType.defaultType,
                onPressed: () => _handleTap(context, defaultLabel),
              ),
              ZBaseButton(
                label: darkSolidLabel,
                color: ZBaseButtonColor.defaultColor,
                variant: ZBaseButtonVariant.solid,
                onPressed: () => _handleTap(context, darkSolidLabel),
              ),
              ZBaseButton(
                label: dangerLabel,
                color: ZBaseButtonColor.danger,
                variant: ZBaseButtonVariant.solid,
                onPressed: () => _handleTap(context, dangerLabel),
              ),
              ZBaseButton(
                label: warningLabel,
                color: ZBaseButtonColor.warning,
                variant: ZBaseButtonVariant.solid,
                onPressed: () => _handleTap(context, warningLabel),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('朴素与填充按钮', 'Outlined & Filled'),
          child: Wrap(
            spacing: ZSpacing.s3,
            runSpacing: ZSpacing.s3,
            children: [
              ZBaseButton(
                label: outlinedPrimaryLabel,
                color: ZBaseButtonColor.primary,
                variant: ZBaseButtonVariant.outlined,
                onPressed: () => _handleTap(context, outlinedPrimaryLabel),
              ),
              ZBaseButton(
                label: outlinedSuccessLabel,
                color: ZBaseButtonColor.success,
                variant: ZBaseButtonVariant.outlined,
                onPressed: () => _handleTap(context, outlinedSuccessLabel),
              ),
              ZBaseButton(
                label: filledPrimaryLabel,
                color: ZBaseButtonColor.primary,
                variant: ZBaseButtonVariant.filled,
                onPressed: () => _handleTap(context, filledPrimaryLabel),
              ),
              ZBaseButton(
                label: dashedLabel,
                type: ZBaseButtonType.dashed,
                onPressed: () => _handleTap(context, dashedLabel),
              ),
              ZBaseButton(
                label: textLabel,
                type: ZBaseButtonType.text,
                onPressed: () => _handleTap(context, textLabel),
              ),
              ZBaseButton(
                label: linkLabel,
                type: ZBaseButtonType.link,
                onPressed: () => _handleTap(context, linkLabel),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('渐变按钮', 'Gradients'),
          child: Wrap(
            spacing: ZSpacing.s3,
            runSpacing: ZSpacing.s3,
            children: [
              ZBaseButton(
                label: primaryGradientLabel,
                variant: ZBaseButtonVariant.gradient,
                onPressed: () => _handleTap(context, primaryGradientLabel),
              ),
              ZBaseButton(
                label: dangerGradientLabel,
                color: ZBaseButtonColor.danger,
                variant: ZBaseButtonVariant.gradient,
                onPressed: () => _handleTap(context, dangerGradientLabel),
              ),
              ZBaseButton(
                label: warningGradientLabel,
                color: ZBaseButtonColor.warning,
                variant: ZBaseButtonVariant.gradient,
                onPressed: () => _handleTap(context, warningGradientLabel),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('禁用状态', 'Disabled'),
          child: Wrap(
            spacing: ZSpacing.s3,
            runSpacing: ZSpacing.s3,
            children: [
              ZBaseButton(
                label: s.pick('禁用状态', 'Disabled'),
                type: ZBaseButtonType.primary,
                disabled: true,
                onPressed: null,
              ),
              ZBaseButton(
                label: s.pick('禁用成功', 'Disabled Success'),
                color: ZBaseButtonColor.success,
                variant: ZBaseButtonVariant.solid,
                disabled: true,
                onPressed: null,
              ),
              ZBaseButton(
                label: s.pick('禁用描边', 'Disabled Outlined'),
                type: ZBaseButtonType.secondary,
                disabled: true,
                onPressed: null,
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('加载状态', 'Loading'),
          child: Wrap(
            spacing: ZSpacing.s3,
            runSpacing: ZSpacing.s3,
            children: [
              const ZBaseButton(
                icon: Icon(Icons.refresh),
                type: ZBaseButtonType.primary,
                loading: true,
                onPressed: null,
              ),
              ZBaseButton(
                label: s.pick('加载中...', 'Loading...'),
                color: ZBaseButtonColor.success,
                variant: ZBaseButtonVariant.solid,
                loading: true,
                onPressed: null,
              ),
              ZBaseButton(
                label: asyncButtonLabel,
                type: ZBaseButtonType.primary,
                loading: _asyncLoading,
                loadingDelay: const Duration(milliseconds: 120),
                onPressed: () => _triggerAsyncLoading(
                  context,
                  s.pick('延迟加载按钮', 'Delayed Loading'),
                ),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('按钮形状', 'Shapes'),
          child: Wrap(
            spacing: ZSpacing.s3,
            runSpacing: ZSpacing.s3,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ZBaseButton(
                label: squareLabel,
                type: ZBaseButtonType.primary,
                onPressed: () => _handleTap(context, squareLabel),
              ),
              ZBaseButton(
                label: roundLabel,
                color: ZBaseButtonColor.success,
                variant: ZBaseButtonVariant.solid,
                shape: ZBaseButtonShape.round,
                onPressed: () => _handleTap(context, roundLabel),
              ),
              ZBaseButton(
                key: ZButtonShowcase.circleAddButtonKey,
                icon: const Icon(Icons.add),
                type: ZBaseButtonType.primary,
                shape: ZBaseButtonShape.circle,
                onPressed: () => _handleTap(context, circleIconFeedback),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('图标按钮', 'Icons'),
          child: Wrap(
            spacing: ZSpacing.s3,
            runSpacing: ZSpacing.s3,
            children: [
              ZBaseButton(
                key: ZButtonShowcase.iconOnlyAddButtonKey,
                icon: const Icon(Icons.add),
                type: ZBaseButtonType.primary,
                onPressed: () => _handleTap(context, iconOnlyFeedback),
              ),
              ZBaseButton(
                icon: const Icon(Icons.add),
                label: iconWithTextLabel,
                type: ZBaseButtonType.primary,
                onPressed: () => _handleTap(context, iconWithTextLabel),
              ),
              ZBaseButton(
                icon: const Icon(Icons.arrow_forward_rounded),
                iconPosition: ZBaseButtonIconPosition.end,
                label: nextStepLabel,
                type: ZBaseButtonType.secondary,
                onPressed: () => _handleTap(context, nextStepLabel),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('按钮尺寸', 'Sizes'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ZBaseButton(
                label: largeBlockLabel,
                type: ZBaseButtonType.primary,
                size: ZBaseButtonSize.lg,
                block: true,
                onPressed: () => _handleTap(context, largeBlockLabel),
              ),
              const SizedBox(height: ZSpacing.s3),
              Wrap(
                spacing: ZSpacing.s3,
                runSpacing: ZSpacing.s3,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ZBaseButton(
                    label: mediumLabel,
                    type: ZBaseButtonType.primary,
                    size: ZBaseButtonSize.md,
                    onPressed: () => _handleTap(context, mediumLabel),
                  ),
                  ZBaseButton(
                    label: smallLabel,
                    type: ZBaseButtonType.primary,
                    size: ZBaseButtonSize.sm,
                    onPressed: () => _handleTap(context, smallLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('幽灵按钮（深色背景）', 'Ghost (Dark Surface)'),
          child: Container(
            padding: const EdgeInsets.all(ZSpacing.s4),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1D24),
              borderRadius: const BorderRadius.all(
                Radius.circular(ZRadius.lg),
              ),
              border: Border.all(color: t.border, width: 0.5),
            ),
            child: Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              children: [
                ZBaseButton(
                  label: defaultGhostLabel,
                  type: ZBaseButtonType.defaultType,
                  ghost: true,
                  onPressed: () => _handleTap(context, defaultGhostLabel),
                ),
                ZBaseButton(
                  label: primaryGhostLabel,
                  type: ZBaseButtonType.primary,
                  ghost: true,
                  onPressed: () => _handleTap(context, primaryGhostLabel),
                ),
                ZBaseButton(
                  label: dangerGhostLabel,
                  color: ZBaseButtonColor.danger,
                  variant: ZBaseButtonVariant.outlined,
                  ghost: true,
                  onPressed: () => _handleTap(context, dangerGhostLabel),
                ),
                ZBaseButton(
                  label: s.pick('禁用幽灵', 'Disabled Ghost'),
                  type: ZBaseButtonType.defaultType,
                  ghost: true,
                  disabled: true,
                  onPressed: null,
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('按钮组', 'Button Group'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ZBaseButtonGroup(
                children: [
                  ZBaseButton(
                    label: prevPageLabel,
                    type: ZBaseButtonType.defaultType,
                    onPressed: () => _handleTap(context, prevPageLabel),
                  ),
                  ZBaseButton(
                    label: currentPageLabel,
                    type: ZBaseButtonType.primary,
                    onPressed: () => _handleTap(context, currentPageLabel),
                  ),
                  ZBaseButton(
                    label: nextPageLabel,
                    type: ZBaseButtonType.defaultType,
                    onPressed: () => _handleTap(context, nextPageLabel),
                  ),
                ],
              ),
              const SizedBox(height: ZSpacing.s3),
              ZBaseButtonGroup(
                compact: false,
                spacing: ZSpacing.s2,
                size: ZBaseButtonSize.sm,
                shape: ZBaseButtonShape.round,
                children: [
                  ZBaseButton(
                    label: cancelLabel,
                    type: ZBaseButtonType.defaultType,
                    onPressed: () => _handleTap(context, cancelLabel),
                  ),
                  ZBaseButton(
                    label: confirmLabel,
                    type: ZBaseButtonType.primary,
                    onPressed: () => _handleTap(context, confirmLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
