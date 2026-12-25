import 'dart:math' as math;

import 'perf_models.dart';

/// Verdict of comparing a single metric between Before (base) and After (target).
enum PerfVerdict {
  improved,
  unchanged,
  regressed,
  added,
  removed,
}

/// Diff entry for a single Layer 1 structural metric.
class StructuralMetricDiff {
  const StructuralMetricDiff({
    required this.scenarioId,
    required this.metric,
    required this.before,
    required this.after,
    required this.verdict,
  });

  final String scenarioId;
  final String metric;
  final int? before;
  final int? after;
  final PerfVerdict verdict;

  int? get delta => (before != null && after != null) ? after! - before! : null;

  double? get deltaPct {
    if (before == null || after == null) {
      return null;
    }
    if (before == 0) {
      return after == 0 ? 0.0 : null;
    }
    return ((after! - before!) / before!) * 100.0;
  }
}

/// Diff entry for a single Layer 2 CPU micro-benchmark.
class MicroMetricDiff {
  const MicroMetricDiff({
    required this.scenarioId,
    required this.before,
    required this.after,
    required this.verdict,
    required this.noiseBandPct,
  });

  final String scenarioId;
  final MicrobenchMetric? before;
  final MicrobenchMetric? after;
  final PerfVerdict verdict;
  final double noiseBandPct;

  double? get deltaUs => (before != null && after != null)
      ? after!.medianUs - before!.medianUs
      : null;

  double? get deltaPct {
    if (before == null || after == null || before!.medianUs == 0) {
      return null;
    }
    return ((after!.medianUs - before!.medianUs) / before!.medianUs) * 100.0;
  }
}

/// Complete before/after comparison result across Layer 1 and Layer 2.
class PerfDiffResult {
  const PerfDiffResult({
    required this.beforeCommit,
    required this.afterCommit,
    required this.beforeDirty,
    required this.afterDirty,
    required this.noiseThresholdPct,
    required this.structuralDiffs,
    required this.microDiffs,
  });

  final String beforeCommit;
  final String afterCommit;
  final bool beforeDirty;
  final bool afterDirty;
  final double noiseThresholdPct;
  final List<StructuralMetricDiff> structuralDiffs;
  final List<MicroMetricDiff> microDiffs;

  int get structuralImproved =>
      structuralDiffs.where((d) => d.verdict == PerfVerdict.improved).length;
  int get structuralRegressed =>
      structuralDiffs.where((d) => d.verdict == PerfVerdict.regressed).length;
  int get structuralUnchanged =>
      structuralDiffs.where((d) => d.verdict == PerfVerdict.unchanged).length;

  int get microImproved =>
      microDiffs.where((d) => d.verdict == PerfVerdict.improved).length;
  int get microRegressed =>
      microDiffs.where((d) => d.verdict == PerfVerdict.regressed).length;
  int get microUnchanged =>
      microDiffs.where((d) => d.verdict == PerfVerdict.unchanged).length;

  bool get hasStructuralRegression => structuralRegressed > 0;
  bool get hasMicroRegression => microRegressed > 0;
  bool get hasAnyRegression => hasStructuralRegression || hasMicroRegression;
}

/// Compares [before] against [after].
///
/// Layer 1 (structural) is deterministic with 0% noise tolerance (lower is
/// better). Layer 2 (micro-benchmarks) uses [microNoiseThresholdPct] (default
/// 5%) combined with sample IQR spread to filter system jitter.
PerfDiffResult comparePerfReports(
  PerfReport before,
  PerfReport after, {
  double microNoiseThresholdPct = 5.0,
}) {
  final structuralDiffs = <StructuralMetricDiff>[];
  final structuralIds = <String>{
    ...before.structural.keys,
    ...after.structural.keys,
  }.toList()
    ..sort();

  for (final scenarioId in structuralIds) {
    final beforeMetrics = before.structural[scenarioId];
    final afterMetrics = after.structural[scenarioId];
    final metricNames = <String>{
      if (beforeMetrics != null) ...beforeMetrics.keys,
      if (afterMetrics != null) ...afterMetrics.keys,
    }.toList()
      ..sort();

    for (final metric in metricNames) {
      final b = beforeMetrics?[metric];
      final a = afterMetrics?[metric];
      final PerfVerdict verdict;
      if (b == null && a != null) {
        verdict = PerfVerdict.added;
      } else if (b != null && a == null) {
        verdict = PerfVerdict.removed;
      } else if (a! < b!) {
        verdict = PerfVerdict.improved;
      } else if (a > b) {
        verdict = PerfVerdict.regressed;
      } else {
        verdict = PerfVerdict.unchanged;
      }
      structuralDiffs.add(
        StructuralMetricDiff(
          scenarioId: scenarioId,
          metric: metric,
          before: b,
          after: a,
          verdict: verdict,
        ),
      );
    }
  }

  final microDiffs = <MicroMetricDiff>[];
  final microIds = <String>{
    ...before.micro.keys,
    ...after.micro.keys,
  }.toList()
    ..sort();

  for (final scenarioId in microIds) {
    final b = before.micro[scenarioId];
    final a = after.micro[scenarioId];
    final PerfVerdict verdict;
    var effectiveNoisePct = microNoiseThresholdPct;

    if (b == null && a != null) {
      verdict = PerfVerdict.added;
    } else if (b != null && a == null) {
      verdict = PerfVerdict.removed;
    } else {
      final bMed = b!.medianUs;
      final aMed = a!.medianUs;
      final maxIqr = math.max(b.iqrUs, a.iqrUs);
      final iqrPct = bMed > 0 ? (maxIqr / bMed) * 100.0 : 0.0;
      effectiveNoisePct = math.max(microNoiseThresholdPct, iqrPct);
      final deltaPct = bMed > 0 ? ((aMed - bMed) / bMed) * 100.0 : 0.0;

      if (deltaPct <= -effectiveNoisePct) {
        verdict = PerfVerdict.improved;
      } else if (deltaPct >= effectiveNoisePct) {
        verdict = PerfVerdict.regressed;
      } else {
        verdict = PerfVerdict.unchanged;
      }
    }

    microDiffs.add(
      MicroMetricDiff(
        scenarioId: scenarioId,
        before: b,
        after: a,
        verdict: verdict,
        noiseBandPct: effectiveNoisePct,
      ),
    );
  }

  return PerfDiffResult(
    beforeCommit: before.gitCommit,
    afterCommit: after.gitCommit,
    beforeDirty: before.gitDirty,
    afterDirty: after.gitDirty,
    noiseThresholdPct: microNoiseThresholdPct,
    structuralDiffs: structuralDiffs,
    microDiffs: microDiffs,
  );
}

/// Renders a concise terminal summary table.
String formatDiffTerminal(
  PerfDiffResult diff, {
  bool showAll = false,
}) {
  final buf = StringBuffer();
  final beforeLabel =
      '${diff.beforeCommit}${diff.beforeDirty ? ' (dirty)' : ''}';
  final afterLabel = '${diff.afterCommit}${diff.afterDirty ? ' (dirty)' : ''}';

  buf
    ..writeln('=== ZUI 性能前后对比报告 ===')
    ..writeln('Base (Before): $beforeLabel')
    ..writeln('Head (After) : $afterLabel');

  if (diff.structuralDiffs.isNotEmpty) {
    buf.writeln(
      'Layer 1 结构与重建（零噪声）: '
      '提升 ${diff.structuralImproved} 项 | '
      '回退 ${diff.structuralRegressed} 项 | '
      '无变化 ${diff.structuralUnchanged} 项',
    );
    final rows = showAll
        ? diff.structuralDiffs
        : diff.structuralDiffs
            .where((d) => d.verdict != PerfVerdict.unchanged)
            .toList();

    if (rows.isEmpty) {
      buf.writeln('  (所有结构与重建指标完全一致)');
    } else {
      for (final r in rows) {
        final badge = _terminalBadge(r.verdict);
        final deltaStr = _formatIntDelta(r.delta, r.deltaPct);
        buf.writeln(
          '  $badge ${r.scenarioId} :: ${r.metric}: '
          '${r.before ?? '-'} -> ${r.after ?? '-'} ($deltaStr)',
        );
      }
    }
  }

  if (diff.microDiffs.isNotEmpty) {
    buf.writeln(
      'Layer 2 CPU 微基准（噪声阈值 ±${diff.noiseThresholdPct.toStringAsFixed(1)}%）: '
      '显著提升 ${diff.microImproved} 项 | '
      '疑似回退 ${diff.microRegressed} 项 | '
      '噪声内无变化 ${diff.microUnchanged} 项',
    );
    for (final r in diff.microDiffs) {
      if (!showAll && r.verdict == PerfVerdict.unchanged) {
        continue;
      }
      final badge = _terminalBadge(r.verdict);
      final bStr = r.before != null
          ? '${r.before!.medianUs.toStringAsFixed(2)} µs'
          : '-';
      final aStr =
          r.after != null ? '${r.after!.medianUs.toStringAsFixed(2)} µs' : '-';
      final pctStr = r.deltaPct != null ? _formatPct(r.deltaPct!) : '-';
      buf.writeln('  $badge ${r.scenarioId}: $bStr -> $aStr ($pctStr)');
    }
    if (!showAll &&
        diff.microDiffs.every((d) => d.verdict == PerfVerdict.unchanged)) {
      buf.writeln('  (所有微基准均在噪声阈值内无显著变化)');
    }
  }

  return buf.toString();
}

/// Renders a GitHub-flavored Markdown report suitable for PR descriptions or
/// `$GITHUB_STEP_SUMMARY`.
String formatDiffMarkdown(
  PerfDiffResult diff, {
  bool includeUnchangedDetails = true,
}) {
  final buf = StringBuffer();
  final beforeLabel =
      '`${diff.beforeCommit}`${diff.beforeDirty ? ' *(dirty)*' : ''}';
  final afterLabel =
      '`${diff.afterCommit}`${diff.afterDirty ? ' *(dirty)*' : ''}';

  buf
    ..writeln('## ZUI 性能前后对比报告')
    ..writeln()
    ..writeln('- **基准版本 (Before)**：$beforeLabel')
    ..writeln('- **当前版本 (After)**：$afterLabel');

  if (diff.structuralDiffs.isNotEmpty) {
    buf.writeln(
      '- **Layer 1 结构与重建（零噪声）**：'
      '✅ 提升 **${diff.structuralImproved}** 项 · '
      '⚠️ 回退 **${diff.structuralRegressed}** 项 · '
      '➖ 无变化 **${diff.structuralUnchanged}** 项',
    );
  }
  if (diff.microDiffs.isNotEmpty) {
    buf.writeln(
      '- **Layer 2 CPU 微基准（噪声阈值 ±${diff.noiseThresholdPct.toStringAsFixed(1)}%）**：'
      '✅ 显著提升 **${diff.microImproved}** 项 · '
      '⚠️ 疑似回退 **${diff.microRegressed}** 项 · '
      '➖ 噪声内无变化 **${diff.microUnchanged}** 项',
    );
  }
  buf.writeln();

  if (diff.structuralDiffs.isNotEmpty) {
    buf.writeln('### Layer 1：结构与重建指标变化（零噪声）');
    buf.writeln();
    final changed = diff.structuralDiffs
        .where((d) => d.verdict != PerfVerdict.unchanged)
        .toList()
      ..sort((a, b) {
        final orderA = _verdictPriority(a.verdict);
        final orderB = _verdictPriority(b.verdict);
        if (orderA != orderB) {
          return orderA.compareTo(orderB);
        }
        return (b.delta?.abs() ?? 0).compareTo(a.delta?.abs() ?? 0);
      });

    if (changed.isEmpty) {
      buf.writeln('> 所有组件与 Demo 页面的结构及重建指标均无变化。');
      buf.writeln();
    } else {
      buf
        ..writeln('| 场景 | 指标 | Before | After | 变化 (Δ) | 结论 |')
        ..writeln('| :--- | :--- | ---: | ---: | ---: | :--- |');
      for (final r in changed) {
        buf.writeln(
          '| `${r.scenarioId}` | `${r.metric}` | '
          '${r.before ?? '-'} | ${r.after ?? '-'} | '
          '${_formatIntDelta(r.delta, r.deltaPct)} | '
          '${_markdownBadge(r.verdict)} |',
        );
      }
      buf.writeln();
    }

    if (includeUnchangedDetails && diff.structuralUnchanged > 0) {
      buf
        ..writeln('<details>')
        ..writeln(
          '<summary>查看无变化的 ${diff.structuralUnchanged} 项结构指标</summary>',
        )
        ..writeln()
        ..writeln('| 场景 | 指标 | 数值 |')
        ..writeln('| :--- | :--- | ---: |');
      for (final r in diff.structuralDiffs
          .where((d) => d.verdict == PerfVerdict.unchanged)) {
        buf.writeln('| `${r.scenarioId}` | `${r.metric}` | ${r.after} |');
      }
      buf
        ..writeln()
        ..writeln('</details>')
        ..writeln();
    }
  }

  if (diff.microDiffs.isNotEmpty) {
    buf
      ..writeln('### Layer 2：CPU 微基准对比（中位数 µs/op）')
      ..writeln()
      ..writeln(
        '| 场景 | Before (P50) | After (P50) | Before P95 | After P95 | 变化 (Δ%) | 结论 |',
      )
      ..writeln('| :--- | ---: | ---: | ---: | ---: | ---: | :--- |');
    for (final r in diff.microDiffs) {
      final bMed = r.before != null
          ? '${r.before!.medianUs.toStringAsFixed(2)} µs'
          : '-';
      final aMed =
          r.after != null ? '${r.after!.medianUs.toStringAsFixed(2)} µs' : '-';
      final bP95 =
          r.before != null ? '${r.before!.p95Us.toStringAsFixed(2)} µs' : '-';
      final aP95 =
          r.after != null ? '${r.after!.p95Us.toStringAsFixed(2)} µs' : '-';
      final pct = r.deltaPct != null ? _formatPct(r.deltaPct!) : '-';
      buf.writeln(
        '| `${r.scenarioId}` | $bMed | $aMed | $bP95 | $aP95 | $pct | '
        '${_markdownBadge(r.verdict, isTiming: true)} |',
      );
    }
    buf.writeln();
  }

  return buf.toString();
}

int _verdictPriority(PerfVerdict v) => switch (v) {
      PerfVerdict.regressed => 0,
      PerfVerdict.improved => 1,
      PerfVerdict.added => 2,
      PerfVerdict.removed => 3,
      PerfVerdict.unchanged => 4,
    };

String _terminalBadge(PerfVerdict v) => switch (v) {
      PerfVerdict.improved => '[+ 提升]',
      PerfVerdict.regressed => '[! 回退]',
      PerfVerdict.unchanged => '[= 无变化]',
      PerfVerdict.added => '[* 新增]',
      PerfVerdict.removed => '[- 移除]',
    };

String _markdownBadge(PerfVerdict v, {bool isTiming = false}) => switch (v) {
      PerfVerdict.improved => isTiming ? '✅ 显著提升' : '✅ 提升',
      PerfVerdict.regressed => isTiming ? '⚠️ 疑似回退' : '⚠️ 回退',
      PerfVerdict.unchanged => isTiming ? '➖ 噪声内无变化' : '➖ 无变化',
      PerfVerdict.added => '🆕 新增',
      PerfVerdict.removed => '🗑️ 移除',
    };

String _formatIntDelta(int? delta, double? pct) {
  if (delta == null) {
    return '-';
  }
  final sign = delta > 0 ? '+' : '';
  if (pct == null) {
    return '$sign$delta';
  }
  return '$sign$delta (${_formatPct(pct)})';
}

String _formatPct(double pct) {
  final sign = pct > 0 ? '+' : '';
  return '$sign${pct.toStringAsFixed(1)}%';
}
