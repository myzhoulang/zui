import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';
import 'package:zui_benchmarks/zui_benchmarks.dart';

const String _kOutPath = String.fromEnvironment('ZUI_PERF_OUT');
const String _kFilter = String.fromEnvironment('ZUI_PERF_FILTER');

const List<Color> _kPalette = <Color>[
  Color(0xFF1EAD6F),
  Color(0xFF5373DB),
  Color(0xFF722ED1),
  Color(0xFFFA8C16),
  Color(0xFFFADB14),
];

int _colorHash(Color color) => color.toARGB32();

int _touchComponentTokens(ZTokens t) {
  var acc = 0;
  acc ^= _colorHash(t.button.primaryBgHover);
  acc ^= _colorHash(t.button.primaryBgPressed);
  acc ^= _colorHash(t.button.defaultBorder);
  acc ^= _colorHash(t.button.dangerBgHover);
  acc ^= _colorHash(t.button.warningText);
  acc ^= _colorHash(t.button.successText);
  acc ^= _colorHash(t.button.focusRingColor);
  acc ^= _colorHash(t.filterChip.badgeCheck);
  acc ^= _colorHash(t.filterChip.unselectedBg);
  acc ^= _colorHash(t.tag.defaultSolidText);
  acc ^= _colorHash(t.tag.defaultSoftBg);
  acc ^= _colorHash(t.tabs.badgeText);
  acc ^= _colorHash(t.switchControl.activeTrackColor);
  acc ^= _colorHash(t.switchControl.inactiveTrackColor);
  acc ^= _colorHash(t.checkbox.checkedBg);
  acc ^= _colorHash(t.checkbox.uncheckedBg);
  acc ^= _colorHash(t.radio.selectedBorder);
  acc ^= _colorHash(t.radio.selectedDot);
  return acc;
}

void main() {
  final results = <String, MicrobenchMetric>{};

  tearDownAll(() {
    if (_kOutPath.isNotEmpty) {
      final git = readGitIdentity();
      final report = PerfReport(
        generatedAt: DateTime.now().toUtc().toIso8601String(),
        gitCommit: git.commit,
        gitDirty: git.dirty,
        micro: results,
      );
      report.writeToFile(_kOutPath);
    }
  });

  group('Layer 2: CPU micro-benchmarks (warmed-up median/P95 µs/op)', () {
    test('micro/z_tokens_from_primary_light', () {
      const id = 'micro/z_tokens_from_primary_light';
      if (!matchesPerfFilter(id, _kFilter)) return;

      var idx = 0;
      results[id] = runMicrobench(
        () {
          final color = _kPalette[idx++ % _kPalette.length];
          final tokens = ZTokens.fromPrimary(color);
          return _colorHash(tokens.primaryHover) ^
              _colorHash(tokens.primarySoft) ^
              _colorHash(tokens.disabledBg);
        },
        warmupOps: 500,
        opsPerSample: 1000,
      );
      expect(results[id]!.medianUs, greaterThanOrEqualTo(0));
    });

    test('micro/z_tokens_from_primary_dark', () {
      const id = 'micro/z_tokens_from_primary_dark';
      if (!matchesPerfFilter(id, _kFilter)) return;

      var idx = 0;
      results[id] = runMicrobench(
        () {
          final color = _kPalette[idx++ % _kPalette.length];
          final tokens = ZTokens.fromPrimary(
            color,
            brightness: Brightness.dark,
          );
          return _colorHash(tokens.primaryHover) ^
              _colorHash(tokens.primarySoft) ^
              _colorHash(tokens.disabledBg);
        },
        warmupOps: 500,
        opsPerSample: 1000,
      );
      expect(results[id]!.medianUs, greaterThanOrEqualTo(0));
    });

    test('micro/z_tokens_to_material_theme', () {
      const id = 'micro/z_tokens_to_material_theme';
      if (!matchesPerfFilter(id, _kFilter)) return;

      final themes = <ZTokens>[
        for (final color in _kPalette) ZTokens.fromPrimary(color),
      ];
      var idx = 0;
      results[id] = runMicrobench(
        () {
          final themeData = themes[idx++ % themes.length].toMaterialTheme();
          return _colorHash(themeData.colorScheme.primary);
        },
        warmupOps: 200,
        opsPerSample: 300,
      );
      expect(results[id]!.medianUs, greaterThanOrEqualTo(0));
    });

    test('micro/z_component_tokens_cold_derivation', () {
      const id = 'micro/z_component_tokens_cold_derivation';
      if (!matchesPerfFilter(id, _kFilter)) return;

      var idx = 0;
      results[id] = runMicrobench(
        () {
          final color = _kPalette[idx++ % _kPalette.length];
          final tokens = ZTokens.fromPrimary(color);
          return _touchComponentTokens(tokens);
        },
        warmupOps: 200,
        opsPerSample: 300,
      );
      expect(results[id]!.medianUs, greaterThanOrEqualTo(0));
    });

    test('micro/z_component_tokens_warm_cache_hit', () {
      const id = 'micro/z_component_tokens_warm_cache_hit';
      if (!matchesPerfFilter(id, _kFilter)) return;

      final cachedTokens = <ZTokens>[
        for (final color in _kPalette) ZTokens.fromPrimary(color),
      ];
      // Prime caches once before measuring repeated build-time lookups.
      for (final t in cachedTokens) {
        consumePerfValue(_touchComponentTokens(t));
      }

      var idx = 0;
      results[id] = runMicrobench(
        () => _touchComponentTokens(cachedTokens[idx++ % cachedTokens.length]),
        warmupOps: 1000,
        opsPerSample: 4000,
      );
      expect(results[id]!.medianUs, greaterThanOrEqualTo(0));
    });

    test('micro/z_tokens_contrast_on', () {
      const id = 'micro/z_tokens_contrast_on';
      if (!matchesPerfFilter(id, _kFilter)) return;

      var idx = 0;
      results[id] = runMicrobench(
        () =>
            _colorHash(ZTokens.contrastOn(_kPalette[idx++ % _kPalette.length])),
        warmupOps: 1000,
        opsPerSample: 5000,
      );
      expect(results[id]!.medianUs, greaterThanOrEqualTo(0));
    });

    test('micro/z_tokens_lerp', () {
      const id = 'micro/z_tokens_lerp';
      if (!matchesPerfFilter(id, _kFilter)) return;

      final a = ZTokens.fromPrimary(_kPalette[0]);
      final b = ZTokens.fromPrimary(_kPalette[1], brightness: Brightness.dark);
      results[id] = runMicrobench(
        () {
          final mid = a.lerp(b, 0.5);
          return _colorHash(mid.primary) ^ _colorHash(mid.surface);
        },
        warmupOps: 500,
        opsPerSample: 2000,
      );
      expect(results[id]!.medianUs, greaterThanOrEqualTo(0));
    });
  });
}
