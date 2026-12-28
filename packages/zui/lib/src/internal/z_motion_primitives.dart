import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/z_motion.dart';

/// [ZStrokePathIcon] 内置矢量路径预设。
enum ZStrokePathPreset {
  /// 单段对勾（`✓`）。
  check,

  /// 两段顺序交叉叉号（`✕`）。
  cross,

  /// 单段水平横线（`-`）。
  dash,
}

/// 根据目标画布尺寸构建顺序描边矢量路径列表。
typedef ZStrokePathsBuilder = List<Path> Function(Size size);

/// 内部共享矢量路径描边组件（不对外导出）。
///
/// 基于 `CustomPainter` + `PathMetrics` 实现多段路径弧长等速顺序描边：
/// - 支持外部 `progress`（[Animation]）驱动与内部懒加载 [AnimationController] 自驱动；
/// - 动画 tick 仅触发 `CustomPainter` 重绘（`repaint`），不触发 widget `build()`；
/// - 当 `MediaQuery.disableAnimationsOf(context) == true` 或 [animate] 为 `false` 时，
///   不分配 controller，直接绘制完整图标。
class ZStrokePathIcon extends StatefulWidget {
  const ZStrokePathIcon({
    super.key,
    required ZStrokePathsBuilder this.pathsBuilder,
    required this.color,
    required this.size,
    this.strokeWidth,
    this.strokeCap = StrokeCap.round,
    this.strokeJoin = StrokeJoin.round,
    this.progress,
    this.animate = true,
    this.duration,
    this.curve,
    this.delay = Duration.zero,
    this.replayKey,
  }) : preset = null;

  const ZStrokePathIcon.preset({
    super.key,
    required ZStrokePathPreset this.preset,
    required this.color,
    required this.size,
    this.strokeWidth,
    this.strokeCap = StrokeCap.round,
    this.strokeJoin = StrokeJoin.round,
    this.progress,
    this.animate = true,
    this.duration,
    this.curve,
    this.delay = Duration.zero,
    this.replayKey,
  }) : pathsBuilder = null;

  const ZStrokePathIcon.check({
    super.key,
    required this.color,
    required this.size,
    this.strokeWidth,
    this.strokeCap = StrokeCap.round,
    this.strokeJoin = StrokeJoin.round,
    this.progress,
    this.animate = true,
    this.duration,
    this.curve,
    this.delay = Duration.zero,
    this.replayKey,
  })  : preset = ZStrokePathPreset.check,
        pathsBuilder = null;

  const ZStrokePathIcon.cross({
    super.key,
    required this.color,
    required this.size,
    this.strokeWidth,
    this.strokeCap = StrokeCap.round,
    this.strokeJoin = StrokeJoin.round,
    this.progress,
    this.animate = true,
    this.duration,
    this.curve,
    this.delay = Duration.zero,
    this.replayKey,
  })  : preset = ZStrokePathPreset.cross,
        pathsBuilder = null;

  const ZStrokePathIcon.dash({
    super.key,
    required this.color,
    required this.size,
    this.strokeWidth,
    this.strokeCap = StrokeCap.round,
    this.strokeJoin = StrokeJoin.round,
    this.progress,
    this.animate = true,
    this.duration,
    this.curve,
    this.delay = Duration.zero,
    this.replayKey,
  })  : preset = ZStrokePathPreset.dash,
        pathsBuilder = null;

  final ZStrokePathPreset? preset;
  final ZStrokePathsBuilder? pathsBuilder;
  final Color color;
  final double size;
  final double? strokeWidth;
  final StrokeCap strokeCap;
  final StrokeJoin strokeJoin;
  final Animation<double>? progress;
  final bool animate;
  final Duration? duration;
  final Curve? curve;
  final Duration delay;
  final Object? replayKey;

  /// 测试辅助：返回当前持有的懒加载 [AnimationController]（静态或外部驱动时为 null）。
  @visibleForTesting
  static AnimationController? debugAnimationControllerOf(
    State<ZStrokePathIcon> state,
  ) {
    return (state as _ZStrokePathIconState)._controller;
  }

  /// 测试辅助：返回当前实际绘制的有效描边进度（已应用曲线，范围 `0.0..1.0`）。
  @visibleForTesting
  static double debugProgressOf(State<ZStrokePathIcon> state) {
    return (state as _ZStrokePathIconState)._debugEffectiveProgress();
  }

  /// 测试辅助：按总弧长比例顺序截取多段路径。
  @visibleForTesting
  static List<Path> debugExtractSubPaths(List<Path> paths, double progress) {
    final t = progress.clamp(0.0, 1.0);
    if (t <= 0.0 || paths.isEmpty) {
      return const <Path>[];
    }
    if (t >= 1.0) {
      return paths;
    }

    final metrics = paths.expand((path) => path.computeMetrics()).toList();
    double totalLength = 0.0;
    for (final metric in metrics) {
      totalLength += metric.length;
    }
    if (totalLength <= 0.0) {
      return const <Path>[];
    }

    double remaining = totalLength * t;
    final result = <Path>[];
    for (final metric in metrics) {
      final length = metric.length;
      if (length <= 0.0) {
        continue;
      }
      if (remaining >= length) {
        result.add(metric.extractPath(0.0, length));
        remaining -= length;
        if (remaining <= 0.0) {
          break;
        }
      } else {
        result.add(metric.extractPath(0.0, remaining));
        break;
      }
    }
    return result;
  }

  static List<Path> _buildPresetPaths(ZStrokePathPreset preset, Size size) {
    final w = size.width;
    final h = size.height;
    return switch (preset) {
      ZStrokePathPreset.check => <Path>[
          Path()
            ..moveTo(w * 0.18, h * 0.52)
            ..lineTo(w * 0.42, h * 0.76)
            ..lineTo(w * 0.84, h * 0.26),
        ],
      ZStrokePathPreset.cross => <Path>[
          Path()
            ..moveTo(w * 0.22, h * 0.22)
            ..lineTo(w * 0.78, h * 0.78),
          Path()
            ..moveTo(w * 0.78, h * 0.22)
            ..lineTo(w * 0.22, h * 0.78),
        ],
      ZStrokePathPreset.dash => <Path>[
          Path()
            ..moveTo(w * 0.20, h * 0.50)
            ..lineTo(w * 0.80, h * 0.50),
        ],
    };
  }

  @override
  State<ZStrokePathIcon> createState() => _ZStrokePathIconState();
}

class _ZStrokePathIconState extends State<ZStrokePathIcon>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Timer? _delayTimer;
  bool _waitingDelay = false;
  bool _initialized = false;
  bool _reduced = false;
  Duration _effectiveDuration = Duration.zero;
  Curve _effectiveCurve = Curves.linear;

  bool _syncMotionTokens() {
    final wasReduced = _reduced;
    _reduced = ZMotion.isReduced(context);
    if (widget.progress != null) {
      _effectiveDuration = Duration.zero;
      _effectiveCurve = widget.curve ?? Curves.linear;
    } else {
      _effectiveDuration =
          widget.duration ?? ZMotion.duration(context, (m) => m.fast);
      _effectiveCurve = widget.curve ?? ZMotion.curve(context, (m) => m.enter);
      if (_reduced) {
        _effectiveDuration = Duration.zero;
      }
    }
    return _reduced && !wasReduced;
  }

  void _cancelDelayTimer() {
    _delayTimer?.cancel();
    _delayTimer = null;
    _waitingDelay = false;
  }

  void _completeImmediately({required bool notifyIfDelayChanged}) {
    final wasWaiting = _waitingDelay;
    _cancelDelayTimer();
    final controller = _controller;
    if (controller != null) {
      if (controller.isAnimating) {
        controller.stop();
      }
      controller.value = 1.0;
    }
    if (notifyIfDelayChanged && wasWaiting && mounted) {
      setState(() {});
    }
  }

  void _startSelfAnimation({required bool notifyIfChanged}) {
    _cancelDelayTimer();

    if (widget.progress != null) {
      return;
    }
    if (!widget.animate || _reduced || _effectiveDuration <= Duration.zero) {
      final controller = _controller;
      if (controller != null) {
        if (controller.isAnimating) {
          controller.stop();
        }
        controller.value = 1.0;
      }
      return;
    }

    if (widget.delay > Duration.zero) {
      _waitingDelay = true;
      if (_controller != null && _controller!.isAnimating) {
        _controller!.stop();
      }
      _controller?.value = 0.0;
      _delayTimer = Timer(widget.delay, () {
        if (!mounted) {
          return;
        }
        _delayTimer = null;
        _waitingDelay = false;
        if (widget.progress != null ||
            !widget.animate ||
            _reduced ||
            _effectiveDuration <= Duration.zero) {
          setState(() {});
          return;
        }
        final controller = _controller ??= AnimationController(
          vsync: this,
          duration: _effectiveDuration,
        );
        controller
          ..duration = _effectiveDuration
          ..forward(from: 0.0);
        // 延迟启动时退出等待态，若新建 controller 同时挂载 repaint 监听。
        setState(() {});
      });
      if (notifyIfChanged && mounted) {
        setState(() {});
      }
      return;
    }

    final created = _controller == null;
    final controller = _controller ??= AnimationController(
      vsync: this,
      duration: _effectiveDuration,
    );
    controller
      ..duration = _effectiveDuration
      ..forward(from: 0.0);
    if (created && notifyIfChanged && mounted) {
      setState(() {});
    }
  }

  bool get _isStaticFull => !widget.animate || _reduced;

  double _debugEffectiveProgress() {
    if (_isStaticFull) {
      return 1.0;
    }
    final external = widget.progress;
    if (external != null) {
      return _effectiveCurve.transform(external.value.clamp(0.0, 1.0));
    }
    if (_waitingDelay) {
      return 0.0;
    }
    final controller = _controller;
    if (controller == null) {
      return 1.0;
    }
    return _effectiveCurve.transform(controller.value.clamp(0.0, 1.0));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final turnedReduced = _syncMotionTokens();

    if (!_initialized) {
      _initialized = true;
      _startSelfAnimation(notifyIfChanged: false);
      return;
    }

    if (widget.progress == null) {
      if (turnedReduced ||
          !widget.animate ||
          _effectiveDuration <= Duration.zero) {
        _completeImmediately(notifyIfDelayChanged: false);
      } else if (_controller != null) {
        _controller!.duration = _effectiveDuration;
      }
    }
  }

  @override
  void didUpdateWidget(ZStrokePathIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    final turnedReduced = _syncMotionTokens();

    if (widget.progress != null) {
      _cancelDelayTimer();
      final controller = _controller;
      if (controller != null && controller.isAnimating) {
        controller.stop();
      }
      return;
    }

    if (turnedReduced ||
        !widget.animate ||
        _effectiveDuration <= Duration.zero) {
      _completeImmediately(notifyIfDelayChanged: false);
      return;
    }

    final switchedFromExternal = oldWidget.progress != null;
    final animateTurnedOn = !oldWidget.animate && widget.animate;
    final replayChanged = widget.replayKey != oldWidget.replayKey;
    final presetChanged = widget.preset != oldWidget.preset;

    if (switchedFromExternal ||
        animateTurnedOn ||
        replayChanged ||
        presetChanged) {
      _startSelfAnimation(notifyIfChanged: false);
    } else if (_controller != null) {
      _controller!.duration = _effectiveDuration;
    }
  }

  @override
  void dispose() {
    _cancelDelayTimer();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveStrokeWidth =
        widget.strokeWidth ?? (widget.size * 0.11).clamp(1.75, 4.0);
    final bool isStaticFull = _isStaticFull;
    final Animation<double>? repaint =
        isStaticFull ? null : (widget.progress ?? _controller);
    final double staticProgress =
        isStaticFull ? 1.0 : (_waitingDelay ? 0.0 : 1.0);

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(
        painter: _ZStrokePathPainter(
          preset: widget.preset,
          pathsBuilder: widget.pathsBuilder,
          color: widget.color,
          strokeWidth: effectiveStrokeWidth,
          strokeCap: widget.strokeCap,
          strokeJoin: widget.strokeJoin,
          progressAnimation: repaint,
          staticProgress: staticProgress,
          curve: _effectiveCurve,
        ),
      ),
    );
  }
}

class _ZStrokePathPainter extends CustomPainter {
  _ZStrokePathPainter({
    required this.preset,
    required this.pathsBuilder,
    required this.color,
    required this.strokeWidth,
    required this.strokeCap,
    required this.strokeJoin,
    required this.progressAnimation,
    required this.staticProgress,
    required this.curve,
  }) : super(repaint: progressAnimation);

  final ZStrokePathPreset? preset;
  final ZStrokePathsBuilder? pathsBuilder;
  final Color color;
  final double strokeWidth;
  final StrokeCap strokeCap;
  final StrokeJoin strokeJoin;
  final Animation<double>? progressAnimation;
  final double staticProgress;
  final Curve curve;

  @override
  void paint(Canvas canvas, Size size) {
    final raw = (progressAnimation?.value ?? staticProgress).clamp(0.0, 1.0);
    final t = progressAnimation == null ? raw : curve.transform(raw);
    if (t <= 0.0) {
      return;
    }

    final paths = pathsBuilder != null
        ? pathsBuilder!(size)
        : ZStrokePathIcon._buildPresetPaths(preset!, size);
    if (paths.isEmpty) {
      return;
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = strokeCap
      ..strokeJoin = strokeJoin;

    if (t >= 1.0) {
      for (final path in paths) {
        canvas.drawPath(path, paint);
      }
      return;
    }

    final subPaths = ZStrokePathIcon.debugExtractSubPaths(paths, t);
    for (final path in subPaths) {
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_ZStrokePathPainter oldDelegate) {
    return oldDelegate.preset != preset ||
        oldDelegate.pathsBuilder != pathsBuilder ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.strokeCap != strokeCap ||
        oldDelegate.strokeJoin != strokeJoin ||
        oldDelegate.progressAnimation != progressAnimation ||
        oldDelegate.staticProgress != staticProgress ||
        oldDelegate.curve != curve;
  }
}

/// [ZMicroShake] 命令式触发控制器，可在不重建父子树的前提下触发或取消微抖动。
class ZMicroShakeController extends ChangeNotifier {
  bool _cancelPending = false;

  /// 触发一次水平微抖动。
  void shake() {
    _cancelPending = false;
    notifyListeners();
  }

  /// 取消待执行的延迟抖动并立即停止/复位正在运行的抖动。
  void cancel() {
    _cancelPending = true;
    notifyListeners();
  }
}

/// 内部共享衰减正弦水平微抖动组件（不对外导出）。
///
/// 特点：
/// - 懒加载 [AnimationController]，空闲态不分配控制器、不包裹多余动画壳层；
/// - 动画 tick 期间通过 `AnimatedBuilder` + `Transform.translate` 局部变换，
///   子组件与无关兄弟节点 `0` 次重建；
/// - 首次触发挂载 `AnimatedBuilder` 时通过 `GlobalKey` 保留子组件 `State`；
/// - 抖动中途再次触发时继承当前像素偏移并在前 30% 周期平滑衰减，避免瞬移跳变；
/// - 当 `MediaQuery.disableAnimationsOf(context) == true` 时静默降级不位移。
class ZMicroShake extends StatefulWidget {
  const ZMicroShake({
    super.key,
    required this.child,
    this.controller,
    this.trigger = 0,
    this.playOnMount = false,
    this.amplitude = 3.5,
    this.cycles = 2.0,
    this.decay = 2.5,
    this.duration,
    this.delay = Duration.zero,
  })  : assert(amplitude >= 0),
        assert(cycles > 0),
        assert(decay >= 0);

  final Widget child;
  final ZMicroShakeController? controller;
  final Object trigger;
  final bool playOnMount;
  final double amplitude;
  final double cycles;
  final double decay;
  final Duration? duration;
  final Duration delay;

  /// 计算衰减正弦叠加残余偏移后的水平像素位移。
  ///
  /// - [progress] 在 `[0, 1]` 范围内，到达 `1.0` 时精确归零；
  /// - 波形按首峰幅值归一化，保证峰值精确等于 [amplitude]；
  /// - 中途折返时传入 [carryOffset]，在前 30% 周期内按三次缓出平滑衰减，
  ///   保证 `progress == 0.0` 处偏移精确等于 [carryOffset]。
  @visibleForTesting
  static double evaluateOffset({
    required double progress,
    required double amplitude,
    double cycles = 2.0,
    double decay = 2.5,
    double carryOffset = 0.0,
  }) {
    final t = progress.clamp(0.0, 1.0);
    if (t >= 1.0) {
      return 0.0;
    }

    final omega = 2.0 * math.pi * cycles;
    double wave = 0.0;
    if (amplitude > 0.0) {
      final tPeak = decay == 0.0
          ? 1.0 / (4.0 * cycles)
          : math.atan(omega / decay) / omega;
      final maxVal = (math.exp(-decay * tPeak) * math.sin(omega * tPeak)).abs();
      if (maxVal > 0.0) {
        wave =
            (math.exp(-decay * t) * math.sin(omega * t) / maxVal) * amplitude;
      }
    }

    double carry = 0.0;
    if (carryOffset != 0.0) {
      final u = (t / 0.3).clamp(0.0, 1.0);
      final oneMinusU = 1.0 - u;
      carry = carryOffset * oneMinusU * oneMinusU * oneMinusU;
    }

    final raw = wave + carry;
    final limit = amplitude * 1.25;
    if (limit <= 0.0) {
      return 0.0;
    }
    return raw.clamp(-limit, limit);
  }

  /// 测试辅助：返回当前持有的懒加载 [AnimationController]（触发前为 null）。
  @visibleForTesting
  static AnimationController? debugAnimationControllerOf(
    State<ZMicroShake> state,
  ) {
    return (state as _ZMicroShakeState)._controller;
  }

  /// 测试辅助：返回当前水平偏移像素值。
  @visibleForTesting
  static double debugCurrentOffsetOf(State<ZMicroShake> state) {
    return (state as _ZMicroShakeState)._currentOffset();
  }

  @override
  State<ZMicroShake> createState() => _ZMicroShakeState();
}

class _ZMicroShakeState extends State<ZMicroShake>
    with SingleTickerProviderStateMixin {
  final GlobalKey _childKey = GlobalKey();
  AnimationController? _controller;
  Timer? _delayTimer;
  double _carryOffset = 0.0;
  bool _initialized = false;
  bool _reduced = false;
  Duration _effectiveDuration = Duration.zero;

  double _currentOffset() {
    if (_reduced) {
      return 0.0;
    }
    final controller = _controller;
    if (controller == null) {
      return 0.0;
    }
    return ZMicroShake.evaluateOffset(
      progress: controller.value,
      amplitude: widget.amplitude,
      cycles: widget.cycles,
      decay: widget.decay,
      carryOffset: _carryOffset,
    );
  }

  bool _syncMotionTokens() {
    final wasReduced = _reduced;
    _reduced = ZMotion.isReduced(context);
    _effectiveDuration =
        widget.duration ?? ZMotion.duration(context, (m) => m.normal);
    if (_reduced) {
      _effectiveDuration = Duration.zero;
    }
    return _reduced && !wasReduced;
  }

  void _cancelDelayTimer() {
    _delayTimer?.cancel();
    _delayTimer = null;
  }

  void _resetImmediately() {
    _cancelDelayTimer();
    _carryOffset = 0.0;
    final controller = _controller;
    if (controller != null) {
      if (controller.isAnimating) {
        controller.stop();
      }
      controller.value = 1.0;
    }
  }

  void _handleControllerEvent() {
    if (!mounted) {
      return;
    }
    if (widget.controller?._cancelPending == true) {
      _resetImmediately();
      return;
    }
    _syncMotionTokens();
    _triggerShake(notifyIfCreated: true);
  }

  void _triggerShake({required bool notifyIfCreated}) {
    if (_reduced || _effectiveDuration <= Duration.zero) {
      _cancelDelayTimer();
      return;
    }

    final isAnimating = _controller != null &&
        (_controller!.isAnimating || _controller!.value < 1.0);
    if (widget.delay > Duration.zero && !isAnimating) {
      _cancelDelayTimer();
      _delayTimer = Timer(widget.delay, () {
        if (!mounted) {
          return;
        }
        _delayTimer = null;
        _syncMotionTokens();
        if (_reduced || _effectiveDuration <= Duration.zero) {
          return;
        }
        _startController(notifyIfCreated: true);
      });
      return;
    }

    _cancelDelayTimer();
    _startController(notifyIfCreated: notifyIfCreated);
  }

  void _startController({required bool notifyIfCreated}) {
    final created = _controller == null;
    if (!created && _controller!.value < 1.0) {
      _carryOffset = _currentOffset();
    } else {
      _carryOffset = 0.0;
    }
    final controller = _controller ??= AnimationController(
      vsync: this,
      duration: _effectiveDuration,
    );
    controller
      ..duration = _effectiveDuration
      ..forward(from: 0.0);
    if (created && notifyIfCreated && mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_handleControllerEvent);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final turnedReduced = _syncMotionTokens();

    if (!_initialized) {
      _initialized = true;
      if (widget.playOnMount) {
        _triggerShake(notifyIfCreated: false);
      }
      return;
    }

    if (turnedReduced || _effectiveDuration <= Duration.zero) {
      _resetImmediately();
    } else if (_controller != null) {
      _controller!.duration = _effectiveDuration;
    }
  }

  @override
  void didUpdateWidget(ZMicroShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleControllerEvent);
      widget.controller?.addListener(_handleControllerEvent);
    }

    final turnedReduced = _syncMotionTokens();
    if (turnedReduced || _effectiveDuration <= Duration.zero) {
      _resetImmediately();
      return;
    }
    if (widget.trigger != oldWidget.trigger) {
      _triggerShake(notifyIfCreated: false);
    } else if (_controller != null) {
      _controller!.duration = _effectiveDuration;
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerEvent);
    _cancelDelayTimer();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyedChild = KeyedSubtree(
      key: _childKey,
      child: widget.child,
    );

    final controller = _controller;
    if (controller == null || _reduced) {
      return keyedChild;
    }

    return AnimatedBuilder(
      animation: controller,
      child: keyedChild,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_currentOffset(), 0.0),
          child: child,
        );
      },
    );
  }
}

/// 内部共享触觉反馈封装（不对外导出）。
///
/// 统一检查 `ZMotion.of(context).hapticsEnabled` 与目标平台（仅移动端/HarmonyOS），
/// 在 Web、桌面端或通道异常时安全静默，不向调用方抛出异常。
abstract final class ZHaptics {
  static bool _isSupportedPlatform(TargetPlatform platform) {
    if (kIsWeb) {
      return false;
    }
    return platform == TargetPlatform.iOS ||
        platform == TargetPlatform.android ||
        platform.name == 'ohos';
  }

  static Future<void> _safeInvoke(Future<void> Function() action) async {
    try {
      await action();
    } on PlatformException {
      // 平台拒绝或不支持时安全静默。
    } on MissingPluginException {
      // 测试环境或未注册通道时安全静默。
    } catch (_) {
      // 兜底捕获避免触觉异常阻断业务交互。
    }
  }

  /// 触发轻量选择咔嗒反馈（如切换 Tab、复选框、步进器正常步进）。
  ///
  /// 可传入 [enabled] 覆盖当前上下文的 `ZMotion.of(context).hapticsEnabled`
  /// （例如在根 Overlay 中保留调用方捕获的触觉配置）。
  static void selectionClick(BuildContext context, {bool? enabled}) {
    if (!context.mounted) {
      return;
    }
    if (!(enabled ?? ZMotion.of(context).hapticsEnabled)) {
      return;
    }
    if (!_isSupportedPlatform(defaultTargetPlatform)) {
      return;
    }
    unawaited(_safeInvoke(HapticFeedback.selectionClick));
  }

  /// 触发轻微撞击反馈（如失败提示、步进器触达边界、侧滑越过锁定阈值）。
  ///
  /// 可传入 [enabled] 覆盖当前上下文的 `ZMotion.of(context).hapticsEnabled`。
  static void lightImpact(BuildContext context, {bool? enabled}) {
    if (!context.mounted) {
      return;
    }
    if (!(enabled ?? ZMotion.of(context).hapticsEnabled)) {
      return;
    }
    if (!_isSupportedPlatform(defaultTargetPlatform)) {
      return;
    }
    unawaited(_safeInvoke(HapticFeedback.lightImpact));
  }
}
