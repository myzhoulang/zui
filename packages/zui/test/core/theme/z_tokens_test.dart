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
          expect(t.noticeBanner.minHeight, greaterThanOrEqualTo(44));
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
  });
}
