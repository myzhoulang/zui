import 'dart:io';

import 'package:zui_benchmarks/src/perf_diff.dart';
import 'package:zui_benchmarks/src/perf_models.dart';

void _printUsage() {
  stdout.writeln('''
用法: dart run benchmarks/bin/perf_compare.dart [选项]

使用临时 git worktree 在同一台机器上对基准提交与目标版本做 A/B 性能前后对比
（不会修改或污染当前工作区，也支持回测早于 benchmarks/ 引入的历史提交）。

选项:
  --base <git-ref>                 基准版本（默认: HEAD~1）
  --target <git-ref>               目标版本（默认: 当前工作区，含未提交修改）
  --layer <structural|micro|all>   运行层级（默认: all）
  --filter <pattern>               按逗号分隔的子串过滤场景 ID
  --noise <pct>                    微基准噪声阈值百分比（默认: 5.0）
  --markdown <path>                可选：输出 Markdown 对比报告
  --keep-json <dir>                可选：保留 before.json / after.json
  --all                            终端输出中也展示无变化指标
  --fail-on-structural-regression  检测到 Layer 1 结构回退时返回非 0
  -h, --help                       显示帮助信息
''');
}

String _resolveGitRoot() {
  final res = Process.runSync('git', const ['rev-parse', '--show-toplevel']);
  if (res.exitCode != 0) {
    throw StateError('当前目录不是有效的 Git 仓库: ${res.stderr}');
  }
  return (res.stdout as String).trim();
}

String _resolveGitSha(String ref, String repoRoot) {
  final res = Process.runSync(
    'git',
    <String>['rev-parse', '--verify', '$ref^{commit}'],
    workingDirectory: repoRoot,
  );
  if (res.exitCode != 0) {
    throw StateError('无法解析 Git 引用 "$ref": ${res.stderr}');
  }
  return (res.stdout as String).trim();
}

void _copyDirectoryFiltered(
  Directory source,
  Directory destination, {
  Set<String> excludedNames = const <String>{'.dart_tool', 'build'},
}) {
  destination.createSync(recursive: true);
  for (final entity in source.listSync(followLinks: false)) {
    final name = entity.uri.pathSegments.where((s) => s.isNotEmpty).last;
    if (excludedNames.contains(name)) {
      continue;
    }
    final targetPath = '${destination.path}/$name';
    if (entity is Directory) {
      _copyDirectoryFiltered(
        entity,
        Directory(targetPath),
        excludedNames: excludedNames,
      );
    } else if (entity is File) {
      entity.copySync(targetPath);
    }
  }
}

void _ensureWorkspaceIncludesBenchmarks(String worktreeRoot) {
  final pubspecFile = File('$worktreeRoot/pubspec.yaml');
  if (!pubspecFile.existsSync()) {
    return;
  }
  final content = pubspecFile.readAsStringSync();
  if (RegExp(r'^\s*-\s*benchmarks\s*$', multiLine: true).hasMatch(content)) {
    return;
  }
  final updated = content.replaceFirstMapped(
    RegExp(r'(^workspace:\s*\n(?:\s*-\s*.+\n)+)', multiLine: true),
    (m) => '${m.group(1)}  - benchmarks\n',
  );
  if (updated == content) {
    throw StateError('无法自动向临时 worktree 的 pubspec.yaml 注入 benchmarks 工作区项');
  }
  pubspecFile.writeAsStringSync(updated);
}

Future<String> _prepareWorktree({
  required String repoRoot,
  required String sha,
  required String prefix,
}) async {
  final worktreeDir = Directory.systemTemp.createTempSync(prefix);
  // git worktree add expects a non-existing or empty directory.
  worktreeDir.deleteSync();

  stdout.writeln('[perf_compare] 检出临时 worktree: ${sha.substring(0, 7)} ...');
  final addRes = await Process.run(
    'git',
    <String>['worktree', 'add', '--detach', worktreeDir.path, sha],
    workingDirectory: repoRoot,
  );
  if (addRes.exitCode != 0) {
    throw StateError('git worktree add 失败: ${addRes.stderr}');
  }

  // Overlay current benchmarks/ harness so historical commits run the exact
  // same benchmark definitions for an apples-to-apples comparison.
  final destBench = Directory('${worktreeDir.path}/benchmarks');
  if (destBench.existsSync()) {
    destBench.deleteSync(recursive: true);
  }
  _copyDirectoryFiltered(Directory('$repoRoot/benchmarks'), destBench);
  _ensureWorkspaceIncludesBenchmarks(worktreeDir.path);

  stdout.writeln('[perf_compare] 解析 worktree 依赖 (flutter pub get) ...');
  final pubRes = await Process.run(
    'flutter',
    const ['pub', 'get'],
    workingDirectory: worktreeDir.path,
  );
  if (pubRes.exitCode != 0) {
    throw StateError(
      'worktree flutter pub get 失败:\n${pubRes.stdout}\n${pubRes.stderr}',
    );
  }

  return worktreeDir.path;
}

Future<void> _removeWorktree(String repoRoot, String? worktreePath) async {
  if (worktreePath == null) {
    return;
  }
  await Process.run(
    'git',
    <String>['worktree', 'remove', '--force', worktreePath],
    workingDirectory: repoRoot,
  );
  final dir = Directory(worktreePath);
  if (dir.existsSync()) {
    dir.deleteSync(recursive: true);
  }
}

Future<void> _runPerfSuite({
  required String repoRoot,
  required String targetRoot,
  required String layer,
  required String filter,
  required String outJsonPath,
}) async {
  final args = <String>[
    'run',
    '$repoRoot/benchmarks/bin/perf_run.dart',
    '--root',
    targetRoot,
    '--layer',
    layer,
    '--out',
    outJsonPath,
    if (filter.isNotEmpty) ...<String>['--filter', filter],
  ];

  final proc = await Process.start(
    'dart',
    args,
    workingDirectory: repoRoot,
    mode: ProcessStartMode.inheritStdio,
  );
  final code = await proc.exitCode;
  if (code != 0) {
    throw StateError('在 $targetRoot 运行性能基准失败 (exit=$code)');
  }
}

Future<void> main(List<String> args) async {
  var baseRef = 'HEAD~1';
  String? targetRef;
  var layer = 'all';
  var filter = '';
  var noisePct = 5.0;
  String? markdownPath;
  String? keepJsonDir;
  var showAll = false;
  var failStructural = false;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    switch (arg) {
      case '-h':
      case '--help':
        _printUsage();
        return;
      case '--base':
        baseRef = args[++i];
      case '--target':
        targetRef = args[++i];
      case '--layer':
        layer = args[++i];
      case '--filter':
        filter = args[++i];
      case '--noise':
        noisePct = double.parse(args[++i]);
      case '--markdown':
        markdownPath = args[++i];
      case '--keep-json':
        keepJsonDir = args[++i];
      case '--all':
        showAll = true;
      case '--fail-on-structural-regression':
        failStructural = true;
      default:
        stderr.writeln('未知参数: $arg');
        _printUsage();
        exitCode = 64;
        return;
    }
  }

  final repoRoot = _resolveGitRoot();
  final baseSha = _resolveGitSha(baseRef, repoRoot);
  final targetSha =
      targetRef != null ? _resolveGitSha(targetRef, repoRoot) : null;

  final outDir = keepJsonDir != null
      ? (Directory(keepJsonDir)..createSync(recursive: true))
      : Directory.systemTemp.createTempSync('zui_perf_compare_');

  String? baseWorktree;
  String? targetWorktree;

  try {
    baseWorktree = await _prepareWorktree(
      repoRoot: repoRoot,
      sha: baseSha,
      prefix: 'zui_perf_base_',
    );
    if (targetSha != null) {
      targetWorktree = await _prepareWorktree(
        repoRoot: repoRoot,
        sha: targetSha,
        prefix: 'zui_perf_target_',
      );
    }

    final beforeJson = '${outDir.path}/before.json';
    final afterJson = '${outDir.path}/after.json';

    stdout.writeln(
      '\n[perf_compare] 1/2 采集基准版本 Before ($baseRef -> ${baseSha.substring(0, 7)}) ...',
    );
    await _runPerfSuite(
      repoRoot: repoRoot,
      targetRoot: baseWorktree,
      layer: layer,
      filter: filter,
      outJsonPath: beforeJson,
    );

    final targetLabel = targetRef ?? '当前工作区';
    stdout.writeln('\n[perf_compare] 2/2 采集目标版本 After ($targetLabel) ...');
    await _runPerfSuite(
      repoRoot: repoRoot,
      targetRoot: targetWorktree ?? repoRoot,
      layer: layer,
      filter: filter,
      outJsonPath: afterJson,
    );

    final rawBefore = PerfReport.readFromFile(beforeJson);
    final rawAfter = PerfReport.readFromFile(afterJson);
    // Worktrees have benchmarks/ overlaid, so force clean identity for detached
    // commit checkouts while preserving dirty status for local working tree.
    final beforeReport = PerfReport(
      schemaVersion: rawBefore.schemaVersion,
      generatedAt: rawBefore.generatedAt,
      gitCommit: baseSha.substring(0, 7),
      gitDirty: false,
      structural: rawBefore.structural,
      micro: rawBefore.micro,
    );
    final afterReport = targetSha == null
        ? rawAfter
        : PerfReport(
            schemaVersion: rawAfter.schemaVersion,
            generatedAt: rawAfter.generatedAt,
            gitCommit: targetSha.substring(0, 7),
            gitDirty: false,
            structural: rawAfter.structural,
            micro: rawAfter.micro,
          );
    final diff = comparePerfReports(
      beforeReport,
      afterReport,
      microNoiseThresholdPct: noisePct,
    );

    stdout
      ..writeln()
      ..write(formatDiffTerminal(diff, showAll: showAll));

    if (markdownPath != null && markdownPath.isNotEmpty) {
      final mdFile = File(markdownPath);
      mdFile.parent.createSync(recursive: true);
      mdFile.writeAsStringSync(formatDiffMarkdown(diff));
      stdout.writeln('\nMarkdown 对比报告已写入: $markdownPath');
    }

    if (failStructural && diff.hasStructuralRegression) {
      exitCode = 1;
    }
  } finally {
    stdout.writeln('\n[perf_compare] 清理临时 worktree ...');
    await _removeWorktree(repoRoot, baseWorktree);
    await _removeWorktree(repoRoot, targetWorktree);
    if (keepJsonDir == null && outDir.existsSync()) {
      outDir.deleteSync(recursive: true);
    }
  }
}
