import 'dart:io';

import 'package:zui_benchmarks/src/perf_models.dart';

void _printUsage() {
  stdout.writeln('''
用法: dart run benchmarks/bin/perf_run.dart [选项]

选项:
  --layer <structural|micro|all>  运行层级（默认: all）
  --filter <pattern>              按逗号分隔的子串过滤场景 ID
  --out <path>                    将合并后的 JSON 报告写入指定路径
  --root <dir>                    仓库根目录（默认: 当前目录）
  -h, --help                      显示帮助信息
''');
}

Future<void> main(List<String> args) async {
  var layer = 'all';
  var filter = '';
  String? outPath;
  var rootDir = Directory.current.path;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    switch (arg) {
      case '-h':
      case '--help':
        _printUsage();
        return;
      case '--layer':
        layer = args[++i];
      case '--filter':
        filter = args[++i];
      case '--out':
        outPath = args[++i];
      case '--root':
        rootDir = args[++i];
      default:
        stderr.writeln('未知参数: $arg');
        _printUsage();
        exitCode = 64;
        return;
    }
  }

  if (layer != 'structural' && layer != 'micro' && layer != 'all') {
    stderr.writeln('无效的 --layer 值: $layer（可选: structural, micro, all）');
    exitCode = 64;
    return;
  }

  final suites = <String>[
    if (layer == 'structural' || layer == 'all') ...[
      'test/structural_components_bench_test.dart',
      'test/structural_demo_pages_bench_test.dart',
    ],
    if (layer == 'micro' || layer == 'all') 'test/micro_tokens_bench_test.dart',
  ];

  final benchmarksDir = '$rootDir/benchmarks';
  if (!Directory(benchmarksDir).existsSync()) {
    stderr.writeln('未找到 benchmarks 目录: $benchmarksDir');
    exitCode = 2;
    return;
  }

  final tmpDir = Directory.systemTemp.createTempSync('zui_perf_run_');
  try {
    final git = readGitIdentity(workingDirectory: rootDir);
    var merged = PerfReport(
      generatedAt: DateTime.now().toUtc().toIso8601String(),
      gitCommit: git.commit,
      gitDirty: git.dirty,
    );

    for (var i = 0; i < suites.length; i++) {
      final suite = suites[i];
      final partOut = '${tmpDir.path}/part_$i.json';
      stdout.writeln('[perf_run] 运行 $suite ...');

      final cmdArgs = <String>[
        'test',
        '--no-pub',
        '--reporter=compact',
        '--dart-define=ZUI_PERF_OUT=$partOut',
        if (filter.isNotEmpty) '--dart-define=ZUI_PERF_FILTER=$filter',
        suite,
      ];

      final result = await Process.run(
        'flutter',
        cmdArgs,
        workingDirectory: benchmarksDir,
      );

      if (result.exitCode != 0) {
        stderr
          ..writeln('[perf_run] 失败: $suite (exit=${result.exitCode})')
          ..writeln(result.stdout)
          ..writeln(result.stderr);
        exitCode = result.exitCode;
        return;
      }

      if (File(partOut).existsSync()) {
        final partial = PerfReport.readFromFile(partOut);
        merged = merged.merge(partial);
      }
    }

    if (outPath != null && outPath.isNotEmpty) {
      merged.writeToFile(outPath);
      stdout.writeln(
        '[perf_run] 完成: 结构场景 ${merged.structural.length} 个, '
        '微基准 ${merged.micro.length} 个 -> $outPath',
      );
    } else {
      stdout.writeln(
        '[perf_run] 完成 (${merged.gitCommit}): '
        '结构场景 ${merged.structural.length} 个, '
        '微基准 ${merged.micro.length} 个',
      );
      for (final entry in merged.micro.entries) {
        final m = entry.value;
        stdout.writeln(
          '  ${entry.key}: '
          'P50=${m.medianUs.toStringAsFixed(2)} µs | '
          'P95=${m.p95Us.toStringAsFixed(2)} µs | '
          'IQR=${m.iqrUs.toStringAsFixed(2)} µs',
        );
      }
    }
  } finally {
    if (tmpDir.existsSync()) {
      tmpDir.deleteSync(recursive: true);
    }
  }
}
