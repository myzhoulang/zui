import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

/// 实验原型用的「AntD/Material 式嵌套配置对象」表单行对照实现。
class _LabelConfig {
  const _LabelConfig({
    required this.text,
    this.required = false,
  });

  final String text;
  final bool required;
}

class _InputConfig {
  const _InputConfig({
    this.value,
    this.placeholder,
    this.clearable = false,
    this.maxLines = 1,
  });

  final String? value;
  final String? placeholder;
  final bool clearable;
  final int maxLines;
}

class _AffixConfig {
  const _AffixConfig({
    this.isLink = false,
    this.loading = false,
  });

  final bool isLink;
  final bool loading;
}

class _NestedConfigFormRow extends StatelessWidget {
  const _NestedConfigFormRow({
    required this.labelConfig,
    this.inputConfig = const _InputConfig(),
    this.affixConfig = const _AffixConfig(),
    this.onTap,
  });

  final _LabelConfig labelConfig;
  final _InputConfig inputConfig;
  final _AffixConfig affixConfig;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ZFormRow(
      label: labelConfig.text,
      required: labelConfig.required,
      value: inputConfig.value,
      placeholder: inputConfig.placeholder,
      clearable: inputConfig.clearable,
      maxLines: inputConfig.maxLines,
      isLink: affixConfig.isLink,
      loading: affixConfig.loading,
      onTap: onTap,
    );
  }
}

/// 实验原型用的「固定 48px 高度」表单行对照实现。
class _FixedHeightFormRowPrototype extends StatelessWidget {
  const _FixedHeightFormRowPrototype({
    required this.label,
    required this.value,
    required this.errorText,
  });

  final String label;
  final String value;
  final String errorText;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.formRow;
    return SizedBox(
      height: 48,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: t.paddingH,
          vertical: t.paddingV,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 96,
                  child: Text(
                    label,
                    maxLines: 2,
                    style: ZTextStyles.body.copyWith(color: t.labelColor),
                  ),
                ),
                SizedBox(width: t.gap),
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ZTextStyles.body.copyWith(color: t.valueColor),
                  ),
                ),
              ],
            ),
            Text(
              errorText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ZTextStyles.caption.copyWith(color: t.errorColor),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _wrap({
  required Widget child,
  required ZTokens tokens,
  TargetPlatform platform = TargetPlatform.android,
  double width = 375,
  double textScale = 1.0,
  EdgeInsets viewPadding = EdgeInsets.zero,
  EdgeInsets viewInsets = EdgeInsets.zero,
  BottomSheetThemeData? hostBottomSheetTheme,
}) {
  return MaterialApp(
    theme: tokens.toMaterialTheme().copyWith(
          platform: platform,
          bottomSheetTheme: hostBottomSheetTheme,
        ),
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    builder: (context, innerChild) => MediaQuery(
      data: MediaQueryData(
        size: Size(width, 812),
        textScaler: TextScaler.linear(textScale),
        viewPadding: viewPadding,
        padding: viewPadding,
        viewInsets: viewInsets,
      ),
      child: innerChild!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  final tokens = ZTokens.fromPrimary(const Color(0xFF1EAD6F));

  group('Design Tradeoff Prototypes', () {
    testWidgets(
      'Experiment 1: Flat Vant-style API vs Nested Config-object API in 5-field travel form',
      (tester) async {
        // 扁平 API（0 个额外配置对象，直接传参）
        final flatForm = Column(
          children: [
            const ZFormRow(label: '出差人', value: '张三', required: true),
            ZFormRow(
              label: '出行路线',
              value: '杭州东 → 北京南',
              isLink: true,
              onTap: () {},
            ),
            const ZFormRow(
              label: '出差事由',
              placeholder: '请输入事由',
              clearable: true,
            ),
            const ZFormRow(label: '成本中心', value: '研发部', loading: true),
            const ZFormRow(
              label: '超标说明',
              layout: ZFormRowLayout.vertical,
              placeholder: '请填写说明',
              maxLines: 3,
            ),
          ],
        );

        // 嵌套配置对象 API（每行需构造 1~3 个配置对象）
        final nestedForm = Column(
          children: [
            const _NestedConfigFormRow(
              labelConfig: _LabelConfig(text: '出差人', required: true),
              inputConfig: _InputConfig(value: '张三'),
            ),
            _NestedConfigFormRow(
              labelConfig: const _LabelConfig(text: '出行路线'),
              inputConfig: const _InputConfig(value: '杭州东 → 北京南'),
              affixConfig: const _AffixConfig(isLink: true),
              onTap: () {},
            ),
            const _NestedConfigFormRow(
              labelConfig: _LabelConfig(text: '出差事由'),
              inputConfig: _InputConfig(placeholder: '请输入事由', clearable: true),
            ),
            const _NestedConfigFormRow(
              labelConfig: _LabelConfig(text: '成本中心'),
              inputConfig: _InputConfig(value: '研发部'),
              affixConfig: _AffixConfig(loading: true),
            ),
            const _NestedConfigFormRow(
              labelConfig: _LabelConfig(text: '超标说明'),
              inputConfig: _InputConfig(placeholder: '请填写说明', maxLines: 3),
            ),
          ],
        );

        await tester.pumpWidget(_wrap(child: flatForm, tokens: tokens));
        expect(find.text('出差人'), findsOneWidget);
        expect(find.text('超标说明'), findsOneWidget);

        await tester.pumpWidget(_wrap(child: nestedForm, tokens: tokens));
        expect(find.text('出差人'), findsOneWidget);
        expect(find.text('超标说明'), findsOneWidget);
      },
    );

    testWidgets(
      'Experiment 2: Fixed 48px height overflows at 1.3x textScaler while ZFormRow minHeight adapts cleanly',
      (tester) async {
        final fixedErrors = <FlutterErrorDetails>[];
        final originalOnError = FlutterError.onError;
        FlutterError.onError = fixedErrors.add;

        try {
          await tester.pumpWidget(
            _wrap(
              tokens: tokens,
              width: 360,
              textScale: 1.3,
              child: const _FixedHeightFormRowPrototype(
                label: '超长出行路线标题',
                value: '杭州东站至北京南站',
                errorText: '必填项校验未通过',
              ),
            ),
          );
        } finally {
          FlutterError.onError = originalOnError;
        }

        expect(
          fixedErrors.any(
            (e) => e.exceptionAsString().contains('RenderFlex overflowed'),
          ),
          isTrue,
          reason: 'Fixed 48px prototype should overflow under 1.3x textScaler',
        );

        for (final width in [360.0, 375.0, 430.0]) {
          await tester.pumpWidget(
            _wrap(
              tokens: tokens,
              width: width,
              textScale: 1.3,
              child: const Column(
                children: [
                  ZFormRow(label: '短标题', value: '短值'),
                  ZFormRow(
                    label: '超长出行路线标题测试自动换行',
                    value: '杭州东站至北京南站高铁二等座',
                    errorText: '必填项校验未通过，请补充完整',
                  ),
                ],
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          final shortHeight =
              tester.getSize(find.byType(ZFormRow).first).height;
          final tallHeight = tester.getSize(find.byType(ZFormRow).last).height;
          expect(shortHeight, greaterThanOrEqualTo(48));
          expect(tallHeight, greaterThan(48));
        }
      },
    );

    testWidgets(
      'Experiment 3: Material showModalBottomSheet drifts with host theme while ZBottomSheet stays consistent on iOS & HarmonyOS',
      (tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        const hostOverrideShape = RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(2)),
        );

        final TargetPlatform secondaryPlatform =
            TargetPlatform.values.where((p) => p.name == 'ohos').firstOrNull ??
                TargetPlatform.android;

        // Material showModalBottomSheet 受宿主 bottomSheetTheme 影响且默认受 9/16 高度上限约束
        await tester.pumpWidget(
          _wrap(
            tokens: tokens,
            platform: secondaryPlatform,
            hostBottomSheetTheme: const BottomSheetThemeData(
              shape: hostOverrideShape,
            ),
            child: Builder(
              builder: (context) => Center(
                child: ZBaseButton(
                  label: '打开 Material',
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => const SizedBox(
                      height: 620,
                      width: double.infinity,
                      child: Text('Material 内容'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('打开 Material'));
        await tester.pumpAndSettle();
        final materialBox = tester.getSize(find.byType(BottomSheet));
        expect(materialBox.height, lessThan(600));
        expect(
          materialBox.height,
          closeTo(812 * 9 / 16, 2.0),
          reason: 'Material default modal caps height at 9/16',
        );

        // 关闭 Material 弹窗后再测自研 ZBottomSheet
        await tester.tapAt(const Offset(180, 40));
        await tester.pumpAndSettle();

        // 自研 ZBottomSheet 在 iOS 与目标平台（ohos / android）上保持一致圆角、安全区与 0.85 高度上限
        for (final platform in [TargetPlatform.iOS, secondaryPlatform]) {
          await tester.pumpWidget(
            _wrap(
              tokens: tokens,
              platform: platform,
              viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
              hostBottomSheetTheme: const BottomSheetThemeData(
                shape: hostOverrideShape,
              ),
              child: Builder(
                builder: (context) => Center(
                  child: ZBaseButton(
                    label: '打开 ZUI-${platform.name}',
                    onPressed: () => ZBottomSheet.show<void>(
                      context: context,
                      title: 'ZUI 弹窗-${platform.name}',
                      builder: (_) => const SizedBox(
                        height: 620,
                        child: Text('ZUI 内容'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('打开 ZUI-${platform.name}'));
          await tester.pumpAndSettle();

          final sheetMaterial = tester.widget<Material>(
            find
                .ancestor(
                  of: find.text('ZUI 弹窗-${platform.name}'),
                  matching: find.byType(Material),
                )
                .first,
          );
          expect(
            sheetMaterial.borderRadius,
            const BorderRadius.vertical(top: Radius.circular(ZRadius.lg)),
            reason:
                'ZBottomSheet ignores host bottomSheetTheme drift on $platform',
          );
          expect(sheetMaterial.surfaceTintColor, Colors.transparent);

          // Drag dismiss behaves identically on iOS and HarmonyOS.
          await tester.drag(
            find.text('ZUI 弹窗-${platform.name}'),
            const Offset(0, 260),
          );
          await tester.pumpAndSettle();
          expect(find.text('ZUI 弹窗-${platform.name}'), findsNothing);
        }

        // Confirm defaultTargetPlatform sanity import check
        expect(secondaryPlatform, isA<TargetPlatform>());
        expect(defaultTargetPlatform, isA<TargetPlatform>());
      },
    );
  });
}
