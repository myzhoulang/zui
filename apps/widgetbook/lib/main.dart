import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:zui/zui.dart';
import 'package:zui_showcase/zui_showcase.dart';

void main() {
  runApp(const ZuiWidgetbookApp());
}

class ZuiWidgetbookApp extends StatelessWidget {
  const ZuiWidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      addons: [
        MaterialThemeAddon(
          themes: [
            WidgetbookTheme(
              name: 'Emerald Green',
              data: ZTokens.fromPrimary(const Color(0xFF1EAD6F))
                  .toMaterialTheme(),
            ),
            WidgetbookTheme(
              name: 'Cobalt Blue',
              data: ZTokens.fromPrimary(const Color(0xFF5373DB))
                  .toMaterialTheme(),
            ),
            WidgetbookTheme(
              name: 'Cobalt Blue (Dark)',
              data: ZTokens.fromPrimary(
                const Color(0xFF5373DB),
                brightness: Brightness.dark,
              ).toMaterialTheme(),
            ),
            WidgetbookTheme(
              name: 'Sunburst Yellow',
              data: ZTokens.fromPrimary(const Color(0xFFFADB14))
                  .toMaterialTheme(),
            ),
            WidgetbookTheme(
              name: 'Sunburst Yellow (Dark)',
              data: ZTokens.fromPrimary(
                const Color(0xFFFADB14),
                brightness: Brightness.dark,
              ).toMaterialTheme(),
            ),
            WidgetbookTheme(
              name: 'Royal Purple',
              data: ZTokens.fromPrimary(const Color(0xFF722ED1))
                  .toMaterialTheme(),
            ),
            WidgetbookTheme(
              name: 'Dark Mode',
              data: ZTokens.fromPrimary(
                const Color(0xFF1EAD6F),
                brightness: Brightness.dark,
              ).toMaterialTheme(),
            ),
          ],
        ),
        LocalizationAddon(
          locales: ZLocaleController.supported,
          localizationsDelegates: ZLocalizations.localizationsDelegates,
          initialLocale: ZLocaleController.zhCN,
        ),
      ],
      directories: [
        WidgetbookFolder(
          name: 'Components',
          children: [
            WidgetbookComponent(
              name: 'ZBaseButton',
              useCases: [
                WidgetbookUseCase(
                  name: 'Variants & Group',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZButtonShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZFilterChip',
              useCases: [
                WidgetbookUseCase(
                  name: 'Interactive',
                  builder: (context) => const _ZFilterChipPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZTabs',
              useCases: [
                WidgetbookUseCase(
                  name: 'Line',
                  builder: (context) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: ZTabs(
                      alignment: ZTabsAlignment.spaceBetween,
                      border: true,
                      tabs: [
                        ZTabPane(
                          title: '单程',
                          content: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(context.zL10n.componentSection),
                          ),
                        ),
                        const ZTabPane(
                          title: '往返',
                          badge: '2',
                          content: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('往返行程内容'),
                          ),
                        ),
                        const ZTabPane(
                          title: '多程',
                          dot: true,
                          content: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('多程行程内容'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                WidgetbookUseCase(
                  name: 'Card',
                  builder: (context) => const Padding(
                    padding: EdgeInsets.all(16),
                    child: ZTabs(
                      type: ZTabsType.card,
                      tabs: [
                        ZTabPane(
                          title: '机票',
                          content: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('机票筛选视图'),
                          ),
                        ),
                        ZTabPane(
                          title: '火车票',
                          content: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('火车票筛选视图'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                WidgetbookUseCase(
                  name: 'Vertical',
                  builder: (context) => const Padding(
                    padding: EdgeInsets.all(16),
                    child: ZTabs(
                      direction: ZTabsDirection.vertical,
                      border: true,
                      contentHeight: 240,
                      tabs: [
                        ZTabPane(
                          title: '热门推荐',
                          content: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('热门推荐内容'),
                          ),
                        ),
                        ZTabPane(
                          title: '差规酒店',
                          content: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('差规酒店内容'),
                          ),
                        ),
                        ZTabPane(
                          title: '机场附近',
                          content: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('机场附近内容'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZToast',
              useCases: [
                WidgetbookUseCase(
                  name: 'Vant 4 Styles',
                  builder: (context) => Scaffold(
                    body: Center(
                      child: Wrap(
                        spacing: ZSpacing.s2,
                        runSpacing: ZSpacing.s2,
                        alignment: WrapAlignment.center,
                        children: [
                          ZBaseButton(
                            label: 'Text',
                            onPressed: () => showZToast(
                              context,
                              context.zL10n.apiData,
                            ),
                          ),
                          ZBaseButton(
                            label: 'Success',
                            onPressed: () => ZToast.success(context, '提交成功'),
                          ),
                          ZBaseButton(
                            label: 'Fail',
                            onPressed: () => ZToast.fail(context, '提交失败'),
                          ),
                          ZBaseButton(
                            label: 'Loading',
                            onPressed: () => ZToast.loading(
                              context,
                              message: '加载中...',
                              loadingType: ZToastLoadingType.spinner,
                              duration: const Duration(seconds: 2),
                            ),
                          ),
                          ZBaseButton(
                            label: 'Top',
                            onPressed: () => showZToast(
                              context,
                              '顶部提示',
                              position: ZToastPosition.top,
                            ),
                          ),
                          ZBaseButton(
                            label: 'Bottom',
                            onPressed: () => showZToast(
                              context,
                              '底部提示',
                              position: ZToastPosition.bottom,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZTag',
              useCases: [
                WidgetbookUseCase(
                  name: 'Colors & Variants',
                  builder: (context) => SingleChildScrollView(
                    padding: const EdgeInsets.all(ZSpacing.s4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final variant in ZTagVariant.values) ...[
                          Text(
                            variant.name.toUpperCase(),
                            style: ZTextStyles.caption.copyWith(
                              color: context.zTokens.textSecondary,
                            ),
                          ),
                          const SizedBox(height: ZSpacing.s2),
                          Wrap(
                            spacing: ZSpacing.s2,
                            runSpacing: ZSpacing.s2,
                            children: [
                              for (final color in ZTagColor.values)
                                ZTag(
                                  label: color.name,
                                  color: color,
                                  variant: variant,
                                ),
                            ],
                          ),
                          const SizedBox(height: ZSpacing.s4),
                        ],
                      ],
                    ),
                  ),
                ),
                WidgetbookUseCase(
                  name: 'Sizes, Shapes & Interactive',
                  builder: (context) => const _ZTagPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZForm',
              useCases: [
                WidgetbookUseCase(
                  name: 'Group Validation & Reset',
                  builder: (context) => const _ZFormPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZFormRow',
              useCases: [
                WidgetbookUseCase(
                  name: 'Travel Booking Form',
                  builder: (context) => const _ZFormRowPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZPicker',
              useCases: [
                WidgetbookUseCase(
                  name: 'Inline & Sheet Pickers',
                  builder: (context) => const _ZPickerPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZDateTimePickerSheet',
              useCases: [
                WidgetbookUseCase(
                  name: 'Date, Time & DateTime',
                  builder: (context) => const _ZDateTimePickerPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZPasscodeInput',
              useCases: [
                WidgetbookUseCase(
                  name: 'OTP & Payment PIN',
                  builder: (context) => const _ZPasscodeInputPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZNumberKeyboard',
              useCases: [
                WidgetbookUseCase(
                  name: 'Standard & Sidebar Layouts',
                  builder: (context) => const _ZNumberKeyboardPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZStepper',
              useCases: [
                WidgetbookUseCase(
                  name: 'Square & Round',
                  builder: (context) => const _ZStepperPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZUploader',
              useCases: [
                WidgetbookUseCase(
                  name: 'States & Callbacks',
                  builder: (context) => const _ZUploaderPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZCascaderSheet',
              useCases: [
                WidgetbookUseCase(
                  name: 'Multi-level Cascader',
                  builder: (context) => const _ZCascaderPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZSlider & ZRangeSlider',
              useCases: [
                WidgetbookUseCase(
                  name: 'Single & Range',
                  builder: (context) => const _ZSliderPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZRate',
              useCases: [
                WidgetbookUseCase(
                  name: 'Full & Half Stars',
                  builder: (context) => const _ZRatePreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZBadge',
              useCases: [
                WidgetbookUseCase(
                  name: 'Counts, Dots & Tones',
                  builder: (context) => const _ZBadgePreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZTabBar',
              useCases: [
                WidgetbookUseCase(
                  name: 'Bottom Navigation',
                  builder: (context) => const _ZTabBarPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZDropdownMenu',
              useCases: [
                WidgetbookUseCase(
                  name: 'Filter Bar',
                  builder: (context) => const _ZDropdownMenuPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZCollapse',
              useCases: [
                WidgetbookUseCase(
                  name: 'Accordion Card',
                  builder: (context) => const _ZCollapsePreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZSwipeCell',
              useCases: [
                WidgetbookUseCase(
                  name: 'Swipe Actions',
                  builder: (context) => const _ZSwipeCellPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZPullRefresh',
              useCases: [
                WidgetbookUseCase(
                  name: 'Cross-platform Refresh',
                  builder: (context) => const _ZPullRefreshPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZBottomSheet',
              useCases: [
                WidgetbookUseCase(
                  name: 'Custom & Action Sheet',
                  builder: (context) => const _ZBottomSheetPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZAppBar',
              useCases: [
                WidgetbookUseCase(
                  name: 'Variants & Actions',
                  builder: (context) => const _ZAppBarPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZSearchBar',
              useCases: [
                WidgetbookUseCase(
                  name: 'Input & Trigger Modes',
                  builder: (context) => const _ZSearchBarPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZBottomBar',
              useCases: [
                WidgetbookUseCase(
                  name: 'Price, Icons & Dual CTA',
                  builder: (context) => const _ZBottomBarPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZNoticeBanner',
              useCases: [
                WidgetbookUseCase(
                  name: 'Tones & Modes',
                  builder: (context) => ListView(
                    padding: const EdgeInsets.all(ZSpacing.s4),
                    children: [
                      for (final tone in ZNoticeBannerTone.values) ...[
                        ZNoticeBanner(
                          text: '通知横幅（${tone.name}）提示文案',
                          tone: tone,
                          rounded: true,
                          closable: tone == ZNoticeBannerTone.warning,
                          onClose: () {},
                        ),
                        const SizedBox(height: ZSpacing.s2),
                      ],
                      const ZNoticeBanner(
                        text: '这是一条较长的跑马灯滚动提示消息公告内容',
                        mode: ZNoticeBannerMode.marquee,
                        rounded: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZEmptyState',
              useCases: [
                WidgetbookUseCase(
                  name: 'Presets',
                  builder: (context) => ZEmptyState(
                    preset: ZEmptyStatePreset.network,
                    description: '请检查网络后重试',
                    onActionPressed: () => showZToast(context, '重试中'),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZSkeleton',
              useCases: [
                WidgetbookUseCase(
                  name: 'Presets',
                  builder: (context) => ListView(
                    padding: const EdgeInsets.all(ZSpacing.s4),
                    children: const [
                      ZSkeletonGroup(
                        preset: ZSkeletonPreset.listItem,
                        count: 2,
                      ),
                      SizedBox(height: ZSpacing.s4),
                      ZSkeletonGroup(
                        preset: ZSkeletonPreset.card,
                        count: 1,
                      ),
                      SizedBox(height: ZSpacing.s4),
                      ZSkeletonGroup(
                        preset: ZSkeletonPreset.form,
                        count: 2,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZListTile',
              useCases: [
                WidgetbookUseCase(
                  name: 'Standard & States',
                  builder: (context) => ListView(
                    children: [
                      ZListTile(
                        title: '杭州东 → 北京南',
                        subtitle: 'G20 · 二等座有票',
                        value: '¥538',
                        leading: const Icon(Icons.train_outlined),
                        tag: const ZTag(
                          label: '差规内',
                          color: ZTagColor.success,
                        ),
                        isLink: true,
                        onTap: () => showZToast(context, '打开详情'),
                      ),
                      ZListTile(
                        title: '审批消息',
                        badge: '3',
                        selected: true,
                        isLink: true,
                        onTap: () {},
                      ),
                      const ZListTile(
                        title: '同步中',
                        loading: true,
                      ),
                      const ZListTile(
                        title: '已禁用',
                        disabled: true,
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZStepTimeline',
              useCases: [
                WidgetbookUseCase(
                  name: 'Vertical & Horizontal',
                  builder: (context) => ListView(
                    padding: const EdgeInsets.all(ZSpacing.s4),
                    children: const [
                      ZStepTimeline(
                        currentStep: 1,
                        steps: [
                          ZStepItem(
                            title: '提交申请',
                            subtitle: '员工张三已提交',
                            time: '09:30',
                          ),
                          ZStepItem(
                            title: '主管审批',
                            subtitle: '审批处理中',
                            time: '10:05',
                          ),
                          ZStepItem(
                            title: '出票失败',
                            status: ZStepStatus.error,
                          ),
                          ZStepItem(title: '完成'),
                        ],
                      ),
                      SizedBox(height: ZSpacing.s6),
                      ZStepTimeline(
                        direction: ZStepTimelineDirection.horizontal,
                        currentStep: 2,
                        steps: [
                          ZStepItem(title: '提交'),
                          ZStepItem(title: '审批'),
                          ZStepItem(title: '出票'),
                          ZStepItem(title: '完成'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZCalendarSheet',
              useCases: [
                WidgetbookUseCase(
                  name: 'Single & Range Triggers',
                  builder: (context) => Center(
                    child: Wrap(
                      spacing: ZSpacing.s3,
                      children: [
                        ZBaseButton(
                          label: '单日选择',
                          onPressed: () {
                            final now = DateTime.now();
                            final today =
                                DateTime(now.year, now.month, now.day);
                            ZCalendarSheet.showSingle(
                              context: context,
                              minDate: today,
                              maxDate: DateTime(
                                today.year,
                                today.month + 2,
                                today.day,
                              ),
                            );
                          },
                        ),
                        ZBaseButton(
                          label: '范围选择',
                          type: ZBaseButtonType.secondary,
                          onPressed: () {
                            final now = DateTime.now();
                            final today =
                                DateTime(now.year, now.month, now.day);
                            ZCalendarSheet.showRange(
                              context: context,
                              minDate: today,
                              maxDate: DateTime(
                                today.year,
                                today.month + 2,
                                today.day,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZDialog',
              useCases: [
                WidgetbookUseCase(
                  name: 'Alert & Confirm',
                  builder: (context) => Center(
                    child: Wrap(
                      spacing: ZSpacing.s3,
                      children: [
                        ZBaseButton(
                          label: 'Alert',
                          onPressed: () => ZDialog.alert(
                            context: context,
                            title: '出票提示',
                            message: '当前班次支持免手续费改签一次。',
                          ),
                        ),
                        ZBaseButton(
                          label: 'Danger Confirm',
                          type: ZBaseButtonType.secondary,
                          onPressed: () => ZDialog.confirm(
                            context: context,
                            title: '取消订单',
                            message: '取消后已锁定席位将释放。',
                            danger: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZSwitch',
              useCases: [
                WidgetbookUseCase(
                  name: 'Interactive States',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZSwitchShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZCheckbox',
              useCases: [
                WidgetbookUseCase(
                  name: 'Single & Group',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZCheckboxShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZRadio',
              useCases: [
                WidgetbookUseCase(
                  name: 'Group',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZRadioShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZLoadMore',
              useCases: [
                WidgetbookUseCase(
                  name: 'All Statuses',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZLoadMoreShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZDivider',
              useCases: [
                WidgetbookUseCase(
                  name: 'Solid, Dashed & Vertical',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZDividerShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZCard',
              useCases: [
                WidgetbookUseCase(
                  name: 'Variants & Slots',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZCardShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZAvatar',
              useCases: [
                WidgetbookUseCase(
                  name: 'Sizes, Fallback & Group',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZAvatarShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZImage',
              useCases: [
                WidgetbookUseCase(
                  name: 'Shapes & Fallback',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZImageShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZProgress',
              useCases: [
                WidgetbookUseCase(
                  name: 'Linear & Circular',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZProgressShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZCountDown',
              useCases: [
                WidgetbookUseCase(
                  name: 'Formats & Controller',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZCountDownShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZTextEllipsis',
              useCases: [
                WidgetbookUseCase(
                  name: 'Collapse & Expand',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZTextEllipsisShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZGrid',
              useCases: [
                WidgetbookUseCase(
                  name: 'Columns & Gutter',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZGridShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZSwiper',
              useCases: [
                WidgetbookUseCase(
                  name: 'Loop & Controls',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZSwiperShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZWatermark',
              useCases: [
                WidgetbookUseCase(
                  name: 'Multi-line Overlay',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZWatermarkShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZResult',
              useCases: [
                WidgetbookUseCase(
                  name: 'Statuses & Slots',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZResultShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZIndexBar & ZStickyHeader',
              useCases: [
                WidgetbookUseCase(
                  name: 'Sticky Sections & Sidebar',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZIndexBarShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZInput & ZTextArea',
              useCases: [
                WidgetbookUseCase(
                  name: 'Variants & Counter',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZInputShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZPopover',
              useCases: [
                WidgetbookUseCase(
                  name: 'Light, Dark & Custom Slot',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZPopoverShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZTooltip',
              useCases: [
                WidgetbookUseCase(
                  name: 'Tap & Long Press',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZTooltipShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZImagePreview',
              useCases: [
                WidgetbookUseCase(
                  name: 'Fullscreen Gallery',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZImagePreviewShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZFloatingPanel',
              useCases: [
                WidgetbookUseCase(
                  name: 'Draggable Multi-Anchor',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZFloatingPanelShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZShareSheet',
              useCases: [
                WidgetbookUseCase(
                  name: 'Single & Multi-Row',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZShareSheetShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZBackTop',
              useCases: [
                WidgetbookUseCase(
                  name: 'Scroll Threshold',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZBackTopShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZSideBar',
              useCases: [
                WidgetbookUseCase(
                  name: 'Categories & Badges',
                  builder: (context) => const SingleChildScrollView(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: ZSideBarShowcase(),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: ZShowcaseCatalog.travelPageSkeletonTitleEn,
              useCases: [
                WidgetbookUseCase(
                  name: 'Travel Booking Flow',
                  builder: (context) => const _PageSkeletonPreview(),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Features / Travel',
          children: [
            WidgetbookComponent(
              name: 'ZCityPickerSheet',
              useCases: [
                WidgetbookUseCase(
                  name: 'City Picker',
                  builder: (context) => const _ZCityPickerPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZTravelSearchCard',
              useCases: [
                WidgetbookUseCase(
                  name: 'Flight & Train Search',
                  builder: (context) => const _ZTravelSearchPreview(),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZJourneyCard',
              useCases: [
                WidgetbookUseCase(
                  name: 'Itinerary Item',
                  builder: (context) => Padding(
                    padding: const EdgeInsets.all(ZSpacing.s4),
                    child: Center(
                      child: ZJourneyCard(
                        headerLabel: '2026-12-28',
                        statusTag: buildZJourneyStatusTag(
                          '已出票',
                          color: ZTagColor.success,
                        ),
                        departureTime: '08:30',
                        departureStation: '杭州东站',
                        arrivalTime: '13:05',
                        arrivalStation: '北京南站',
                        durationText: '4h35m',
                        carrierText: 'G12 复兴号',
                        priceText: '¥538',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZApprovalCard',
              useCases: [
                WidgetbookUseCase(
                  name: 'Over-Policy Pending',
                  builder: (context) => const Padding(
                    padding: EdgeInsets.all(ZSpacing.s4),
                    child: Center(
                      child: ZApprovalCard(
                        title: '往返机票超标申请',
                        statusLabel: '待审批',
                        metaItems: [
                          ZApprovalMetaItem(label: '申请人', value: '张三'),
                          ZApprovalMetaItem(label: '行程', value: '杭州 → 北京'),
                        ],
                        warningText: '报价高于城市差标上限 ¥180',
                        corporatePayText: '¥1,200',
                        personalPayText: '¥180',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZPriceBreakdownSheet',
              useCases: [
                WidgetbookUseCase(
                  name: 'Open Sheet',
                  builder: (context) => Center(
                    child: ZBaseButton(
                      label: '打开费用明细',
                      onPressed: () => ZPriceBreakdownSheet.show(
                        context: context,
                        groups: const [
                          ZPriceBreakdownGroup(
                            title: '机票费用',
                            items: [
                              ZPriceBreakdownItem(
                                label: '成人票',
                                amountText: '¥1,100',
                              ),
                              ZPriceBreakdownItem(
                                label: '超标差额',
                                amountText: '¥180',
                                highlight: true,
                              ),
                            ],
                          ),
                        ],
                        corporateAmountText: '¥1,100',
                        personalAmountText: '¥180',
                        totalAmountText: '¥1,280',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ZPrivacyConsentDialog',
              useCases: [
                WidgetbookUseCase(
                  name: 'Open Dialog',
                  builder: (context) => Center(
                    child: ZBaseButton(
                      label: '打开隐私弹窗',
                      onPressed: () => ZPrivacyConsentDialog.show(
                        context: context,
                        message: '请先阅读并同意',
                        links: [
                          ZConsentLink(label: '《隐私政策》', onTap: () {}),
                        ],
                        permissions: const [
                          ZPermissionItem(
                            icon: Icons.location_on_outlined,
                            title: '位置信息',
                            description: '用于自动定位出发城市',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Business',
          children: [
            WidgetbookComponent(
              name: ZShowcaseCatalog.rideHailingFlowTitleEn,
              useCases: [
                WidgetbookUseCase(
                  name: 'Stage-Aware Flow',
                  builder: (context) => const ZRideFlowShowcase(),
                ),
                WidgetbookUseCase(
                  name: 'Driver En Route',
                  builder: (context) => const ZRideFlowShowcase(
                    initialStage: RideOrderStage.driverEnRoute,
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'CenterPickupPin',
              useCases: [
                WidgetbookUseCase(
                  name: 'Interactive',
                  builder: (context) {
                    final s = ZShowcaseStrings.of(context);
                    return Center(
                      child: CenterPickupPin(
                        title: context.knobs.string(
                          label: 'Title',
                          initialValue: s.pick(
                            '西湖文化广场南门',
                            'West Lake Square South Gate',
                          ),
                        ),
                        subtitle: context.knobs.string(
                          label: 'Subtitle',
                          initialValue: s.pick(
                            '推荐上车点 · 步行 40m',
                            'Recommended pickup · 40m walk',
                          ),
                        ),
                        isDragging: context.knobs.boolean(
                          label: 'Dragging',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _ZFilterChipPreview extends StatefulWidget {
  const _ZFilterChipPreview();

  @override
  State<_ZFilterChipPreview> createState() => _ZFilterChipPreviewState();
}

class _ZFilterChipPreviewState extends State<_ZFilterChipPreview> {
  bool _compliant = true;
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.zL10n;
    return Center(
      child: Wrap(
        spacing: ZSpacing.s2,
        children: [
          ZFilterChip(
            label: l10n.chipCompliant,
            selected: _compliant,
            icon: const Icon(Icons.verified_outlined),
            onTap: () => setState(() => _compliant = !_compliant),
          ),
          ZFilterChip(
            label: l10n.chipSelected,
            selected: _selected,
            onTap: () => setState(() => _selected = !_selected),
          ),
        ],
      ),
    );
  }
}

class _ZTagPreview extends StatefulWidget {
  const _ZTagPreview();

  @override
  State<_ZTagPreview> createState() => _ZTagPreviewState();
}

class _ZTagPreviewState extends State<_ZTagPreview> {
  bool _showClosable = true;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(ZSpacing.s4),
        child: Wrap(
          spacing: ZSpacing.s2,
          runSpacing: ZSpacing.s2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const ZTag(
              label: 'Small',
              size: ZTagSize.sm,
              color: ZTagColor.primary,
              shape: ZTagShape.pill,
            ),
            const ZTag(
              label: 'Mark',
              size: ZTagSize.md,
              color: ZTagColor.warning,
              variant: ZTagVariant.solid,
              shape: ZTagShape.mark,
            ),
            const ZTag(
              label: 'Large',
              size: ZTagSize.lg,
              color: ZTagColor.success,
              variant: ZTagVariant.outlined,
              icon: Icon(Icons.verified_outlined),
            ),
            if (_showClosable)
              ZTag(
                label: '可关闭标签',
                color: ZTagColor.primary,
                closable: true,
                onTap: () => showZToast(context, '点击了标签'),
                onClose: () => setState(() => _showClosable = false),
              )
            else
              ZBaseButton(
                label: '重置标签',
                size: ZBaseButtonSize.sm,
                onPressed: () => setState(() => _showClosable = true),
              ),
            const ZTag(
              label: '已禁用',
              color: ZTagColor.danger,
              disabled: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _ZFormPreview extends StatefulWidget {
  const _ZFormPreview();

  @override
  State<_ZFormPreview> createState() => _ZFormPreviewState();
}

class _ZFormPreviewState extends State<_ZFormPreview> {
  final ZFormController _formCtrl = ZFormController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(ZSpacing.s4),
      child: ZForm(
        controller: _formCtrl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ZFormGroup(
              title: '基础申请信息',
              footer: '点击提交触发统一校验，点击重置清空错误与输入',
              bordered: true,
              children: [
                ZFormRow(
                  name: 'name',
                  label: '申请人',
                  controller: _nameCtrl,
                  required: true,
                  clearable: true,
                  placeholder: '请输入姓名',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? '请输入姓名' : null,
                ),
                ZFormRow(
                  name: 'note',
                  label: '说明',
                  layout: ZFormRowLayout.vertical,
                  controller: _noteCtrl,
                  placeholder: '请输入出差说明',
                  maxLines: 3,
                  maxLength: 50,
                  showWordLimit: true,
                  showDivider: false,
                ),
              ],
            ),
            const SizedBox(height: ZSpacing.s3),
            ZBaseButton(
              label: '提交校验',
              type: ZBaseButtonType.primary,
              block: true,
              onPressed: () {
                if (_formCtrl.validate()) {
                  showZToast(context, '校验通过');
                }
              },
            ),
            const SizedBox(height: ZSpacing.s2),
            ZBaseButton(
              label: '重置',
              type: ZBaseButtonType.defaultType,
              block: true,
              onPressed: _formCtrl.reset,
            ),
          ],
        ),
      ),
    );
  }
}

class _ZPickerPreview extends StatelessWidget {
  const _ZPickerPreview();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(ZSpacing.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ZPicker<String>(
            columns: [
              ZPickerColumn<String>(
                options: [
                  ZPickerOption(value: 'eco', label: '二等座'),
                  ZPickerOption(value: 'first', label: '一等座'),
                  ZPickerOption(value: 'vip', label: '特等座（禁用）', disabled: true),
                  ZPickerOption(value: 'biz', label: '商务座'),
                ],
              ),
            ],
          ),
          const SizedBox(height: ZSpacing.s4),
          ZBaseButton(
            label: '打开单列弹层',
            onPressed: () {
              ZPickerSheet.showSingle<String>(
                context: context,
                title: '选择席别',
                options: const [
                  ZPickerOption(value: 'eco', label: '二等座'),
                  ZPickerOption(value: 'first', label: '一等座'),
                  ZPickerOption(value: 'biz', label: '商务座'),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ZDateTimePickerPreview extends StatelessWidget {
  const _ZDateTimePickerPreview();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(ZSpacing.s4),
      child: Wrap(
        spacing: ZSpacing.s3,
        runSpacing: ZSpacing.s3,
        children: [
          ZBaseButton(
            label: '选择日期',
            onPressed: () => ZDateTimePickerSheet.showDate(
              context: context,
              initialDate: DateTime(2026, 12, 24),
            ),
          ),
          ZBaseButton(
            label: '选择时间',
            onPressed: () => ZDateTimePickerSheet.showTime(
              context: context,
              minuteStep: 15,
            ),
          ),
          ZBaseButton(
            label: '日期时间',
            onPressed: () => ZDateTimePickerSheet.showDateTime(
              context: context,
              initialDateTime: DateTime(2026, 12, 24, 14, 30),
              minuteStep: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _ZPasscodeInputPreview extends StatefulWidget {
  const _ZPasscodeInputPreview();

  @override
  State<_ZPasscodeInputPreview> createState() => _ZPasscodeInputPreviewState();
}

class _ZPasscodeInputPreviewState extends State<_ZPasscodeInputPreview> {
  final TextEditingController _pinCtrl = TextEditingController();

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(ZSpacing.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ZPasscodeInput(
            length: 6,
            controller: _pinCtrl,
            useSystemKeyboard: false,
            helperText: '点击下方键盘输入 6 位密码',
          ),
          const SizedBox(height: ZSpacing.s4),
          ZNumberKeyboard(
            controller: _pinCtrl,
            maxLength: 6,
            randomOrder: true,
            title: '安全数字键盘',
            leading: const Icon(Icons.shield_outlined),
          ),
        ],
      ),
    );
  }
}

class _ZNumberKeyboardPreview extends StatelessWidget {
  const _ZNumberKeyboardPreview();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(ZSpacing.s4),
      child: ZNumberKeyboard(
        layout: ZNumberKeyboardLayout.actionSidebar,
        title: '金额输入键盘',
        extraKey: '.',
        confirmText: '确认',
      ),
    );
  }
}

class _ZFormRowPreview extends StatefulWidget {
  const _ZFormRowPreview();

  @override
  State<_ZFormRowPreview> createState() => _ZFormRowPreviewState();
}

class _ZFormRowPreviewState extends State<_ZFormRowPreview> {
  final TextEditingController _reasonCtrl =
      TextEditingController(text: '杭州客户季度复盘');

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          ZFormRow(
            label: '出行路线',
            value: '杭州东 → 北京南',
            required: true,
            isLink: true,
            leading: const Icon(Icons.train_outlined),
            onTap: () => showZToast(context, '打开路线选择'),
          ),
          ZFormRow(
            label: '出差事由',
            controller: _reasonCtrl,
            placeholder: '请输入出差事由',
            required: true,
            clearable: true,
            onChanged: (_) {},
          ),
          const ZFormRow(
            label: '成本中心',
            value: '校验中',
            loading: true,
          ),
          const ZFormRow(
            label: '审批人',
            value: '默认直属主管（不可修改）',
            disabled: true,
          ),
          const ZFormRow(
            label: '超标说明',
            layout: ZFormRowLayout.vertical,
            placeholder: '请说明超标原因',
            maxLines: 3,
            errorText: '超过差旅标准上限时必填',
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

class _ZBottomSheetPreview extends StatelessWidget {
  const _ZBottomSheetPreview();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        spacing: ZSpacing.s3,
        runSpacing: ZSpacing.s3,
        children: [
          ZBaseButton(
            label: '自定义底部弹窗',
            type: ZBaseButtonType.primary,
            onPressed: () {
              ZBottomSheet.show<void>(
                context: context,
                title: '选择席别与报销类型',
                subtitle: '已自动过滤超出差标选项',
                cancelText: context.zL10n.actionCancel,
                confirmText: context.zL10n.actionConfirm,
                builder: (_) => const SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ZFormRow(label: '二等座', value: '¥538', isLink: true),
                      ZFormRow(label: '一等座', value: '¥904', isLink: true),
                      ZFormRow(
                        label: '商务座',
                        value: '¥1748（超标）',
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          ZBaseButton(
            label: '操作菜单 ActionSheet',
            type: ZBaseButtonType.secondary,
            onPressed: () async {
              final selected = await ZBottomSheet.showActions<String>(
                context: context,
                title: '订单操作',
                subtitle: '请选择要执行的操作',
                actions: const [
                  ZBottomSheetAction<String>(
                    label: '改签行程',
                    subtitle: '免手续费改签一次',
                    value: 'reschedule',
                    icon: Icon(Icons.edit_calendar_outlined),
                  ),
                  ZBottomSheetAction<String>(
                    label: '同步报销状态',
                    value: 'sync',
                    loading: true,
                  ),
                  ZBottomSheetAction<String>(
                    label: '申请报销（暂不可用）',
                    value: 'claim',
                    disabled: true,
                  ),
                  ZBottomSheetAction<String>(
                    label: '取消订单',
                    value: 'cancel',
                    danger: true,
                    icon: Icon(Icons.cancel_outlined),
                  ),
                ],
              );
              if (selected != null && context.mounted) {
                showZToast(context, '选择了: $selected');
              }
            },
          ),
        ],
      ),
    );
  }
}

class _ZAppBarPreview extends StatelessWidget {
  const _ZAppBarPreview();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: ZSpacing.s4),
      children: [
        ZAppBar(
          title: 'Surface 导航栏',
          subtitle: '副标题 · 杭州东站',
          safeAreaTop: false,
          onBack: () => showZToast(context, '点击返回'),
          actions: [
            ZAppBarAction(
              icon: const Icon(Icons.notifications_outlined),
              badge: '3',
              onTap: () => showZToast(context, '打开通知'),
            ),
          ],
        ),
        const SizedBox(height: ZSpacing.s4),
        ZAppBar(
          title: 'Primary 主色导航栏',
          variant: ZAppBarVariant.primary,
          safeAreaTop: false,
          onBack: () => showZToast(context, '点击返回'),
          actions: [
            ZAppBarAction(
              icon: const Icon(Icons.share_outlined),
              dot: true,
              onTap: () => showZToast(context, '点击分享'),
            ),
          ],
        ),
        const SizedBox(height: ZSpacing.s4),
        ZAppBar(
          title: 'Gradient 渐变导航栏',
          variant: ZAppBarVariant.gradient,
          titleAlignment: ZAppBarTitleAlignment.start,
          safeAreaTop: false,
          onBack: () => showZToast(context, '点击返回'),
          actions: [
            ZAppBarAction(
              label: '规则',
              onTap: () => showZToast(context, '查看规则'),
            ),
          ],
        ),
      ],
    );
  }
}

class _ZSearchBarPreview extends StatefulWidget {
  const _ZSearchBarPreview();

  @override
  State<_ZSearchBarPreview> createState() => _ZSearchBarPreviewState();
}

class _ZSearchBarPreviewState extends State<_ZSearchBarPreview> {
  final TextEditingController _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: ZSpacing.s4),
      children: [
        ZSearchBar(
          controller: _ctrl,
          placeholder: '搜索机场 / 车站 / 酒店',
          showCancelOnFocus: true,
          clearable: true,
          onSubmitted: (v) => showZToast(context, '搜索: $v'),
        ),
        const SizedBox(height: ZSpacing.s3),
        ZSearchBar(
          readOnly: true,
          placeholder: '只读触发入口（点击跳搜索页）',
          shape: ZSearchBarShape.rounded,
          onTap: () => showZToast(context, '跳转独立搜索页'),
        ),
        const SizedBox(height: ZSpacing.s3),
        ZSearchBar(
          placeholder: '悬浮白底样式',
          surface: ZSearchBarSurface.elevated,
          actionText: '搜索',
          onActionTap: () => showZToast(context, '触发右侧搜索'),
        ),
        const SizedBox(height: ZSpacing.s3),
        const ZSearchBar(
          placeholder: '禁用 + 加载中',
          disabled: true,
          loading: true,
        ),
      ],
    );
  }
}

class _ZBottomBarPreview extends StatelessWidget {
  const _ZBottomBarPreview();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        ZBottomBar(
          tipText: '当前行程符合企业差旅标准',
          useSafeArea: false,
          iconActions: [
            ZBottomBarIconAction(
              icon: const Icon(Icons.headset_mic_outlined),
              label: '客服',
              badge: '1',
              onTap: () => showZToast(context, '联系客服'),
            ),
          ],
          price: '538',
          priceLabel: '预估',
          priceSuffix: '含税费明细',
          onPriceTap: () => showZToast(context, '展开费用明细'),
          primaryLabel: '立即预订',
          onPrimaryPressed: () => showZToast(context, '提交订单'),
        ),
        const SizedBox(height: ZSpacing.s6),
        ZBottomBar(
          useSafeArea: false,
          elevated: true,
          secondaryLabel: '重置筛选',
          onSecondaryPressed: () => showZToast(context, '已重置'),
          primaryLabel: '确认选择',
          onPrimaryPressed: () => showZToast(context, '已确认'),
        ),
      ],
    );
  }
}

class _PageSkeletonPreview extends StatelessWidget {
  const _PageSkeletonPreview();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ZAppBar(
        title: '商旅车次预订',
        subtitle: '1A 轻盈密度 · 2B 统一按压反馈',
        onBack: () => showZToast(context, '返回上一页'),
        actions: [
          ZAppBarAction(
            icon: const Icon(Icons.help_outline),
            onTap: () => showZToast(context, '差旅规则'),
          ),
        ],
      ),
      body: ListView(
        children: [
          ZSearchBar(
            readOnly: true,
            placeholder: '搜索车次、出发/到达站点',
            onTap: () => showZToast(context, '打开搜索'),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ZSpacing.s4,
              vertical: ZSpacing.s2,
            ),
            child: Wrap(
              spacing: ZSpacing.s2,
              runSpacing: ZSpacing.s2,
              children: [
                ZTag(
                  label: '差规内',
                  color: ZTagColor.success,
                  icon: Icon(Icons.verified_outlined),
                ),
                ZTag(
                  label: '可退改',
                  color: ZTagColor.primary,
                ),
                ZTag(
                  label: '临近发车',
                  color: ZTagColor.warning,
                  shape: ZTagShape.mark,
                ),
              ],
            ),
          ),
          ZFormRow(
            label: '出行路线',
            value: '杭州东 → 北京南',
            required: true,
            isLink: true,
            onTap: () => ZBottomSheet.showActions<String>(
              context: context,
              title: '切换出发站',
              actions: const [
                ZBottomSheetAction<String>(
                  label: '杭州东站',
                  subtitle: '推荐 · 班次最多',
                  value: 'hzd',
                ),
                ZBottomSheetAction<String>(
                  label: '杭州西站',
                  value: 'hzx',
                ),
              ],
            ),
          ),
          const ZFormRow(
            label: '乘车人',
            value: '张三（因公）',
          ),
          const ZFormRow(
            label: '出差事由',
            placeholder: '请输入事由',
            clearable: true,
            initialValue: '季度客户拜访',
            showDivider: false,
          ),
        ],
      ),
      bottomNavigationBar: ZBottomBar(
        tipText: '已自动匹配企业协议价',
        price: '538',
        priceLabel: '总价',
        onPriceTap: () => showZToast(context, '查看价格明细'),
        primaryLabel: '提交申请',
        onPrimaryPressed: () => showZToast(context, '提交成功'),
      ),
    );
  }
}

class _ZStepperPreview extends StatefulWidget {
  const _ZStepperPreview();

  @override
  State<_ZStepperPreview> createState() => _ZStepperPreviewState();
}

class _ZStepperPreviewState extends State<_ZStepperPreview> {
  double _a = 2;
  double _b = 1;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ZStepper(
            value: _a,
            min: 0,
            max: 10,
            onChanged: (v) => setState(() => _a = v),
          ),
          const SizedBox(height: ZSpacing.s4),
          ZStepper(
            value: _b,
            min: 0,
            max: 5,
            theme: ZStepperTheme.round,
            disableInput: true,
            onChanged: (v) => setState(() => _b = v),
          ),
        ],
      ),
    );
  }
}

class _ZUploaderPreview extends StatefulWidget {
  const _ZUploaderPreview();

  @override
  State<_ZUploaderPreview> createState() => _ZUploaderPreviewState();
}

class _ZUploaderPreviewState extends State<_ZUploaderPreview> {
  final List<ZUploadFile> _files = [
    const ZUploadFile(id: '1', name: 'receipt.pdf', status: ZUploadStatus.done),
    const ZUploadFile(
      id: '2',
      name: 'bill.jpg',
      status: ZUploadStatus.uploading,
      progress: 0.6,
    ),
    const ZUploadFile(
      id: '3',
      name: 'error.png',
      status: ZUploadStatus.failed,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(ZSpacing.s4),
      child: ZUploader(
        files: _files,
        maxCount: 6,
        onPick: () => setState(() {
          _files.add(
            ZUploadFile(
              id: '${_files.length + 1}',
              name: 'new_${_files.length + 1}.jpg',
            ),
          );
        }),
        onDelete: (_, i) => setState(() => _files.removeAt(i)),
        onRetry: (f, i) => setState(
          () => _files[i] = f.copyWith(status: ZUploadStatus.done),
        ),
      ),
    );
  }
}

class _ZCascaderPreview extends StatelessWidget {
  const _ZCascaderPreview();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(ZSpacing.s4),
      child: ZCascader<String>(
        options: [
          ZCascaderOption(
            value: 'east',
            label: '华东',
            children: [
              ZCascaderOption(value: 'hz', label: '杭州'),
              ZCascaderOption(value: 'sh', label: '上海'),
            ],
          ),
          ZCascaderOption(value: 'north', label: '华北'),
        ],
      ),
    );
  }
}

class _ZSliderPreview extends StatefulWidget {
  const _ZSliderPreview();

  @override
  State<_ZSliderPreview> createState() => _ZSliderPreviewState();
}

class _ZSliderPreviewState extends State<_ZSliderPreview> {
  double _val = 40;
  RangeValues _range = const RangeValues(20, 75);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(ZSpacing.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ZSlider(
            value: _val,
            showValueLabel: true,
            onChanged: (v) => setState(() => _val = v),
          ),
          const SizedBox(height: ZSpacing.s4),
          ZRangeSlider(
            values: _range,
            showValueLabel: true,
            onChanged: (v) => setState(() => _range = v),
          ),
        ],
      ),
    );
  }
}

class _ZRatePreview extends StatefulWidget {
  const _ZRatePreview();

  @override
  State<_ZRatePreview> createState() => _ZRatePreviewState();
}

class _ZRatePreviewState extends State<_ZRatePreview> {
  double _val = 3.5;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ZRate(
        value: _val,
        allowHalf: true,
        allowClear: true,
        onChanged: (v) => setState(() => _val = v),
      ),
    );
  }
}

class _ZBadgePreview extends StatelessWidget {
  const _ZBadgePreview();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Wrap(
        spacing: ZSpacing.s4,
        children: [
          ZBadge(count: 6, child: Icon(Icons.mail_outline)),
          ZBadge(count: 128, max: 99),
          ZBadge.dot(child: Icon(Icons.notifications_outlined)),
          ZBadge(content: 'NEW', tone: ZBadgeTone.primary),
        ],
      ),
    );
  }
}

class _ZTabBarPreview extends StatefulWidget {
  const _ZTabBarPreview();

  @override
  State<_ZTabBarPreview> createState() => _ZTabBarPreviewState();
}

class _ZTabBarPreviewState extends State<_ZTabBarPreview> {
  int _idx = 0;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ZTabBar(
        currentIndex: _idx,
        safeArea: false,
        items: const [
          ZTabBarItem(label: '首页', icon: Icons.home_outlined),
          ZTabBarItem(label: '行程', icon: Icons.route_outlined, dot: true),
          ZTabBarItem(
            label: '审批',
            icon: Icons.fact_check_outlined,
            badgeCount: 5,
          ),
          ZTabBarItem(label: '我的', icon: Icons.person_outline),
        ],
        onTap: (i) => setState(() => _idx = i),
      ),
    );
  }
}

class _ZDropdownMenuPreview extends StatefulWidget {
  const _ZDropdownMenuPreview();

  @override
  State<_ZDropdownMenuPreview> createState() => _ZDropdownMenuPreviewState();
}

class _ZDropdownMenuPreviewState extends State<_ZDropdownMenuPreview> {
  String _sort = 'default';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: ZSpacing.s6),
        ZDropdownMenu(
          items: [
            ZDropdownMenuItem<Object?>(
              title: _sort == 'default' ? '综合排序' : '价格最低',
              value: _sort,
              options: const [
                ZDropdownOption(value: 'default', label: '综合排序'),
                ZDropdownOption(value: 'price', label: '价格最低'),
              ],
              onChanged: (v) => setState(() => _sort = v as String),
            ),
            const ZDropdownMenuItem<Object?>(title: '舱位'),
          ],
        ),
      ],
    );
  }
}

class _ZCollapsePreview extends StatelessWidget {
  const _ZCollapsePreview();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(ZSpacing.s4),
      child: ZCollapse(
        accordion: true,
        card: true,
        initialExpandedIds: {'a'},
        items: [
          ZCollapseItem(
            id: 'a',
            title: '退改签规则',
            child: Text('起飞前 2 小时免费退票。'),
          ),
          ZCollapseItem(
            id: 'b',
            title: '行李额说明',
            child: Text('免费托运 20kg。'),
          ),
        ],
      ),
    );
  }
}

class _ZSwipeCellPreview extends StatelessWidget {
  const _ZSwipeCellPreview();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(ZSpacing.s4),
      child: ZSwipeCell(
        rightActions: [
          ZSwipeAction(
            label: '置顶',
            tone: ZSwipeActionTone.primary,
            onPressed: () => showZToast(context, '已置顶'),
          ),
          ZSwipeAction(
            label: '删除',
            tone: ZSwipeActionTone.danger,
            onPressed: () => showZToast(context, '已删除'),
          ),
        ],
        child: const ZListTile(
          title: '杭州东 → 上海虹桥 G7502',
          subtitle: '向左滑动呼出操作按钮',
          showDivider: false,
        ),
      ),
    );
  }
}

class _ZPullRefreshPreview extends StatefulWidget {
  const _ZPullRefreshPreview();

  @override
  State<_ZPullRefreshPreview> createState() => _ZPullRefreshPreviewState();
}

class _ZPullRefreshPreviewState extends State<_ZPullRefreshPreview> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return ZPullRefresh(
      onRefresh: () async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        if (mounted) setState(() => _count++);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          ZListTile(title: '已刷新 $_count 次', subtitle: '下拉顶部触发刷新'),
        ],
      ),
    );
  }
}

class _ZCityPickerPreview extends StatelessWidget {
  const _ZCityPickerPreview();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(ZSpacing.s2),
      child: ZCityPicker(
        domesticCities: [
          ZCityOption(code: 'BJS', name: '北京', groupKey: 'B'),
          ZCityOption(code: 'HGH', name: '杭州', groupKey: 'H'),
          ZCityOption(code: 'SHA', name: '上海', groupKey: 'S'),
        ],
        hotCities: [
          ZCityOption(code: 'HGH', name: '杭州', groupKey: 'H'),
          ZCityOption(code: 'SHA', name: '上海', groupKey: 'S'),
        ],
      ),
    );
  }
}

class _ZTravelSearchPreview extends StatefulWidget {
  const _ZTravelSearchPreview();

  @override
  State<_ZTravelSearchPreview> createState() => _ZTravelSearchPreviewState();
}

class _ZTravelSearchPreviewState extends State<_ZTravelSearchPreview> {
  String _origin = '杭州';
  String _dest = '北京';
  bool _biz = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(ZSpacing.s4),
      child: Center(
        child: ZTravelSearchCard(
          origin: _origin,
          destination: _dest,
          dateLabel: '12月28日 周一',
          isBusiness: _biz,
          onTripTypeChanged: (v) => setState(() => _biz = v),
          modes: const ['单程', '往返', '多程'],
          onSwap: () => setState(() {
            final t = _origin;
            _origin = _dest;
            _dest = t;
          }),
          onSearch: () => showZToast(context, '$_origin → $_dest'),
        ),
      ),
    );
  }
}
