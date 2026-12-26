import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  group('ZLocalizations & ZLocaleController', () {
    testWidgets('loads Chinese strings for zh_CN', (tester) async {
      late ZLocalizations l10n;
      await tester.pumpWidget(
        MaterialApp(
          locale: ZLocaleController.zhCN,
          supportedLocales: ZLocaleController.supported,
          localizationsDelegates: ZLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) {
              l10n = context.zL10n;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(l10n.themeSection, '主题切换');
      expect(l10n.localeSection, '语言切换');
      expect(l10n.chipCompliant, '差规标准');
      expect(l10n.buttonPrimary, '主按钮');
      expect(l10n.pickerSelectPrompt, '请选择');
      expect(l10n.pickerYearUnit, '年');
      expect(l10n.pickerMinuteUnit, '分');
      expect(l10n.keyboardSecurityTitle, '安全数字键盘');
      expect(l10n.passcodeSemanticLabel, '密码或验证码输入框');
      expect(l10n.stepperSemanticLabel, '步进器');
      expect(l10n.uploaderAdd, '上传');
      expect(l10n.cascaderPlaceholder, '请选择');
      expect(l10n.sliderSemanticLabel, '滑块');
      expect(l10n.rateStarsValue('4.5'), '4.5 星');
      expect(l10n.dropdownMenuClose, '收起菜单');
      expect(l10n.collapseExpanded, '已展开');
      expect(l10n.pullRefreshPulling, '下拉即可刷新…');
      expect(l10n.cityPickerTitle, '选择城市');
      expect(l10n.travelBusinessTrip, '因公出行');
      expect(l10n.privacyAgree, '同意并继续');
      expect(l10n.imageLoadFailed, '图片加载失败');
      expect(l10n.imagePreviewSemanticLabel, '图片预览');
      expect(l10n.backTopSemanticLabel, '返回顶部');
      expect(l10n.floatingPanelDragHandleSemantic, '拖拽调整面板高度');
      expect(l10n.textEllipsisExpand, '展开');
      expect(l10n.textEllipsisCollapse, '收起');
    });

    testWidgets('loads English strings for en_US', (tester) async {
      late ZLocalizations l10n;
      await tester.pumpWidget(
        MaterialApp(
          locale: ZLocaleController.enUS,
          supportedLocales: ZLocaleController.supported,
          localizationsDelegates: ZLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) {
              l10n = context.zL10n;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(l10n.themeSection, 'Theme');
      expect(l10n.localeSection, 'Language');
      expect(l10n.chipCompliant, 'Policy');
      expect(l10n.buttonPrimary, 'Primary');
      expect(l10n.pickerSelectPrompt, 'Select');
      expect(l10n.pickerYearUnit, '');
      expect(l10n.pickerMinuteUnit, '');
      expect(l10n.keyboardSecurityTitle, 'Secure Numeric Keyboard');
      expect(l10n.passcodeSemanticLabel, 'Passcode input');
      expect(l10n.stepperSemanticLabel, 'Stepper');
      expect(l10n.uploaderAdd, 'Upload');
      expect(l10n.cascaderPlaceholder, 'Please select');
      expect(l10n.sliderSemanticLabel, 'Slider');
      expect(l10n.rateStarsValue('4.5'), '4.5 stars');
      expect(l10n.dropdownMenuClose, 'Close menu');
      expect(l10n.collapseExpanded, 'Expanded');
      expect(l10n.pullRefreshPulling, 'Pull to refresh...');
      expect(l10n.cityPickerTitle, 'Select City');
      expect(l10n.travelBusinessTrip, 'Business');
      expect(l10n.privacyAgree, 'Agree & Continue');
      expect(l10n.imageLoadFailed, 'Image failed to load');
      expect(l10n.imagePreviewSemanticLabel, 'Image preview');
      expect(l10n.backTopSemanticLabel, 'Back to top');
      expect(l10n.floatingPanelDragHandleSemantic, 'Drag to resize panel');
      expect(l10n.textEllipsisExpand, 'Expand');
      expect(l10n.textEllipsisCollapse, 'Collapse');
    });

    testWidgets('context.zL10n falls back to Chinese when no delegate mounted',
        (tester) async {
      late ZLocalizations l10n;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              l10n = context.zL10n;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(l10n.themeSection, '主题切换');
      expect(l10n.buttonPrimary, '主按钮');
    });

    test('ZLocaleController parses code, toggles, and invokes onPersist',
        () async {
      final persisted = <Locale>[];
      final controller = ZLocaleController.fromLanguageCode(
        'en',
        onPersist: (locale) async => persisted.add(locale),
      );
      addTearDown(controller.dispose);

      expect(controller.value, ZLocaleController.enUS);

      await controller.toggle();
      expect(controller.value, ZLocaleController.zhCN);

      await controller.setLocale(ZLocaleController.enUS);
      expect(controller.value, ZLocaleController.enUS);
      expect(persisted, [ZLocaleController.zhCN, ZLocaleController.enUS]);

      final fallback = ZLocaleController.fromLanguageCode(null);
      addTearDown(fallback.dispose);
      expect(fallback.value, ZLocaleController.zhCN);
    });
  });
}
