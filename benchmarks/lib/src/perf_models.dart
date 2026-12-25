import 'dart:convert';
import 'dart:io';

/// Schema version for ZUI performance snapshot JSON files.
const int kPerfReportSchemaVersion = 1;

/// Unified performance report combining Layer 1 (deterministic structural
/// metrics) and Layer 2 (CPU micro-benchmarks).
class PerfReport {
  const PerfReport({
    this.schemaVersion = kPerfReportSchemaVersion,
    required this.generatedAt,
    required this.gitCommit,
    this.gitDirty = false,
    this.structural = const <String, Map<String, int>>{},
    this.micro = const <String, MicrobenchMetric>{},
  });

  factory PerfReport.fromJson(Map<String, Object?> json) {
    final structuralRaw =
        json['structural'] as Map<String, Object?>? ?? const {};
    final structural = <String, Map<String, int>>{};
    for (final entry in structuralRaw.entries) {
      final metricsRaw = entry.value as Map<String, Object?>? ?? const {};
      structural[entry.key] = <String, int>{
        for (final m in metricsRaw.entries) m.key: (m.value! as num).toInt(),
      };
    }

    final microRaw = json['micro'] as Map<String, Object?>? ?? const {};
    final micro = <String, MicrobenchMetric>{
      for (final entry in microRaw.entries)
        entry.key: MicrobenchMetric.fromJson(
          entry.value! as Map<String, Object?>,
        ),
    };

    return PerfReport(
      schemaVersion:
          (json['schemaVersion'] as num?)?.toInt() ?? kPerfReportSchemaVersion,
      generatedAt: json['generatedAt'] as String? ?? '',
      gitCommit: json['gitCommit'] as String? ?? 'unknown',
      gitDirty: json['gitDirty'] as bool? ?? false,
      structural: structural,
      micro: micro,
    );
  }

  final int schemaVersion;
  final String generatedAt;
  final String gitCommit;
  final bool gitDirty;

  /// Deterministic Layer 1 metrics: scenarioId -> {metricName: intValue}.
  final Map<String, Map<String, int>> structural;

  /// Layer 2 CPU micro-benchmarks: scenarioId -> timing stats.
  final Map<String, MicrobenchMetric> micro;

  Map<String, Object?> toJson() {
    final sortedStructuralKeys = structural.keys.toList()..sort();
    final sortedStructural = <String, Map<String, int>>{
      for (final key in sortedStructuralKeys) key: structural[key]!,
    };

    final sortedMicroKeys = micro.keys.toList()..sort();
    final sortedMicro = <String, Map<String, Object?>>{
      for (final key in sortedMicroKeys) key: micro[key]!.toJson(),
    };

    return <String, Object?>{
      'schemaVersion': schemaVersion,
      'generatedAt': generatedAt,
      'gitCommit': gitCommit,
      'gitDirty': gitDirty,
      'structural': sortedStructural,
      'micro': sortedMicro,
    };
  }

  String toPrettyJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  /// Merges another report's scenarios into this report (later keys overwrite).
  PerfReport merge(PerfReport other) {
    return PerfReport(
      schemaVersion: schemaVersion,
      generatedAt:
          other.generatedAt.isNotEmpty ? other.generatedAt : generatedAt,
      gitCommit: other.gitCommit != 'unknown' ? other.gitCommit : gitCommit,
      gitDirty: gitDirty || other.gitDirty,
      structural: <String, Map<String, int>>{
        ...structural,
        ...other.structural,
      },
      micro: <String, MicrobenchMetric>{
        ...micro,
        ...other.micro,
      },
    );
  }

  static PerfReport readFromFile(String path) {
    final content = File(path).readAsStringSync();
    final decoded = jsonDecode(content) as Map<String, Object?>;
    return PerfReport.fromJson(decoded);
  }

  void writeToFile(String path) {
    final file = File(path);
    file.parent.createSync(recursive: true);
    file.writeAsStringSync('${toPrettyJson()}\n');
  }
}

/// Summary statistics for a single Layer 2 CPU micro-benchmark.
class MicrobenchMetric {
  const MicrobenchMetric({
    required this.medianUs,
    required this.p95Us,
    required this.iqrUs,
    required this.minUs,
    required this.samples,
    required this.opsPerSample,
  });

  factory MicrobenchMetric.fromJson(Map<String, Object?> json) {
    return MicrobenchMetric(
      medianUs: (json['medianUs']! as num).toDouble(),
      p95Us: (json['p95Us']! as num).toDouble(),
      iqrUs: (json['iqrUs']! as num).toDouble(),
      minUs: (json['minUs']! as num).toDouble(),
      samples: (json['samples']! as num).toInt(),
      opsPerSample: (json['opsPerSample']! as num).toInt(),
    );
  }

  /// Median microseconds per operation (primary comparison metric).
  final double medianUs;

  /// 95th percentile microseconds per operation.
  final double p95Us;

  /// Interquartile range (Q3 - Q1) in microseconds per operation.
  final double iqrUs;

  /// Minimum observed microseconds per operation.
  final double minUs;

  final int samples;
  final int opsPerSample;

  Map<String, Object?> toJson() => <String, Object?>{
        'medianUs': _round4(medianUs),
        'p95Us': _round4(p95Us),
        'iqrUs': _round4(iqrUs),
        'minUs': _round4(minUs),
        'samples': samples,
        'opsPerSample': opsPerSample,
      };

  static double _round4(double value) =>
      (value * 10000).roundToDouble() / 10000;
}

/// Resolves current git commit SHA and dirty status best-effort.
({String commit, bool dirty}) readGitIdentity({String? workingDirectory}) {
  try {
    final rev = Process.runSync(
      'git',
      const ['rev-parse', '--short', 'HEAD'],
      workingDirectory: workingDirectory,
    );
    final commit =
        rev.exitCode == 0 ? (rev.stdout as String).trim() : 'unknown';

    final status = Process.runSync(
      'git',
      const ['status', '--porcelain'],
      workingDirectory: workingDirectory,
    );
    final dirty =
        status.exitCode == 0 && (status.stdout as String).trim().isNotEmpty;
    return (commit: commit, dirty: dirty);
  } catch (_) {
    return (commit: 'unknown', dirty: false);
  }
}

/// Checks whether [scenarioId] matches an optional comma-separated substring filter.
bool matchesPerfFilter(String scenarioId, String filter) {
  final trimmed = filter.trim();
  if (trimmed.isEmpty) {
    return true;
  }
  final lowerId = scenarioId.toLowerCase();
  for (final token in trimmed.split(',')) {
    final t = token.trim().toLowerCase();
    if (t.isNotEmpty && lowerId.contains(t)) {
      return true;
    }
  }
  return false;
}
