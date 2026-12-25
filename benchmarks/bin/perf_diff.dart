import 'dart:io';

import 'package:zui_benchmarks/src/perf_diff.dart';
import 'package:zui_benchmarks/src/perf_models.dart';

void _printUsage() {
  stdout.writeln('''
用法: dart run benchmarks/bin/perf_diff.dart --before <a.json> --after <b.json> [选项]

选项:
  --before <path>                  基准报告 JSON（Before）
  --after <path>                   当前报告 JSON（After）
  --markdown <path>                可选：输出 GitHub Markdown 报告文件
  --noise <pct>                    微基准噪声阈值百分比（默认: 5.0）
  --all                            终端输出中也展示无变化指标
  --fail-on-structural-regression  检测到 Layer 1 结构回退时返回非 0
  --fail-on-micro-regression       检测到 Layer 2 微基准回退时返回非 0
  -h, --help                       显示帮助信息
''');
}

void main(List<String> args) {
  String? beforePath;
  String? afterPath;
  String? markdownPath;
  var noisePct = 5.0;
  var showAll = false;
  var failStructural = false;
  var failMicro = false;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    switch (arg) {
      case '-h':
      case '--help':
        _printUsage();
        return;
      case '--before':
        beforePath = args[++i];
      case '--after':
        afterPath = args[++i];
      case '--markdown':
        markdownPath = args[++i];
      case '--noise':
        noisePct = double.parse(args[++i]);
      case '--all':
        showAll = true;
      case '--fail-on-structural-regression':
        failStructural = true;
      case '--fail-on-micro-regression':
        failMicro = true;
      default:
        stderr.writeln('未知参数: $arg');
        _printUsage();
        exitCode = 64;
        return;
    }
  }

  if (beforePath == null || afterPath == null) {
    stderr.writeln('必须同时提供 --before 与 --after 路径。');
    _printUsage();
    exitCode = 64;
    return;
  }

  final before = PerfReport.readFromFile(beforePath);
  final after = PerfReport.readFromFile(afterPath);
  final diff = comparePerfReports(
    before,
    after,
    microNoiseThresholdPct: noisePct,
  );

  stdout.write(formatDiffTerminal(diff, showAll: showAll));

  if (markdownPath != null && markdownPath.isNotEmpty) {
    final file = File(markdownPath);
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(formatDiffMarkdown(diff));
    stdout.writeln('\nMarkdown 报告已写入: $markdownPath');
  }

  if ((failStructural && diff.hasStructuralRegression) ||
      (failMicro && diff.hasMicroRegression)) {
    exitCode = 1;
  }
}
