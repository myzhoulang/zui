import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';
import 'package:zui_benchmarks/zui_benchmarks.dart';

const String _kOutPath = String.fromEnvironment('ZUI_PERF_OUT');
const String _kFilter = String.fromEnvironment('ZUI_PERF_FILTER');

const Color _kPrimaryGreen = Color(0xFF1EAD6F);
const Color _kPrimaryBlue = Color(0xFF5373DB);

class _BenchHost extends StatelessWidget {
  const _BenchHost({
    required this.themeController,
    required this.scopeKey,
    required this.child,
    this.mediaQueryNotifier,
  });

  final ZThemeController themeController;
  final GlobalKey scopeKey;
  final Widget child;
  final ValueNotifier<MediaQueryData>? mediaQueryNotifier;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: themeController.toMaterialTheme(),
          locale: ZLocaleController.zhCN,
          supportedLocales: ZLocaleController.supported,
          localizationsDelegates: ZLocalizations.localizationsDelegates,
          builder: mediaQueryNotifier == null
              ? null
              : (context, appChild) => ValueListenableBuilder<MediaQueryData>(
                    valueListenable: mediaQueryNotifier!,
                    child: appChild,
                    builder: (context, data, cachedChild) => MediaQuery(
                      data: data,
                      child: cachedChild!,
                    ),
                  ),
          home: Scaffold(
            body: KeyedSubtree(
              key: scopeKey,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

void main() {
  final results = <String, Map<String, int>>{};

  void configureViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  tearDownAll(() {
    if (_kOutPath.isNotEmpty) {
      final git = readGitIdentity();
      final report = PerfReport(
        generatedAt: DateTime.now().toUtc().toIso8601String(),
        gitCommit: git.commit,
        gitDirty: git.dirty,
        structural: results,
      );
      report.writeToFile(_kOutPath);
    }
  });

  group('Layer 1A: Component structural & rebuild benchmarks', () {
    testWidgets('component/z_base_button_grid_50', (tester) async {
      const id = 'component/z_base_button_grid_50';
      if (!matchesPerfFilter(id, _kFilter)) return;
      configureViewport(tester);

      final theme = ZThemeController(primaryColor: _kPrimaryGreen);
      addTearDown(theme.dispose);
      final scopeKey = GlobalKey();
      var taps = 0;

      await tester.pumpWidget(
        _BenchHost(
          themeController: theme,
          scopeKey: scopeKey,
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List<Widget>.generate(50, (i) {
                final type = switch (i % 4) {
                  0 => ZBaseButtonType.primary,
                  1 => ZBaseButtonType.defaultType,
                  2 => ZBaseButtonType.dashed,
                  _ => ZBaseButtonType.text,
                };
                return ZBaseButton(
                  label: '按钮 $i',
                  type: type,
                  disabled: i % 10 == 9,
                  onPressed: () => taps++,
                );
              }),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scope = scopeKey.currentContext! as Element;
      final snapshot = inspectSubtree(scope);

      final themeSwitchRebuilds = await countRebuilds(
        () async {
          unawaited(theme.setPrimaryColor(_kPrimaryBlue));
          await tester.pump();
        },
        scope: scope,
      );

      final darkModeRebuilds = await countRebuilds(
        () async {
          unawaited(theme.toggleBrightness());
          await tester.pump();
        },
        scope: scope,
      );

      final singleTapRebuilds = await countRebuilds(
        () async {
          await tester.tap(find.text('按钮 0'));
          await tester.pumpAndSettle();
        },
        scope: scope,
      );
      expect(taps, 1);

      results[id] = snapshot.toMetricMap(
        extra: <String, int>{
          'themeSwitchRebuilds': themeSwitchRebuilds,
          'darkModeToggleRebuilds': darkModeRebuilds,
          'singleTapRebuilds': singleTapRebuilds,
        },
      );
    });

    testWidgets('component/z_tag_grid_50', (tester) async {
      const id = 'component/z_tag_grid_50';
      if (!matchesPerfFilter(id, _kFilter)) return;
      configureViewport(tester);

      final theme = ZThemeController(primaryColor: _kPrimaryGreen);
      addTearDown(theme.dispose);
      final scopeKey = GlobalKey();

      await tester.pumpWidget(
        _BenchHost(
          themeController: theme,
          scopeKey: scopeKey,
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List<Widget>.generate(50, (i) {
                final color = ZTagColor.values[i % ZTagColor.values.length];
                final variant =
                    ZTagVariant.values[i % ZTagVariant.values.length];
                return ZTag(
                  label: '标签 $i',
                  color: color,
                  variant: variant,
                  closable: i % 5 == 0,
                  onClose: i % 5 == 0 ? () {} : null,
                );
              }),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scope = scopeKey.currentContext! as Element;
      final snapshot = inspectSubtree(scope);

      final themeSwitchRebuilds = await countRebuilds(
        () async {
          unawaited(theme.setPrimaryColor(_kPrimaryBlue));
          await tester.pump();
        },
        scope: scope,
      );

      results[id] = snapshot.toMetricMap(
        extra: <String, int>{
          'themeSwitchRebuilds': themeSwitchRebuilds,
        },
      );
    });

    testWidgets('component/z_filter_chip_group_40', (tester) async {
      const id = 'component/z_filter_chip_group_40';
      if (!matchesPerfFilter(id, _kFilter)) return;
      configureViewport(tester);

      final theme = ZThemeController(primaryColor: _kPrimaryGreen);
      addTearDown(theme.dispose);
      final scopeKey = GlobalKey();
      final selected = ValueNotifier<Set<int>>(<int>{0, 3, 7});
      addTearDown(selected.dispose);

      await tester.pumpWidget(
        _BenchHost(
          themeController: theme,
          scopeKey: scopeKey,
          child: ValueListenableBuilder<Set<int>>(
            valueListenable: selected,
            builder: (context, active, _) => SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List<Widget>.generate(40, (i) {
                  return ZFilterChip(
                    label: '筛选 $i',
                    selected: active.contains(i),
                    onTap: () {
                      final next = Set<int>.from(selected.value);
                      if (!next.add(i)) {
                        next.remove(i);
                      }
                      selected.value = next;
                    },
                  );
                }),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scope = scopeKey.currentContext! as Element;
      final snapshot = inspectSubtree(scope);

      final singleSelectionRebuilds = await countRebuilds(
        () async {
          await tester.tap(find.text('筛选 1'));
          await tester.pumpAndSettle();
        },
        scope: scope,
      );

      final themeSwitchRebuilds = await countRebuilds(
        () async {
          unawaited(theme.setPrimaryColor(_kPrimaryBlue));
          await tester.pump();
        },
        scope: scope,
      );

      results[id] = snapshot.toMetricMap(
        extra: <String, int>{
          'singleSelectionRebuilds': singleSelectionRebuilds,
          'themeSwitchRebuilds': themeSwitchRebuilds,
        },
      );
    });

    testWidgets('component/z_list_tile_list_50', (tester) async {
      const id = 'component/z_list_tile_list_50';
      if (!matchesPerfFilter(id, _kFilter)) return;
      configureViewport(tester);

      final theme = ZThemeController(primaryColor: _kPrimaryGreen);
      addTearDown(theme.dispose);
      final scopeKey = GlobalKey();

      await tester.pumpWidget(
        _BenchHost(
          themeController: theme,
          scopeKey: scopeKey,
          child: ListView.builder(
            itemCount: 50,
            itemBuilder: (context, i) => ZListTile(
              title: '行程审批项 #$i',
              subtitle: '杭州东 → 北京南 · 差旅标准内',
              leading: const Icon(Icons.train_outlined),
              tag: ZTag(
                label: i.isEven ? '差规内' : '待审批',
                color: i.isEven ? ZTagColor.success : ZTagColor.warning,
              ),
              isLink: true,
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scope = scopeKey.currentContext! as Element;
      final snapshot = inspectSubtree(scope);

      final scrollRebuilds = await countRebuilds(
        () async {
          await tester.drag(find.byType(ListView), const Offset(0, -600));
          await tester.pumpAndSettle();
        },
        scope: scope,
      );

      final themeSwitchRebuilds = await countRebuilds(
        () async {
          unawaited(theme.setPrimaryColor(_kPrimaryBlue));
          await tester.pump();
        },
        scope: scope,
      );

      results[id] = snapshot.toMetricMap(
        extra: <String, int>{
          'scrollRebuilds': scrollRebuilds,
          'themeSwitchRebuilds': themeSwitchRebuilds,
        },
      );
    });

    testWidgets('component/z_bottom_bar_media_query', (tester) async {
      const id = 'component/z_bottom_bar_media_query';
      if (!matchesPerfFilter(id, _kFilter)) return;
      configureViewport(tester);

      final theme = ZThemeController(primaryColor: _kPrimaryGreen);
      addTearDown(theme.dispose);
      final scopeKey = GlobalKey();
      final mediaQuery = ValueNotifier<MediaQueryData>(
        const MediaQueryData(size: Size(390, 844)),
      );
      addTearDown(mediaQuery.dispose);

      await tester.pumpWidget(
        _BenchHost(
          themeController: theme,
          scopeKey: scopeKey,
          mediaQueryNotifier: mediaQuery,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ZBottomBar(
              iconActions: <ZBottomBarIconAction>[
                ZBottomBarIconAction(
                  icon: const Icon(Icons.support_agent_outlined),
                  label: '客服',
                  onTap: () {},
                ),
                ZBottomBarIconAction(
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: '明细',
                  badge: '2',
                  onTap: () {},
                ),
              ],
              priceLabel: '预估总额',
              price: '538',
              secondaryLabel: '暂存',
              onSecondaryPressed: () {},
              primaryLabel: '提交申请',
              onPrimaryPressed: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scope = scopeKey.currentContext! as Element;
      final snapshot = inspectSubtree(scope);

      // Keyboard inset changes while bottom viewPadding stays 0 (PR #9 target).
      final viewInsetsChangeRebuilds = await countRebuilds(
        () async {
          mediaQuery.value = const MediaQueryData(
            size: Size(390, 844),
            viewInsets: EdgeInsets.only(bottom: 300),
          );
          await tester.pump();
        },
        scope: scope,
      );

      // Safe-area bottom padding changes.
      final viewPaddingChangeRebuilds = await countRebuilds(
        () async {
          mediaQuery.value = const MediaQueryData(
            size: Size(390, 844),
            viewPadding: EdgeInsets.only(bottom: 34),
            padding: EdgeInsets.only(bottom: 34),
          );
          await tester.pump();
        },
        scope: scope,
      );

      results[id] = snapshot.toMetricMap(
        extra: <String, int>{
          'viewInsetsChangeRebuilds': viewInsetsChangeRebuilds,
          'viewPaddingChangeRebuilds': viewPaddingChangeRebuilds,
        },
      );
    });

    testWidgets('component/z_form_controls_30', (tester) async {
      const id = 'component/z_form_controls_30';
      if (!matchesPerfFilter(id, _kFilter)) return;
      configureViewport(tester);

      final theme = ZThemeController(primaryColor: _kPrimaryGreen);
      addTearDown(theme.dispose);
      final scopeKey = GlobalKey();
      final switches = ValueNotifier<List<bool>>(
        List<bool>.generate(10, (i) => i.isEven),
      );
      addTearDown(switches.dispose);

      await tester.pumpWidget(
        _BenchHost(
          themeController: theme,
          scopeKey: scopeKey,
          child: ValueListenableBuilder<List<bool>>(
            valueListenable: switches,
            builder: (context, values, _) => ListView(
              children: [
                for (var i = 0; i < 10; i++)
                  ZFormRow(
                    label: '开关项 $i',
                    trailing: ZSwitch(
                      value: values[i],
                      onChanged: (v) {
                        final next = List<bool>.from(values)..[i] = v;
                        switches.value = next;
                      },
                    ),
                  ),
                for (var i = 0; i < 10; i++)
                  ZCheckbox(
                    value: i.isEven,
                    label: '复选项 $i',
                    onChanged: (_) {},
                  ),
                for (var i = 0; i < 10; i++)
                  ZRadio<int>(
                    value: i,
                    groupValue: 0,
                    label: '单选项 $i',
                    onChanged: (_) {},
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scope = scopeKey.currentContext! as Element;
      final snapshot = inspectSubtree(scope);

      final singleToggleRebuilds = await countRebuilds(
        () async {
          await tester.tap(find.byType(ZSwitch).first);
          await tester.pumpAndSettle();
        },
        scope: scope,
      );

      final themeSwitchRebuilds = await countRebuilds(
        () async {
          unawaited(theme.setPrimaryColor(_kPrimaryBlue));
          await tester.pump();
        },
        scope: scope,
      );

      results[id] = snapshot.toMetricMap(
        extra: <String, int>{
          'singleToggleRebuilds': singleToggleRebuilds,
          'themeSwitchRebuilds': themeSwitchRebuilds,
        },
      );
    });

    testWidgets('component/z_tabs_and_tab_bar', (tester) async {
      const id = 'component/z_tabs_and_tab_bar';
      if (!matchesPerfFilter(id, _kFilter)) return;
      configureViewport(tester);

      final theme = ZThemeController(primaryColor: _kPrimaryGreen);
      addTearDown(theme.dispose);
      final scopeKey = GlobalKey();
      final activeTab = ValueNotifier<int>(0);
      addTearDown(activeTab.dispose);

      await tester.pumpWidget(
        _BenchHost(
          themeController: theme,
          scopeKey: scopeKey,
          child: ValueListenableBuilder<int>(
            valueListenable: activeTab,
            builder: (context, idx, _) => Column(
              children: [
                ZTabs(
                  activeIndex: idx,
                  onChange: (i) => activeTab.value = i,
                  tabs: List<ZTabPane>.generate(
                    6,
                    (i) => ZTabPane(
                      title: '标签$i',
                      badge: i == 1 ? '3' : null,
                      dot: i == 2,
                      content: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text('内容区 $i'),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                ZTabBar(
                  currentIndex: idx % 5,
                  onTap: (i) => activeTab.value = i,
                  items: const <ZTabBarItem>[
                    ZTabBarItem(label: '首页', icon: Icons.home_outlined),
                    ZTabBarItem(
                      label: '审批',
                      icon: Icons.fact_check_outlined,
                      badgeCount: 5,
                    ),
                    ZTabBarItem(
                      label: '消息',
                      icon: Icons.notifications_outlined,
                      dot: true,
                    ),
                    ZTabBarItem(label: '订单', icon: Icons.receipt_outlined),
                    ZTabBarItem(label: '我的', icon: Icons.person_outline),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scope = scopeKey.currentContext! as Element;
      final snapshot = inspectSubtree(scope);

      final tabSwitchRebuilds = await countRebuilds(
        () async {
          await tester.tap(find.text('标签1'));
          await tester.pumpAndSettle();
        },
        scope: scope,
      );

      final themeSwitchRebuilds = await countRebuilds(
        () async {
          unawaited(theme.setPrimaryColor(_kPrimaryBlue));
          await tester.pump();
        },
        scope: scope,
      );

      results[id] = snapshot.toMetricMap(
        extra: <String, int>{
          'tabSwitchRebuilds': tabSwitchRebuilds,
          'themeSwitchRebuilds': themeSwitchRebuilds,
        },
      );
    });

    testWidgets('component/z_swipe_cell_list_20', (tester) async {
      const id = 'component/z_swipe_cell_list_20';
      if (!matchesPerfFilter(id, _kFilter)) return;
      configureViewport(tester);

      final theme = ZThemeController(primaryColor: _kPrimaryGreen);
      addTearDown(theme.dispose);
      final groupController = ZSwipeCellGroupController();
      final scopeKey = GlobalKey();

      await tester.pumpWidget(
        _BenchHost(
          themeController: theme,
          scopeKey: scopeKey,
          child: ListView.builder(
            itemCount: 20,
            itemBuilder: (context, i) => ZSwipeCell(
              groupController: groupController,
              rightActions: <ZSwipeAction>[
                ZSwipeAction(
                  label: '收藏',
                  tone: ZSwipeActionTone.primary,
                  onPressed: () {},
                ),
                ZSwipeAction(
                  label: '删除',
                  tone: ZSwipeActionTone.danger,
                  onPressed: () {},
                ),
              ],
              child: ZListTile(
                title: '左滑记录 #$i',
                subtitle: '支持组级互斥收起',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scope = scopeKey.currentContext! as Element;
      final snapshot = inspectSubtree(scope);

      final themeSwitchRebuilds = await countRebuilds(
        () async {
          unawaited(theme.setPrimaryColor(_kPrimaryBlue));
          await tester.pump();
        },
        scope: scope,
      );

      results[id] = snapshot.toMetricMap(
        extra: <String, int>{
          'themeSwitchRebuilds': themeSwitchRebuilds,
        },
      );
    });

    testWidgets('component/z_notice_banner_static_vs_marquee', (tester) async {
      const id = 'component/z_notice_banner_static_vs_marquee';
      if (!matchesPerfFilter(id, _kFilter)) return;
      configureViewport(tester);

      final theme = ZThemeController(primaryColor: _kPrimaryGreen);
      addTearDown(theme.dispose);
      final scopeKey = GlobalKey();

      await tester.pumpWidget(
        _BenchHost(
          themeController: theme,
          scopeKey: scopeKey,
          child: const Column(
            children: [
              ZNoticeBanner(
                text: '静态通知条：差旅预订需提前 24 小时提交审批单。',
                tone: ZNoticeBannerTone.info,
                mode: ZNoticeBannerMode.wrapped,
              ),
              SizedBox(height: 12),
              ZNoticeBanner(
                text: '静态单行通知条：请核对乘车人证件号与发车时间后再支付。',
                tone: ZNoticeBannerTone.warning,
                mode: ZNoticeBannerMode.singleLine,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scope = scopeKey.currentContext! as Element;
      final snapshot = inspectSubtree(scope);
      results[id] = snapshot.toMetricMap();
    });

    testWidgets('component/z_skeleton_group_list', (tester) async {
      const id = 'component/z_skeleton_group_list';
      if (!matchesPerfFilter(id, _kFilter)) return;
      configureViewport(tester);

      final theme = ZThemeController(primaryColor: _kPrimaryGreen);
      addTearDown(theme.dispose);
      final scopeKey = GlobalKey();

      await tester.pumpWidget(
        _BenchHost(
          themeController: theme,
          scopeKey: scopeKey,
          child: const SingleChildScrollView(
            child: ZSkeletonGroup(
              preset: ZSkeletonPreset.listItem,
              count: 6,
              animate: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scope = scopeKey.currentContext! as Element;
      final snapshot = inspectSubtree(scope);
      results[id] = snapshot.toMetricMap();
    });

    testWidgets('component/z_travel_cards_20', (tester) async {
      const id = 'component/z_travel_cards_20';
      if (!matchesPerfFilter(id, _kFilter)) return;
      configureViewport(tester);

      final theme = ZThemeController(primaryColor: _kPrimaryGreen);
      addTearDown(theme.dispose);
      final scopeKey = GlobalKey();

      await tester.pumpWidget(
        _BenchHost(
          themeController: theme,
          scopeKey: scopeKey,
          child: ListView.builder(
            itemCount: 20,
            itemBuilder: (context, i) {
              if (i.isEven) {
                return Padding(
                  padding: const EdgeInsets.all(8),
                  child: ZJourneyCard(
                    departureTime: '08:00',
                    departureStation: '杭州东',
                    arrivalTime: '12:32',
                    arrivalStation: '北京南',
                    durationText: '4h32m',
                    carrierText: 'G${20 + i} 复兴号',
                    priceText: '¥538',
                    statusTag: const ZTag(
                      label: '差规内',
                      color: ZTagColor.success,
                    ),
                    onTap: () {},
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.all(8),
                child: ZApprovalCard(
                  title: '季度客户汇报出差 #$i',
                  statusLabel: '待审批',
                  metaItems: const <ZApprovalMetaItem>[
                    ZApprovalMetaItem(label: '申请人', value: '张三'),
                    ZApprovalMetaItem(label: '行程', value: '杭州 → 北京'),
                  ],
                  corporatePayText: '¥538',
                  approveLabel: '同意',
                  rejectLabel: '驳回',
                  onApprove: () {},
                  onReject: () {},
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scope = scopeKey.currentContext! as Element;
      final snapshot = inspectSubtree(scope);

      final scrollRebuilds = await countRebuilds(
        () async {
          await tester.drag(find.byType(ListView), const Offset(0, -600));
          await tester.pumpAndSettle();
        },
        scope: scope,
      );

      final themeSwitchRebuilds = await countRebuilds(
        () async {
          unawaited(theme.setPrimaryColor(_kPrimaryBlue));
          await tester.pump();
        },
        scope: scope,
      );

      results[id] = snapshot.toMetricMap(
        extra: <String, int>{
          'scrollRebuilds': scrollRebuilds,
          'themeSwitchRebuilds': themeSwitchRebuilds,
        },
      );
    });
  });
}
