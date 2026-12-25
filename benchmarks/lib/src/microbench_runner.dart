import 'perf_models.dart';

/// Sink to prevent dead-code elimination in tight micro-benchmark loops.
int _blackhole = 0;

/// Consumes an arbitrary integer/hash value inside a micro-benchmark body.
void consumePerfValue(int value) {
  _blackhole ^= value;
}

/// Reads the accumulated blackhole sink (exposed for sanity checks).
int get perfBlackholeSink => _blackhole;

/// Runs a warmed-up, multi-sample CPU micro-benchmark and returns median/P95/IQR
/// microseconds per operation.
MicrobenchMetric runMicrobench(
  int Function() body, {
  int warmupOps = 1000,
  int opsPerSample = 2000,
  int samples = 11,
}) {
  assert(warmupOps >= 0);
  assert(opsPerSample > 0);
  assert(samples > 0);

  var acc = 0;
  for (var i = 0; i < warmupOps; i++) {
    acc ^= body();
  }

  final usPerOpSamples = <double>[];
  final stopwatch = Stopwatch();

  for (var s = 0; s < samples; s++) {
    stopwatch
      ..reset()
      ..start();
    for (var i = 0; i < opsPerSample; i++) {
      acc ^= body();
    }
    stopwatch.stop();
    usPerOpSamples.add(stopwatch.elapsedMicroseconds / opsPerSample);
  }

  consumePerfValue(acc);

  usPerOpSamples.sort();
  final median = _percentile(usPerOpSamples, 0.50);
  final p95 = _percentile(usPerOpSamples, 0.95);
  final q1 = _percentile(usPerOpSamples, 0.25);
  final q3 = _percentile(usPerOpSamples, 0.75);

  return MicrobenchMetric(
    medianUs: median,
    p95Us: p95,
    iqrUs: q3 - q1,
    minUs: usPerOpSamples.first,
    samples: samples,
    opsPerSample: opsPerSample,
  );
}

double _percentile(List<double> sorted, double p) {
  if (sorted.isEmpty) {
    return 0;
  }
  if (sorted.length == 1) {
    return sorted.first;
  }
  final index = p * (sorted.length - 1);
  final lower = index.floor();
  final upper = index.ceil();
  if (lower == upper) {
    return sorted[lower];
  }
  final weight = index - lower;
  return sorted[lower] * (1 - weight) + sorted[upper] * weight;
}
