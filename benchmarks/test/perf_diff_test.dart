import 'package:flutter_test/flutter_test.dart';
import 'package:zui_benchmarks/zui_benchmarks.dart';

void main() {
  group('PerfReport & comparePerfReports', () {
    test('detects structural improvements, regressions, and unchanged items',
        () {
      const before = PerfReport(
        generatedAt: '2026-12-25T00:00:00Z',
        gitCommit: 'f499034',
        structural: <String, Map<String, int>>{
          'component/z_base_button_grid_50': <String, int>{
            'elements': 1200,
            'animatedWidgets': 100,
            'themeSwitchRebuilds': 250,
          },
          'demo/components/button': <String, int>{
            'elements': 400,
            'activeTickers': 0,
          },
        },
      );

      const after = PerfReport(
        generatedAt: '2026-12-25T01:00:00Z',
        gitCommit: '9d7f9e5',
        structural: <String, Map<String, int>>{
          'component/z_base_button_grid_50': <String, int>{
            'elements': 700,
            'animatedWidgets': 0,
            'themeSwitchRebuilds': 260,
          },
          'demo/components/button': <String, int>{
            'elements': 400,
            'activeTickers': 0,
          },
        },
      );

      final diff = comparePerfReports(before, after);
      expect(diff.structuralImproved, 2);
      expect(diff.structuralRegressed, 1);
      expect(diff.structuralUnchanged, 2);
      expect(diff.hasStructuralRegression, isTrue);

      final md = formatDiffMarkdown(diff);
      expect(md, contains('`f499034`'));
      expect(md, contains('`9d7f9e5`'));
      expect(md, contains('animatedWidgets'));
      expect(md, contains('✅ 提升'));
      expect(md, contains('⚠️ 回退'));

      final terminal = formatDiffTerminal(diff);
      expect(terminal, contains('提升 2 项'));
      expect(terminal, contains('回退 1 项'));
    });

    test('filters micro-benchmark jitter within noise threshold and IQR', () {
      const before = PerfReport(
        generatedAt: '2026-12-25T00:00:00Z',
        gitCommit: 'aaa1111',
        micro: <String, MicrobenchMetric>{
          'micro/fast_win': MicrobenchMetric(
            medianUs: 100.0,
            p95Us: 110.0,
            iqrUs: 2.0,
            minUs: 96.0,
            samples: 11,
            opsPerSample: 1000,
          ),
          'micro/noisy_flat': MicrobenchMetric(
            medianUs: 100.0,
            p95Us: 110.0,
            iqrUs: 2.0,
            minUs: 97.0,
            samples: 11,
            opsPerSample: 1000,
          ),
          'micro/regression': MicrobenchMetric(
            medianUs: 50.0,
            p95Us: 55.0,
            iqrUs: 1.0,
            minUs: 48.0,
            samples: 11,
            opsPerSample: 1000,
          ),
        },
      );

      const after = PerfReport(
        generatedAt: '2026-12-25T01:00:00Z',
        gitCommit: 'bbb2222',
        micro: <String, MicrobenchMetric>{
          'micro/fast_win': MicrobenchMetric(
            medianUs: 60.0,
            p95Us: 65.0,
            iqrUs: 1.5,
            minUs: 58.0,
            samples: 11,
            opsPerSample: 1000,
          ),
          'micro/noisy_flat': MicrobenchMetric(
            medianUs: 103.5,
            p95Us: 112.0,
            iqrUs: 2.5,
            minUs: 99.0,
            samples: 11,
            opsPerSample: 1000,
          ),
          'micro/regression': MicrobenchMetric(
            medianUs: 70.0,
            p95Us: 75.0,
            iqrUs: 2.0,
            minUs: 68.0,
            samples: 11,
            opsPerSample: 1000,
          ),
        },
      );

      final diff = comparePerfReports(before, after, microNoiseThresholdPct: 5);
      expect(diff.microImproved, 1);
      expect(diff.microUnchanged, 1);
      expect(diff.microRegressed, 1);
      expect(diff.hasMicroRegression, isTrue);
    });

    test('PerfReport round-trips cleanly via JSON', () {
      const report = PerfReport(
        generatedAt: '2026-12-25T00:00:00Z',
        gitCommit: '9d7f9e5',
        structural: <String, Map<String, int>>{
          'component/a': <String, int>{'elements': 42},
        },
        micro: <String, MicrobenchMetric>{
          'micro/b': MicrobenchMetric(
            medianUs: 12.3456,
            p95Us: 15.0,
            iqrUs: 0.5,
            minUs: 11.9,
            samples: 11,
            opsPerSample: 2000,
          ),
        },
      );

      final decoded = PerfReport.fromJson(report.toJson());
      expect(decoded.gitCommit, '9d7f9e5');
      expect(decoded.structural['component/a']?['elements'], 42);
      expect(decoded.micro['micro/b']?.medianUs, closeTo(12.3456, 0.0001));
    });

    test('matchesPerfFilter handles empty and comma-separated tokens', () {
      expect(matchesPerfFilter('demo/components/button', ''), isTrue);
      expect(matchesPerfFilter('demo/components/button', 'button'), isTrue);
      expect(
        matchesPerfFilter('component/z_bottom_bar_media_query', 'tag,bottom'),
        isTrue,
      );
      expect(
        matchesPerfFilter('demo/components/tag', 'button,slider'),
        isFalse,
      );
    });
  });
}
