import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  group('ZTokens & ZThemeController', () {
    test('fromPrimary preserves exact primary and derives companion tokens',
        () {
      const green = Color(0xFF1EAD6F);
      const blue = Color(0xFF5373DB);
      final greenTokens = ZTokens.fromPrimary(green);
      final blueTokens = ZTokens.fromPrimary(blue);

      expect(greenTokens.primary, green);
      expect(blueTokens.primary, blue);
      expect(greenTokens.primaryHover, isNot(green));
      expect(greenTokens.primarySoft, isNot(green));
      expect(greenTokens.primaryBadgeSoft, isNot(blueTokens.primaryBadgeSoft));
      expect(greenTokens.headerGradient.colors[1], green);
      expect(greenTokens.disabledBg, isNot(greenTokens.bgPage));
      expect(greenTokens.disabledBg, isNot(greenTokens.surface));
      expect(greenTokens.disabledText, greenTokens.textPlaceholder);
      expect(greenTokens.skeleton, greenTokens.border);
    });

    test('fromPrimary auto-selects contrasting onPrimary foreground', () {
      final darkSeed = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
      final brightSeed = ZTokens.fromPrimary(const Color(0xFFFAAD14));

      expect(darkSeed.onPrimary, const Color(0xFFFFFFFF));
      expect(brightSeed.onPrimary, const Color(0xFF1F2329));
    });

    test('fromPrimary supports dark brightness and explicit overrides', () {
      const primary = Color(0xFF722ED1);
      const customHover = Color(0xFF531DAB);
      const customDanger = Color(0xFFD4380D);
      const customGradientEnd = Color(0xFFB37FEB);
      const customOnPrimary = Color(0xFFFFFBE6);

      final darkTokens = ZTokens.fromPrimary(
        primary,
        brightness: Brightness.dark,
        primaryHover: customHover,
        danger: customDanger,
        headerGradientEnd: customGradientEnd,
        onPrimaryOverride: customOnPrimary,
      );

      expect(darkTokens.brightness, Brightness.dark);
      expect(darkTokens.primary, primary);
      expect(darkTokens.primaryHover, customHover);
      expect(darkTokens.danger, customDanger);
      expect(darkTokens.headerGradientEnd, customGradientEnd);
      expect(darkTokens.onPrimary, customOnPrimary);
      expect(
        darkTokens.bgPage,
        isNot(ZTokens.fromPrimary(primary).bgPage),
      );
    });

    test('equality, copyWith, and lerp work consistently', () {
      final a = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
      final aCopy = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
      final b = ZTokens.fromPrimary(const Color(0xFF5373DB));

      expect(a, equals(aCopy));
      expect(a.hashCode, equals(aCopy.hashCode));
      expect(a, isNot(equals(b)));

      final copied = a.copyWith(primary: const Color(0xFF722ED1));
      expect(copied.primary, const Color(0xFF722ED1));
      expect(copied.bgPage, a.bgPage);

      final mid = a.lerp(b, 0.5);
      expect(mid.primary, isNot(a.primary));
      expect(mid.primary, isNot(b.primary));
    });

    test(
        'precomputed derived colors match baseline formulas across fromPrimary, const fallback, copyWith, and lerp',
        () {
      const green = Color(0xFF1EAD6F);
      const purple = Color(0xFF722ED1);

      for (final brightness in Brightness.values) {
        final tokens = ZTokens.fromPrimary(green, brightness: brightness);

        expect(
          tokens.primaryBadgeSoft,
          Color.lerp(tokens.surface, tokens.primary, 0.28)!,
        );
        expect(
          tokens.warningSoft,
          Color.lerp(tokens.surface, tokens.warning, 0.10)!,
        );
        expect(
          tokens.successSoft,
          Color.lerp(tokens.surface, tokens.success, 0.10)!,
        );
        expect(
          tokens.disabledBg,
          Color.lerp(tokens.bgPage, tokens.textPrimary, 0.04)!,
        );
      }

      // Direct const ZTokens(...) fallback produces identical derived colors
      // and compares equal to an equivalent precomputed instance.
      const constFallback = ZTokens(
        primary: Color(0xFF1EAD6F),
        primaryHover: Color(0xFF168354),
        primarySoft: Color(0xFFE8F7F0),
        danger: Color(0xFFEB3B3B),
        dangerSoft: Color(0xFFFDECEC),
        warning: Color(0xFFFF8F1F),
        success: Color(0xFF22C655),
        price: Color(0xFFFF5533),
        textPrimary: Color(0xFF1F2329),
        textSecondary: Color(0xFF646A73),
        textTertiary: Color(0xFF8F959E),
        textPlaceholder: Color(0xFFBBBFC4),
        bgPage: Color(0xFFF5F6F8),
        surface: Color(0xFFFFFFFF),
        border: Color(0xFFEAECF0),
        headerGradientStart: Color(0xFF168354),
        headerGradientMid: Color(0xFF1EAD6F),
        headerGradientEnd: Color(0xFF83D2B0),
      );
      final precomputedEquivalent = ZTokens(
        primary: constFallback.primary,
        primaryHover: constFallback.primaryHover,
        primarySoft: constFallback.primarySoft,
        danger: constFallback.danger,
        dangerSoft: constFallback.dangerSoft,
        warning: constFallback.warning,
        success: constFallback.success,
        price: constFallback.price,
        textPrimary: constFallback.textPrimary,
        textSecondary: constFallback.textSecondary,
        textTertiary: constFallback.textTertiary,
        textPlaceholder: constFallback.textPlaceholder,
        bgPage: constFallback.bgPage,
        surface: constFallback.surface,
        border: constFallback.border,
        headerGradientStart: constFallback.headerGradientStart,
        headerGradientMid: constFallback.headerGradientMid,
        headerGradientEnd: constFallback.headerGradientEnd,
        primaryBadgeSoft:
            Color.lerp(constFallback.surface, constFallback.primary, 0.28)!,
        warningSoft:
            Color.lerp(constFallback.surface, constFallback.warning, 0.10)!,
        successSoft:
            Color.lerp(constFallback.surface, constFallback.success, 0.10)!,
        disabledBg:
            Color.lerp(constFallback.bgPage, constFallback.textPrimary, 0.04)!,
      );
      expect(constFallback, equals(precomputedEquivalent));
      expect(constFallback.hashCode, equals(precomputedEquivalent.hashCode));

      // copyWith recomputes derived colors when their input colors change.
      final base = ZTokens.fromPrimary(green);
      final updated = base.copyWith(
        primary: purple,
        warning: const Color(0xFFD48806),
        success: const Color(0xFF389E0D),
        surface: const Color(0xFFFAFAFA),
        bgPage: const Color(0xFFECEFF4),
        textPrimary: const Color(0xFF111827),
      );
      expect(
        updated.primaryBadgeSoft,
        Color.lerp(updated.surface, updated.primary, 0.28)!,
      );
      expect(
        updated.warningSoft,
        Color.lerp(updated.surface, updated.warning, 0.10)!,
      );
      expect(
        updated.successSoft,
        Color.lerp(updated.surface, updated.success, 0.10)!,
      );
      expect(
        updated.disabledBg,
        Color.lerp(updated.bgPage, updated.textPrimary, 0.04)!,
      );

      // Explicit overrides on derived fields are preserved and affect equality.
      const customBadgeSoft = Color(0xFFABCDEF);
      final overridden = base.copyWith(primaryBadgeSoft: customBadgeSoft);
      expect(overridden.primaryBadgeSoft, customBadgeSoft);
      expect(overridden, isNot(equals(base)));

      // lerp interpolates all precomputed fields cleanly across t.
      final darkPurple =
          ZTokens.fromPrimary(purple, brightness: Brightness.dark);
      for (final t in const [0.0, 0.25, 0.5, 0.75, 1.0]) {
        final lerped = base.lerp(darkPurple, t);
        expect(
          lerped.primaryBadgeSoft,
          Color.lerp(base.primaryBadgeSoft, darkPurple.primaryBadgeSoft, t)!,
        );
        expect(
          lerped.warningSoft,
          Color.lerp(base.warningSoft, darkPurple.warningSoft, t)!,
        );
        expect(
          lerped.successSoft,
          Color.lerp(base.successSoft, darkPurple.successSoft, t)!,
        );
        expect(
          lerped.disabledBg,
          Color.lerp(base.disabledBg, darkPurple.disabledBg, t)!,
        );
        // Verify 32-bit ARGB matches the baseline formula evaluated on lerped inputs.
        expect(
          lerped.primaryBadgeSoft.toARGB32(),
          Color.lerp(lerped.surface, lerped.primary, 0.28)!.toARGB32(),
        );
        expect(
          lerped.warningSoft.toARGB32(),
          Color.lerp(lerped.surface, lerped.warning, 0.10)!.toARGB32(),
        );
        expect(
          lerped.successSoft.toARGB32(),
          Color.lerp(lerped.surface, lerped.success, 0.10)!.toARGB32(),
        );
        expect(
          lerped.disabledBg.toARGB32(),
          Color.lerp(lerped.bgPage, lerped.textPrimary, 0.04)!.toARGB32(),
        );
      }
    });

    test(
        'toMaterialTheme mounts ZTokens and preserves exact ColorScheme primary',
        () {
      const customPrimary = Color(0xFF722ED1);
      final tokens = ZTokens.fromPrimary(
        customPrimary,
        brightness: Brightness.dark,
      );
      final theme = tokens.toMaterialTheme();

      expect(theme.extension<ZTokens>(), tokens);
      expect(theme.colorScheme.primary, customPrimary);
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.brightness, Brightness.dark);
    });

    test('component tokens dynamically follow any primary color', () {
      final t = ZTokens.fromPrimary(const Color(0xFF722ED1));
      expect(t.button.heightSm, 32);
      expect(t.button.heightMd, 40);
      expect(t.button.heightLg, 48);
      expect(t.button.primaryBg, t.primary);
      expect(t.filterChip.height, 24);
      expect(t.filterChip.selectedBg, t.primary);
      expect(t.tabs.height, 44);
      expect(t.tabs.indicator, t.primary);
      expect(t.toast.bg, ZTokens.pureDark.withValues(alpha: 0.78));
      expect(t.toast.text, ZTokens.pureLight);
      expect(t.toast.radius, ZRadius.md);
      expect(t.tag.primarySolidBg, t.primary);
      expect(t.tag.primarySolidText, t.onPrimary);
      expect(t.tag.minTouchTarget, 44);
      expect(t.form.groupBg, t.surface);
      expect(t.form.groupRadius, ZRadius.lg);
      expect(t.form.headerColor, t.textSecondary);
      expect(t.form.footerColor, t.textTertiary);
      expect(t.formRow.minHeight, 48);
      expect(t.formRow.loadingIndicatorColor, t.primary);
      expect(t.formRow.counterColor, t.textTertiary);
      expect(t.formRow.counterLimitColor, t.danger);
      expect(t.picker.itemExtent, 44);
      expect(t.picker.selectedTextColor, t.textPrimary);
      expect(t.picker.fadeColor, t.surface);
      expect(t.numberKeyboard.keyMinHeight, greaterThanOrEqualTo(44));
      expect(t.numberKeyboard.confirmBg, t.primary);
      expect(t.numberKeyboard.confirmTextColor, t.onPrimary);
      expect(t.passcodeInput.cellMinHeight, greaterThanOrEqualTo(44));
      expect(t.passcodeInput.focusedBorderColor, t.primary);
      expect(t.bottomSheet.radius, ZRadius.lg);
      expect(t.bottomSheet.confirmTextColor, t.primary);
      expect(t.bottomSheet.scrim, ZTokens.scrim);
    });

    test('new component tokens maintain contrast across 3 primaries and modes',
        () {
      const green = Color(0xFF1EAD6F);
      const blue = Color(0xFF5373DB);
      const brightYellow = Color(0xFFFADB14);

      for (final brightness in Brightness.values) {
        final greenTokens = ZTokens.fromPrimary(green, brightness: brightness);
        final blueTokens = ZTokens.fromPrimary(blue, brightness: brightness);
        final yellowTokens =
            ZTokens.fromPrimary(brightYellow, brightness: brightness);

        expect(greenTokens.onPrimary, const Color(0xFFFFFFFF));
        expect(blueTokens.onPrimary, const Color(0xFFFFFFFF));
        expect(yellowTokens.onPrimary, const Color(0xFF1F2329));

        expect(greenTokens.tag.primarySolidText, const Color(0xFFFFFFFF));
        expect(blueTokens.tag.primarySolidText, const Color(0xFFFFFFFF));
        expect(yellowTokens.tag.primarySolidText, const Color(0xFF1F2329));

        // High-luminance primary in light mode must darken soft/outlined text.
        if (brightness == Brightness.light) {
          expect(
            yellowTokens.tag.primarySoftText.computeLuminance(),
            lessThan(brightYellow.computeLuminance()),
          );
          expect(
            yellowTokens.tag.primaryOutlinedText.computeLuminance(),
            lessThan(brightYellow.computeLuminance()),
          );
        }

        for (final t in [greenTokens, blueTokens, yellowTokens]) {
          expect(t.tag.dangerSolidText, ZTokens.contrastOn(t.danger));
          expect(t.tag.successSolidText, ZTokens.contrastOn(t.success));
          expect(t.tag.warningSolidText, ZTokens.contrastOn(t.warning));
          expect(t.tag.priceSolidText, ZTokens.contrastOn(t.price));
          expect(t.formRow.minHeight, greaterThanOrEqualTo(44));
          expect(t.bottomSheet.headerMinHeight, greaterThanOrEqualTo(44));
          expect(t.bottomSheet.actionMinHeight, greaterThanOrEqualTo(44));
          expect(t.appBar.minHeight, 48);
          expect(t.appBar.minHeightWithSubtitle, 60);
          expect(t.appBar.primaryForeground, ZTokens.contrastOn(t.primary));
          expect(t.appBar.badgeText, ZTokens.contrastOn(t.danger));
          expect(t.bottomBar.minHeight, 56);
          expect(t.bottomBar.badgeText, ZTokens.contrastOn(t.danger));
          expect(t.searchBar.fieldMinHeight, 40);
          expect(t.searchBar.minTouchTarget, greaterThanOrEqualTo(44));
          expect(t.noticeBanner.minHeight, 36);
          expect(t.noticeBanner.minTouchTarget, greaterThanOrEqualTo(44));
          expect(t.emptyState.iconContainerSize, 72);
          expect(t.skeletonTokens.baseColor, t.skeleton);
          expect(t.listTile.minHeight, 52);
          expect(t.listTile.badgeText, ZTokens.contrastOn(t.danger));
          expect(t.stepTimeline.completedIconColor, t.onPrimary);
          expect(t.stepTimeline.errorIconColor, ZTokens.contrastOn(t.danger));
          expect(t.calendarSheet.selectedText, t.onPrimary);
          expect(t.calendarSheet.dayCellMinHeight, greaterThanOrEqualTo(44));
          expect(t.dialog.buttonMinHeight, greaterThanOrEqualTo(44));
          expect(t.switchControl.minTouchTarget, greaterThanOrEqualTo(44));
          expect(t.checkbox.checkedIconColor, t.onPrimary);
          expect(t.checkbox.minTouchTarget, greaterThanOrEqualTo(44));
          expect(t.stepper.minTouchTarget, greaterThanOrEqualTo(44));
          expect(t.uploader.minTouchTarget, greaterThanOrEqualTo(44));
          expect(t.cascader.listHeight, 320);
          expect(t.slider.minTouchTarget, greaterThanOrEqualTo(44));
          expect(t.rate.minTouchTarget, greaterThanOrEqualTo(44));
          expect(t.badge.dangerText, ZTokens.contrastOn(t.danger));
          expect(t.tabBar.minHeight, greaterThanOrEqualTo(44));
          expect(t.dropdownMenu.barHeight, greaterThanOrEqualTo(44));
          expect(t.collapse.headerMinHeight, greaterThanOrEqualTo(44));
          expect(t.swipeCell.actionMinWidth, 68);
          expect(t.swipeCell.dangerText, ZTokens.contrastOn(t.danger));
          expect(t.pullRefresh.headerHeight, 56);
          expect(t.cityPicker.minTouchTarget, greaterThanOrEqualTo(44));
          expect(t.travelSearchCard.minTouchTarget, greaterThanOrEqualTo(44));
          expect(t.journeyCard.priceColor, t.price);
          expect(t.approvalCard.warningBg, t.warningSoft);
          expect(t.priceBreakdown.totalColor, t.price);
          expect(t.privacyConsent.linkColor, t.primary);
          expect(t.filterChip.disabledBg, t.disabledBg);
          expect(t.radio.selectedDot, t.primary);
          expect(t.radio.minTouchTarget, greaterThanOrEqualTo(44));
          expect(t.loadMore.minHeight, greaterThanOrEqualTo(44));
        }
      }
    });

    test('bright primary does not pollute non-primary foreground colors', () {
      final yellow = ZTokens.fromPrimary(const Color(0xFFFAAD14));
      final orange = ZTokens.fromPrimary(const Color(0xFFFA8C16));

      expect(yellow.onPrimary, const Color(0xFF1F2329));
      expect(orange.onPrimary, const Color(0xFFFFFFFF));

      expect(yellow.button.ghostDefaultColor, const Color(0xFFFFFFFF));
      expect(yellow.button.defaultSolidText, const Color(0xFFFFFFFF));
      expect(yellow.button.dangerText, const Color(0xFFFFFFFF));
      expect(yellow.button.successText, const Color(0xFFFFFFFF));
      expect(yellow.tabs.badgeText, const Color(0xFFFFFFFF));
      expect(yellow.toast.text, const Color(0xFFFFFFFF));
    });

    test('dark mode button pressed colors darken instead of whitening', () {
      final dark = ZTokens.fromPrimary(
        const Color(0xFF1EAD6F),
        brightness: Brightness.dark,
      );
      expect(
        dark.button.primaryBgPressed.computeLuminance(),
        lessThan(dark.button.primaryBg.computeLuminance()),
      );
      expect(
        dark.button.dangerBgPressed.computeLuminance(),
        lessThan(dark.button.dangerBg.computeLuminance()),
      );
    });

    test('ZThemeController switches color, brightness, tokens, and persists',
        () async {
      final persisted = <ZTokens>[];
      const green = Color(0xFF1EAD6F);
      const purple = Color(0xFF722ED1);
      final controller = ZThemeController(
        primaryColor: green,
        onPersist: (tokens) async => persisted.add(tokens),
      );
      addTearDown(controller.dispose);

      expect(controller.primaryColor, green);
      expect(controller.brightness, Brightness.light);

      await controller.setPrimaryColor(purple);
      expect(controller.primaryColor, purple);
      expect(controller.brightness, Brightness.light);

      await controller.toggleBrightness();
      expect(controller.primaryColor, purple);
      expect(controller.brightness, Brightness.dark);

      final custom = ZTokens.fromPrimary(const Color(0xFFFA8C16));
      await controller.setTokens(custom);
      expect(controller.tokens, custom);
      expect(persisted.length, 3);
      expect(persisted.last, custom);
    });

    test(
        'ZThemeController.toMaterialTheme caches ThemeData and invalidates on updates',
        () async {
      const green = Color(0xFF1EAD6F);
      const purple = Color(0xFF722ED1);
      const orange = Color(0xFFFA8C16);
      const blue = Color(0xFF5373DB);

      final controller = ZThemeController(primaryColor: green);
      addTearDown(controller.dispose);

      // Repeated calls with unchanged tokens return the identical ThemeData.
      final initialTheme = controller.toMaterialTheme();
      expect(identical(initialTheme, controller.toMaterialTheme()), isTrue);
      expect(initialTheme.colorScheme.primary, green);
      expect(initialTheme.brightness, Brightness.light);

      // setPrimaryColor invalidates cache and caches the new ThemeData.
      await controller.setPrimaryColor(purple);
      final purpleTheme = controller.toMaterialTheme();
      expect(identical(purpleTheme, initialTheme), isFalse);
      expect(identical(purpleTheme, controller.toMaterialTheme()), isTrue);
      expect(purpleTheme.colorScheme.primary, purple);
      expect(purpleTheme.brightness, Brightness.light);

      // setBrightness invalidates cache.
      await controller.setBrightness(Brightness.dark);
      final darkPurpleTheme = controller.toMaterialTheme();
      expect(identical(darkPurpleTheme, purpleTheme), isFalse);
      expect(identical(darkPurpleTheme, controller.toMaterialTheme()), isTrue);
      expect(darkPurpleTheme.colorScheme.primary, purple);
      expect(darkPurpleTheme.brightness, Brightness.dark);

      // toggleBrightness invalidates cache.
      await controller.toggleBrightness();
      final lightPurpleTheme = controller.toMaterialTheme();
      expect(identical(lightPurpleTheme, darkPurpleTheme), isFalse);
      expect(
        identical(lightPurpleTheme, controller.toMaterialTheme()),
        isTrue,
      );
      expect(lightPurpleTheme.colorScheme.primary, purple);
      expect(lightPurpleTheme.brightness, Brightness.light);

      // setTokens with different tokens invalidates cache.
      final orangeTokens = ZTokens.fromPrimary(orange);
      await controller.setTokens(orangeTokens);
      final orangeTheme = controller.toMaterialTheme();
      expect(identical(orangeTheme, lightPurpleTheme), isFalse);
      expect(identical(orangeTheme, controller.toMaterialTheme()), isTrue);
      expect(orangeTheme.colorScheme.primary, orange);

      // setTokens with value-equal tokens safely reuses the cached ThemeData.
      final equalOrangeTokens = ZTokens.fromPrimary(orange);
      expect(identical(equalOrangeTokens, orangeTokens), isFalse);
      expect(equalOrangeTokens, equals(orangeTokens));
      await controller.setTokens(equalOrangeTokens);
      expect(identical(controller.toMaterialTheme(), orangeTheme), isTrue);

      // Direct value assignment with different tokens invalidates cache.
      final blueTokens = ZTokens.fromPrimary(blue, brightness: Brightness.dark);
      controller.value = blueTokens;
      final blueTheme = controller.toMaterialTheme();
      expect(identical(blueTheme, orangeTheme), isFalse);
      expect(identical(blueTheme, controller.toMaterialTheme()), isTrue);
      expect(blueTheme.colorScheme.primary, blue);
      expect(blueTheme.brightness, Brightness.dark);

      // Direct value assignment with value-equal tokens reuses cached ThemeData.
      final equalBlueTokens = ZTokens.fromPrimary(
        blue,
        brightness: Brightness.dark,
      );
      controller.value = equalBlueTokens;
      expect(identical(controller.toMaterialTheme(), blueTheme), isTrue);

      // ZThemeController.fromTokens also caches ThemeData.
      final fromTokensController = ZThemeController.fromTokens(orangeTokens);
      addTearDown(fromTokensController.dispose);
      final fromTokensTheme = fromTokensController.toMaterialTheme();
      expect(
        identical(fromTokensTheme, fromTokensController.toMaterialTheme()),
        isTrue,
      );
    });

    testWidgets('BuildContext.zTokens resolves extension and falls back safely',
        (tester) async {
      final custom = ZTokens.fromPrimary(const Color(0xFF5373DB));
      late ZTokens fromExtension;
      await tester.pumpWidget(
        MaterialApp(
          theme: custom.toMaterialTheme(),
          home: Builder(
            builder: (context) {
              fromExtension = context.zTokens;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(fromExtension, custom);

      late ZTokens fromBareTheme;
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('bare'),
          theme: ThemeData.light(),
          home: Builder(
            builder: (context) {
              fromBareTheme = context.zTokens;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(fromBareTheme, ZTokens.fallback);
    });

    test('caches derived getters and all component token wrappers per instance',
        () {
      final tokens = ZTokens.fromPrimary(const Color(0xFF1677FF));
      final other = ZTokens.fromPrimary(const Color(0xFF1677FF));

      // Derived getters on ZTokens return identical cached objects.
      expect(identical(tokens.primaryBadgeSoft, tokens.primaryBadgeSoft), true);
      expect(identical(tokens.warningSoft, tokens.warningSoft), true);
      expect(identical(tokens.successSoft, tokens.successSoft), true);
      expect(identical(tokens.disabledBg, tokens.disabledBg), true);
      expect(identical(tokens.headerGradient, tokens.headerGradient), true);

      // All 42 component token wrappers return identical cached instances.
      expect(identical(tokens.button, tokens.button), true);
      expect(identical(tokens.filterChip, tokens.filterChip), true);
      expect(identical(tokens.stepper, tokens.stepper), true);
      expect(identical(tokens.uploader, tokens.uploader), true);
      expect(identical(tokens.cascader, tokens.cascader), true);
      expect(identical(tokens.slider, tokens.slider), true);
      expect(identical(tokens.rate, tokens.rate), true);
      expect(identical(tokens.badge, tokens.badge), true);
      expect(identical(tokens.tabBar, tokens.tabBar), true);
      expect(identical(tokens.dropdownMenu, tokens.dropdownMenu), true);
      expect(identical(tokens.collapse, tokens.collapse), true);
      expect(identical(tokens.swipeCell, tokens.swipeCell), true);
      expect(identical(tokens.pullRefresh, tokens.pullRefresh), true);
      expect(identical(tokens.cityPicker, tokens.cityPicker), true);
      expect(identical(tokens.travelSearchCard, tokens.travelSearchCard), true);
      expect(identical(tokens.journeyCard, tokens.journeyCard), true);
      expect(identical(tokens.approvalCard, tokens.approvalCard), true);
      expect(identical(tokens.priceBreakdown, tokens.priceBreakdown), true);
      expect(identical(tokens.privacyConsent, tokens.privacyConsent), true);
      expect(identical(tokens.tabs, tokens.tabs), true);
      expect(identical(tokens.toast, tokens.toast), true);
      expect(identical(tokens.tag, tokens.tag), true);
      expect(identical(tokens.form, tokens.form), true);
      expect(identical(tokens.formRow, tokens.formRow), true);
      expect(identical(tokens.numberKeyboard, tokens.numberKeyboard), true);
      expect(identical(tokens.passcodeInput, tokens.passcodeInput), true);
      expect(identical(tokens.picker, tokens.picker), true);
      expect(identical(tokens.bottomSheet, tokens.bottomSheet), true);
      expect(identical(tokens.appBar, tokens.appBar), true);
      expect(identical(tokens.bottomBar, tokens.bottomBar), true);
      expect(identical(tokens.searchBar, tokens.searchBar), true);
      expect(identical(tokens.noticeBanner, tokens.noticeBanner), true);
      expect(identical(tokens.emptyState, tokens.emptyState), true);
      expect(identical(tokens.skeletonTokens, tokens.skeletonTokens), true);
      expect(identical(tokens.listTile, tokens.listTile), true);
      expect(identical(tokens.stepTimeline, tokens.stepTimeline), true);
      expect(identical(tokens.calendarSheet, tokens.calendarSheet), true);
      expect(identical(tokens.dialog, tokens.dialog), true);
      expect(identical(tokens.switchControl, tokens.switchControl), true);
      expect(identical(tokens.checkbox, tokens.checkbox), true);
      expect(identical(tokens.radio, tokens.radio), true);
      expect(identical(tokens.loadMore, tokens.loadMore), true);

      // Separate ZTokens instances maintain independent caches.
      expect(identical(tokens.button, other.button), false);
      expect(identical(tokens.tag, other.tag), false);
      expect(identical(tokens.noticeBanner, other.noticeBanner), false);
      expect(identical(tokens.copyWith().button, tokens.button), false);
      expect(identical(tokens.lerp(other, 0.5).tag, tokens.tag), false);
    });

    test('const ZTokens instance works with Expando cache', () {
      const constTokens = ZTokens(
        primary: Color(0xFF1677FF),
        primaryHover: Color(0xFF0958D9),
        primarySoft: Color(0xFFE6F4FF),
        danger: Color(0xFFEB3B3B),
        dangerSoft: Color(0xFFFFEDED),
        warning: Color(0xFFFF8F1F),
        success: Color(0xFF22C655),
        price: Color(0xFFFF5533),
        textPrimary: Color(0xFF1F2329),
        textSecondary: Color(0xFF646A73),
        textTertiary: Color(0xFF8F959E),
        textPlaceholder: Color(0xFFBBBFC4),
        bgPage: Color(0xFFF5F6F8),
        surface: Color(0xFFFFFFFF),
        border: Color(0xFFEAECF0),
        headerGradientStart: Color(0xFF0958D9),
        headerGradientMid: Color(0xFF1677FF),
        headerGradientEnd: Color(0xFF80B3FF),
      );

      expect(identical(constTokens.button, constTokens.button), true);
      expect(identical(constTokens.tag, constTokens.tag), true);
      expect(
        identical(constTokens.primaryBadgeSoft, constTokens.primaryBadgeSoft),
        true,
      );
      expect(
        identical(constTokens.headerGradient, constTokens.headerGradient),
        true,
      );
    });

    test(
        'cached derived colors match exact baseline ARGB values in light and dark themes',
        () {
      const primaries = [
        Color(0xFF1677FF),
        Color(0xFFFADB14), // high-luminance primary for light-mode darkening
        Color(0xFF0B1F5E), // low-luminance primary for dark-mode lightening
      ];

      Color expectedReadableOnSurface(ZTokens t, Color accent) {
        final isDark = t.brightness == Brightness.dark;
        final luminance = accent.computeLuminance();
        if (!isDark && luminance > 0.45) {
          return Color.lerp(accent, t.textPrimary, 0.55)!;
        }
        if (isDark && luminance < 0.12) {
          return Color.lerp(accent, t.textPrimary, 0.55)!;
        }
        return accent;
      }

      for (final primary in primaries) {
        for (final brightness in Brightness.values) {
          final isDark = brightness == Brightness.dark;
          final t = ZTokens.fromPrimary(primary, brightness: brightness);

          // ZTokens derived getters
          expect(
            t.primaryBadgeSoft.toARGB32(),
            Color.lerp(t.surface, t.primary, 0.28)!.toARGB32(),
          );
          expect(
            t.warningSoft.toARGB32(),
            Color.lerp(t.surface, t.warning, 0.10)!.toARGB32(),
          );
          expect(
            t.successSoft.toARGB32(),
            Color.lerp(t.surface, t.success, 0.10)!.toARGB32(),
          );
          expect(
            t.disabledBg.toARGB32(),
            Color.lerp(t.bgPage, t.textPrimary, 0.04)!.toARGB32(),
          );
          expect(
            t.headerGradient.colors.map((c) => c.toARGB32()).toList(),
            [
              t.headerGradientStart.toARGB32(),
              t.headerGradientMid.toARGB32(),
              t.headerGradientEnd.toARGB32(),
            ],
          );

          // ZButtonTokens cached colors
          final btn = t.button;
          Color hoverShade(Color c) =>
              Color.lerp(c, ZTokens.pureLight, isDark ? 0.12 : 0.14)!;
          Color pressedShade(Color c) =>
              Color.lerp(c, ZTokens.pureDark, isDark ? 0.16 : 0.14)!;

          expect(
            btn.primaryBgHover.toARGB32(),
            hoverShade(t.primary).toARGB32(),
          );
          expect(
            btn.primaryBgPressed.toARGB32(),
            (isDark ? pressedShade(t.primary) : t.primaryHover).toARGB32(),
          );
          expect(
            btn.primarySoftHoverBg.toARGB32(),
            Color.lerp(t.surface, t.primary, 0.16)!.toARGB32(),
          );
          expect(
            btn.primarySoftPressedBg.toARGB32(),
            Color.lerp(t.surface, t.primary, 0.24)!.toARGB32(),
          );
          expect(
            btn.defaultSolidPressedBg.toARGB32(),
            Color.lerp(t.textPrimary, t.textSecondary, 0.15)!.toARGB32(),
          );
          expect(
            btn.defaultSolidText.toARGB32(),
            ZTokens.contrastOn(t.textPrimary).toARGB32(),
          );
          expect(
            btn.defaultFilledPressedBg.toARGB32(),
            Color.lerp(t.border, t.textPlaceholder, 0.45)!.toARGB32(),
          );
          expect(btn.dangerBgHover.toARGB32(), hoverShade(t.danger).toARGB32());
          expect(
            btn.dangerBgPressed.toARGB32(),
            pressedShade(t.danger).toARGB32(),
          );
          expect(
            btn.dangerText.toARGB32(),
            ZTokens.contrastOn(t.danger).toARGB32(),
          );
          expect(
            btn.dangerSoftHoverBg.toARGB32(),
            Color.lerp(t.surface, t.danger, 0.16)!.toARGB32(),
          );
          expect(
            btn.dangerSoftPressedBg.toARGB32(),
            Color.lerp(t.surface, t.danger, 0.24)!.toARGB32(),
          );
          expect(
            btn.warningBgHover.toARGB32(),
            hoverShade(t.warning).toARGB32(),
          );
          expect(
            btn.warningBgPressed.toARGB32(),
            pressedShade(t.warning).toARGB32(),
          );
          expect(
            btn.warningText.toARGB32(),
            ZTokens.contrastOn(t.warning).toARGB32(),
          );
          expect(
            btn.warningSoftBg.toARGB32(),
            Color.lerp(t.surface, t.warning, 0.10)!.toARGB32(),
          );
          expect(
            btn.warningSoftHoverBg.toARGB32(),
            Color.lerp(t.surface, t.warning, 0.16)!.toARGB32(),
          );
          expect(
            btn.warningSoftPressedBg.toARGB32(),
            Color.lerp(t.surface, t.warning, 0.24)!.toARGB32(),
          );
          expect(
            btn.successBgHover.toARGB32(),
            hoverShade(t.success).toARGB32(),
          );
          expect(
            btn.successBgPressed.toARGB32(),
            pressedShade(t.success).toARGB32(),
          );
          expect(
            btn.successText.toARGB32(),
            ZTokens.contrastOn(t.success).toARGB32(),
          );
          expect(
            btn.successSoftBg.toARGB32(),
            Color.lerp(t.surface, t.success, 0.10)!.toARGB32(),
          );
          expect(
            btn.successSoftHoverBg.toARGB32(),
            Color.lerp(t.surface, t.success, 0.16)!.toARGB32(),
          );
          expect(
            btn.successSoftPressedBg.toARGB32(),
            Color.lerp(t.surface, t.success, 0.24)!.toARGB32(),
          );
          expect(btn.disabledBg.toARGB32(), t.disabledBg.toARGB32());
          expect(
            btn.disabledBorder.toARGB32(),
            Color.lerp(t.border, t.textPlaceholder, 0.45)!.toARGB32(),
          );
          expect(
            btn.ghostDisabledColor.toARGB32(),
            ZTokens.pureLight.withValues(alpha: 0.40).toARGB32(),
          );
          double contrastRatio(Color a, Color b) {
            final l1 = a.computeLuminance();
            final l2 = b.computeLuminance();
            final lighter = l1 > l2 ? l1 : l2;
            final darker = l1 > l2 ? l2 : l1;
            return (lighter + 0.05) / (darker + 0.05);
          }

          expect(
            contrastRatio(btn.focusRingColor, t.surface),
            greaterThanOrEqualTo(3.0),
          );
          expect(
            contrastRatio(btn.focusRingColor, t.bgPage),
            greaterThanOrEqualTo(3.0),
          );
          expect(
            btn.primaryGradient.colors.map((c) => c.toARGB32()).toList(),
            [
              t.primaryHover.toARGB32(),
              t.primary.toARGB32(),
              Color.lerp(t.primary, t.headerGradientEnd, 0.45)!.toARGB32(),
            ],
          );

          // ZTagTokens cached colors
          final tag = t.tag;
          Color tagSoftBg(Color accent) =>
              Color.lerp(t.surface, accent, isDark ? 0.22 : 0.10)!;

          expect(
            tag.defaultSolidText.toARGB32(),
            ZTokens.contrastOn(t.textPrimary).toARGB32(),
          );
          expect(
            tag.defaultSoftBg.toARGB32(),
            tagSoftBg(t.textSecondary).toARGB32(),
          );
          expect(
            tag.primarySoftText.toARGB32(),
            expectedReadableOnSurface(t, t.primary).toARGB32(),
          );
          expect(
            tag.primaryOutlinedBorder.toARGB32(),
            expectedReadableOnSurface(t, t.primary).toARGB32(),
          );
          expect(
            tag.primaryOutlinedText.toARGB32(),
            expectedReadableOnSurface(t, t.primary).toARGB32(),
          );
          expect(
            tag.successSolidText.toARGB32(),
            ZTokens.contrastOn(t.success).toARGB32(),
          );
          expect(tag.successSoftBg.toARGB32(), t.successSoft.toARGB32());
          expect(
            tag.successSoftText.toARGB32(),
            expectedReadableOnSurface(t, t.success).toARGB32(),
          );
          expect(
            tag.successOutlinedBorder.toARGB32(),
            expectedReadableOnSurface(t, t.success).toARGB32(),
          );
          expect(
            tag.successOutlinedText.toARGB32(),
            expectedReadableOnSurface(t, t.success).toARGB32(),
          );
          expect(
            tag.warningSolidText.toARGB32(),
            ZTokens.contrastOn(t.warning).toARGB32(),
          );
          expect(tag.warningSoftBg.toARGB32(), t.warningSoft.toARGB32());
          expect(
            tag.warningSoftText.toARGB32(),
            expectedReadableOnSurface(t, t.warning).toARGB32(),
          );
          expect(
            tag.warningOutlinedBorder.toARGB32(),
            expectedReadableOnSurface(t, t.warning).toARGB32(),
          );
          expect(
            tag.warningOutlinedText.toARGB32(),
            expectedReadableOnSurface(t, t.warning).toARGB32(),
          );
          expect(
            tag.dangerSolidText.toARGB32(),
            ZTokens.contrastOn(t.danger).toARGB32(),
          );
          expect(
            tag.dangerSoftText.toARGB32(),
            expectedReadableOnSurface(t, t.danger).toARGB32(),
          );
          expect(
            tag.dangerOutlinedBorder.toARGB32(),
            expectedReadableOnSurface(t, t.danger).toARGB32(),
          );
          expect(
            tag.dangerOutlinedText.toARGB32(),
            expectedReadableOnSurface(t, t.danger).toARGB32(),
          );
          expect(
            tag.priceSolidText.toARGB32(),
            ZTokens.contrastOn(t.price).toARGB32(),
          );
          expect(tag.priceSoftBg.toARGB32(), tagSoftBg(t.price).toARGB32());
          expect(
            tag.priceSoftText.toARGB32(),
            expectedReadableOnSurface(t, t.price).toARGB32(),
          );
          expect(
            tag.priceOutlinedBorder.toARGB32(),
            expectedReadableOnSurface(t, t.price).toARGB32(),
          );
          expect(
            tag.priceOutlinedText.toARGB32(),
            expectedReadableOnSurface(t, t.price).toARGB32(),
          );
          expect(tag.disabledBg.toARGB32(), t.disabledBg.toARGB32());

          // ZNoticeBannerTokens cached colors
          final banner = t.noticeBanner;
          expect(
            banner.infoFg.toARGB32(),
            expectedReadableOnSurface(t, t.primary).toARGB32(),
          );
          expect(banner.warningBg.toARGB32(), t.warningSoft.toARGB32());
          expect(
            banner.warningFg.toARGB32(),
            expectedReadableOnSurface(t, t.warning).toARGB32(),
          );
          expect(
            banner.dangerFg.toARGB32(),
            expectedReadableOnSurface(t, t.danger).toARGB32(),
          );
          expect(banner.successBg.toARGB32(), t.successSoft.toARGB32());
          expect(
            banner.successFg.toARGB32(),
            expectedReadableOnSurface(t, t.success).toARGB32(),
          );
          expect(
            banner.neutralBg.toARGB32(),
            Color.lerp(t.bgPage, t.textPrimary, 0.04)!.toARGB32(),
          );
          expect(
            banner.pressedOverlay.toARGB32(),
            t.textPrimary.withValues(alpha: 0.05).toARGB32(),
          );
        }
      }
    });

    test(
        'component tokens meet WCAG 2.2 SC 1.4.11 3:1 non-text contrast across all 12 theme modes',
        () {
      double contrastRatio(Color a, Color b) {
        final l1 = a.computeLuminance();
        final l2 = b.computeLuminance();
        final lighter = l1 > l2 ? l1 : l2;
        final darker = l1 > l2 ? l2 : l1;
        return (lighter + 0.05) / (darker + 0.05);
      }

      const themePrimaries = <String, Color>{
        'Default Blue': ZTokens.defaultPrimary,
        'Emerald Green': Color(0xFF1EAD6F),
        'Cobalt Blue': Color(0xFF5373DB),
        'Royal Purple': Color(0xFF722ED1),
        'Vibrant Orange': Color(0xFFFA8C16),
        'Sunburst Yellow': Color(0xFFFADB14),
      };

      for (final entry in themePrimaries.entries) {
        for (final brightness in Brightness.values) {
          final modeLabel = '${entry.key} (${brightness.name})';
          final t = ZTokens.fromPrimary(entry.value, brightness: brightness);

          void expectNonTextContrast(
            String pairName,
            Color fg,
            Color bg,
          ) {
            final ratio = contrastRatio(fg, bg);
            expect(
              ratio,
              greaterThanOrEqualTo(3.0),
              reason: '$modeLabel: $pairName contrast was '
                  '${ratio.toStringAsFixed(2)}:1 (expected >= 3.0:1)',
            );
          }

          // Focus ring against both surface and bgPage (Technique G195).
          expectNonTextContrast(
            'button.focusRingColor vs surface',
            t.button.focusRingColor,
            t.surface,
          );
          expectNonTextContrast(
            'button.focusRingColor vs bgPage',
            t.button.focusRingColor,
            t.bgPage,
          );

          // Inactive switch track vs surface and thumb vs track.
          expectNonTextContrast(
            'switchControl.inactiveTrackColor vs surface',
            t.switchControl.inactiveTrackColor,
            t.surface,
          );
          expectNonTextContrast(
            'switchControl.thumbColor vs inactiveTrackColor',
            t.switchControl.thumbColor,
            t.switchControl.inactiveTrackColor,
          );

          // Control borders, sheet handle, and pending timeline node vs surface (G209).
          expectNonTextContrast(
            'button.defaultBorder vs surface',
            t.button.defaultBorder,
            t.surface,
          );
          expectNonTextContrast(
            'checkbox.uncheckedBorder vs surface',
            t.checkbox.uncheckedBorder,
            t.surface,
          );
          expectNonTextContrast(
            'radio.unselectedBorder vs surface',
            t.radio.unselectedBorder,
            t.surface,
          );
          expectNonTextContrast(
            'searchBar.borderColor vs surface',
            t.searchBar.borderColor,
            t.surface,
          );
          expectNonTextContrast(
            'bottomSheet.handleColor vs surface',
            t.bottomSheet.handleColor,
            t.surface,
          );
          expectNonTextContrast(
            'stepTimeline.pendingNodeColor vs surface',
            t.stepTimeline.pendingNodeColor,
            t.surface,
          );

          // Interactive & informative icons against container backgrounds (G207).
          expectNonTextContrast(
            'searchBar.iconColor vs fieldBg',
            t.searchBar.iconColor,
            t.searchBar.fieldBg,
          );
          expectNonTextContrast(
            'searchBar.iconColor vs elevatedFieldBg',
            t.searchBar.iconColor,
            t.searchBar.elevatedFieldBg,
          );
          expectNonTextContrast(
            'searchBar.clearIconColor vs fieldBg',
            t.searchBar.clearIconColor,
            t.searchBar.fieldBg,
          );
          expectNonTextContrast(
            'searchBar.clearIconColor vs elevatedFieldBg',
            t.searchBar.clearIconColor,
            t.searchBar.elevatedFieldBg,
          );
          expectNonTextContrast(
            'formRow.clearIconColor vs formRow.bg',
            t.formRow.clearIconColor,
            t.formRow.bg,
          );
          expectNonTextContrast(
            'emptyState.iconColor vs emptyState.iconBg',
            t.emptyState.iconColor,
            t.emptyState.iconBg,
          );

          // Filter chip selected corner check badge.
          expectNonTextContrast(
            'filterChip.badgeCheck vs filterChip.badgeBg',
            t.filterChip.badgeCheck,
            t.filterChip.badgeBg,
          );

          // Derived contrast tokens are cached per ZTokens instance.
          expect(
            identical(t.button.focusRingColor, t.button.focusRingColor),
            isTrue,
          );
          expect(
            identical(
              t.switchControl.inactiveTrackColor,
              t.switchControl.inactiveTrackColor,
            ),
            isTrue,
          );
          expect(
            identical(t.filterChip.badgeCheck, t.filterChip.badgeCheck),
            isTrue,
          );
        }
      }
    });
  });

  group('ZMotionScheme & ZMotion', () {
    test('ZTokens supports motion copyWith, lerp, equality, and hashCode', () {
      final standard = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
      final expressive = standard.copyWith(motion: ZMotionScheme.expressive);
      final expressiveCopy = ZTokens.fromPrimary(
        const Color(0xFF1EAD6F),
        motion: ZMotionScheme.expressive,
      );

      expect(standard.motion, ZMotionScheme.standard);
      expect(expressive.motion, ZMotionScheme.expressive);
      expect(expressive, equals(expressiveCopy));
      expect(expressive.hashCode, equals(expressiveCopy.hashCode));
      expect(standard, isNot(equals(expressive)));
      expect(standard.lerp(expressive, 0.25).motion, ZMotionScheme.standard);
      expect(standard.lerp(expressive, 0.75).motion, ZMotionScheme.expressive);
      expect(
        ZMotionScheme.standard
            .copyWith(fast: const Duration(milliseconds: 120))
            .fast,
        const Duration(milliseconds: 120),
      );
      expect(ZMotionScheme.standard, isNot(equals(ZMotionScheme.expressive)));
    });

    testWidgets('ZMotion.of and shouldAnimateSpatial read context correctly',
        (tester) async {
      late ZMotionScheme scheme;
      late bool animateSpatial;
      final tokens = ZTokens.fromPrimary(
        const Color(0xFF1EAD6F),
        motion: ZMotionScheme.expressive,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: tokens.toMaterialTheme(),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: false),
            child: Builder(
              builder: (context) {
                scheme = ZMotion.of(context);
                animateSpatial = ZMotion.shouldAnimateSpatial(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(scheme, ZMotionScheme.expressive);
      expect(animateSpatial, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          theme: tokens.toMaterialTheme(),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Builder(
              builder: (context) {
                animateSpatial = ZMotion.shouldAnimateSpatial(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(animateSpatial, isFalse);
    });

    test('ZMotion.rubberBand damps symmetrically and guards invalid dimension',
        () {
      expect(ZMotion.rubberBand(0, 200), 0.0);
      expect(ZMotion.rubberBand(40, 0), 0.0);
      expect(ZMotion.rubberBand(40, -10), 0.0);

      final pos = ZMotion.rubberBand(100, 200);
      final neg = ZMotion.rubberBand(-100, 200);
      expect(pos, greaterThan(0));
      expect(pos, lessThan(100));
      expect(neg, closeTo(-pos, 0.0001));
      expect(ZMotion.rubberBand(500, 200), greaterThan(pos));
    });

    test(
        'ZMotionScheme exposes micro, pulse, and hapticsEnabled defaults and equality',
        () {
      expect(ZMotionScheme.standard.micro, const Duration(milliseconds: 80));
      expect(ZMotionScheme.standard.pulse, const Duration(milliseconds: 1700));
      expect(ZMotionScheme.standard.hapticsEnabled, isTrue);

      expect(ZMotionScheme.expressive.micro, const Duration(milliseconds: 80));
      expect(
        ZMotionScheme.expressive.pulse,
        const Duration(milliseconds: 1700),
      );
      expect(ZMotionScheme.expressive.hapticsEnabled, isTrue);

      final diffMicro = ZMotionScheme.standard.copyWith(
        micro: const Duration(milliseconds: 60),
      );
      final diffPulse = ZMotionScheme.standard.copyWith(
        pulse: const Duration(milliseconds: 2200),
      );
      final diffHaptics = ZMotionScheme.standard.copyWith(
        hapticsEnabled: false,
      );

      expect(diffMicro.micro, const Duration(milliseconds: 60));
      expect(diffMicro, isNot(equals(ZMotionScheme.standard)));
      expect(
        diffMicro.hashCode,
        isNot(equals(ZMotionScheme.standard.hashCode)),
      );

      expect(diffPulse.pulse, const Duration(milliseconds: 2200));
      expect(diffPulse, isNot(equals(ZMotionScheme.standard)));
      expect(
        diffPulse.hashCode,
        isNot(equals(ZMotionScheme.standard.hashCode)),
      );

      expect(diffHaptics.hapticsEnabled, isFalse);
      expect(diffHaptics, isNot(equals(ZMotionScheme.standard)));
      expect(
        diffHaptics.hashCode,
        isNot(equals(ZMotionScheme.standard.hashCode)),
      );

      expect(
        ZMotionScheme.standard.copyWith(),
        equals(ZMotionScheme.standard),
      );
      expect(
        ZMotionScheme.standard.copyWith().hashCode,
        equals(ZMotionScheme.standard.hashCode),
      );
    });

    testWidgets(
        'ZMotion.duration and ZMotion.curve read injected scheme and respect disableAnimations',
        (tester) async {
      final customScheme = ZMotionScheme.standard.copyWith(
        micro: const Duration(milliseconds: 65),
        pulse: const Duration(milliseconds: 2100),
        enter: Curves.bounceOut,
      );
      final tokens = ZTokens.fromPrimary(
        const Color(0xFF1EAD6F),
        motion: customScheme,
      );

      late Duration microDuration;
      late Duration pulseDuration;
      late Curve enterCurve;

      await tester.pumpWidget(
        MaterialApp(
          theme: tokens.toMaterialTheme(),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: false),
            child: Builder(
              builder: (context) {
                microDuration = ZMotion.duration(context, (m) => m.micro);
                pulseDuration = ZMotion.duration(context, (m) => m.pulse);
                enterCurve = ZMotion.curve(context, (m) => m.enter);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(microDuration, const Duration(milliseconds: 65));
      expect(pulseDuration, const Duration(milliseconds: 2100));
      expect(enterCurve, Curves.bounceOut);

      await tester.pumpWidget(
        MaterialApp(
          theme: tokens.toMaterialTheme(),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Builder(
              builder: (context) {
                microDuration = ZMotion.duration(context, (m) => m.micro);
                pulseDuration = ZMotion.duration(context, (m) => m.pulse);
                enterCurve = ZMotion.curve(context, (m) => m.enter);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(microDuration, Duration.zero);
      expect(pulseDuration, Duration.zero);
      expect(enterCurve, Curves.bounceOut);
    });
  });
}
