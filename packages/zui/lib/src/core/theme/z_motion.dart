import 'package:flutter/material.dart';

import 'z_tokens.dart';

/// 组件库双轨动效方案（Spatial 空间位移/缩放 + Effects 颜色/透明度）。
///
/// - **Spatial**（[fastSpatial] / [defaultSpatial] / [slowSpatial]）：用于位置、尺寸、缩放、形变，
///   允许轻微弹性回弹。
/// - **Effects**（[fastEffects] / [defaultEffects]）：用于颜色、透明度、阴影，
///   临界阻尼（阻尼比 ≥ 1.0），严禁过冲闪烁。
///
/// 默认提供两套内置预设：
/// - [ZMotionScheme.standard]：高效克制（Productive），适合高频表单与业务流程。
/// - [ZMotionScheme.expressive]：轻盈灵动（Expressive），适合强调态与反馈时刻。
@immutable
class ZMotionScheme {
  const ZMotionScheme({
    required this.fast,
    required this.normal,
    required this.slow,
    required this.exitFast,
    required this.exitNormal,
    required this.standardCurve,
    required this.enter,
    required this.exit,
    required this.effects,
    required this.fastSpatial,
    required this.defaultSpatial,
    required this.slowSpatial,
    required this.fastEffects,
    required this.defaultEffects,
    this.micro = const Duration(milliseconds: 80),
    this.pulse = const Duration(milliseconds: 1700),
    this.hapticsEnabled = true,
  });

  /// 高效克制（Productive）默认动效方案。
  static const ZMotionScheme standard = ZMotionScheme(
    fast: Duration(milliseconds: 150),
    normal: Duration(milliseconds: 250),
    slow: Duration(milliseconds: 350),
    exitFast: Duration(milliseconds: 100),
    exitNormal: Duration(milliseconds: 175),
    standardCurve: Cubic(0.2, 0.0, 0.0, 1.0),
    enter: Cubic(0.05, 0.7, 0.1, 1.0),
    exit: Cubic(0.3, 0.0, 0.8, 0.15),
    effects: Curves.easeOutCubic,
    fastSpatial: SpringDescription(mass: 1.0, stiffness: 900.0, damping: 57.0),
    defaultSpatial:
        SpringDescription(mass: 1.0, stiffness: 500.0, damping: 42.0),
    slowSpatial: SpringDescription(mass: 1.0, stiffness: 280.0, damping: 32.0),
    fastEffects: SpringDescription(mass: 1.0, stiffness: 1400.0, damping: 75.0),
    defaultEffects:
        SpringDescription(mass: 1.0, stiffness: 800.0, damping: 57.0),
    micro: Duration(milliseconds: 80),
    pulse: Duration(milliseconds: 1700),
    hapticsEnabled: true,
  );

  /// 灵动表现（Expressive）动效方案，空间弹簧略带回弹，效果弹簧仍保持临界阻尼。
  static const ZMotionScheme expressive = ZMotionScheme(
    fast: Duration(milliseconds: 150),
    normal: Duration(milliseconds: 250),
    slow: Duration(milliseconds: 350),
    exitFast: Duration(milliseconds: 100),
    exitNormal: Duration(milliseconds: 175),
    standardCurve: Cubic(0.2, 0.0, 0.0, 1.0),
    enter: Cubic(0.05, 0.7, 0.1, 1.0),
    exit: Cubic(0.3, 0.0, 0.8, 0.15),
    effects: Curves.easeOutCubic,
    fastSpatial: SpringDescription(mass: 1.0, stiffness: 800.0, damping: 45.0),
    defaultSpatial:
        SpringDescription(mass: 1.0, stiffness: 380.0, damping: 31.0),
    slowSpatial: SpringDescription(mass: 1.0, stiffness: 200.0, damping: 23.0),
    fastEffects: SpringDescription(mass: 1.0, stiffness: 1400.0, damping: 75.0),
    defaultEffects:
        SpringDescription(mass: 1.0, stiffness: 800.0, damping: 57.0),
    micro: Duration(milliseconds: 80),
    pulse: Duration(milliseconds: 1700),
    hapticsEnabled: true,
  );

  final Duration fast;
  final Duration normal;
  final Duration slow;
  final Duration exitFast;
  final Duration exitNormal;

  final Curve standardCurve;
  final Curve enter;
  final Curve exit;
  final Curve effects;

  final SpringDescription fastSpatial;
  final SpringDescription defaultSpatial;
  final SpringDescription slowSpatial;
  final SpringDescription fastEffects;
  final SpringDescription defaultEffects;

  /// 按压微缩与高频瞬时反馈时长（默认 80ms）。
  final Duration micro;

  /// 时间轴当前节点等循环呼吸脉冲周期（默认 1700ms）。
  final Duration pulse;

  /// 是否全局允许触发触觉反馈（默认 true，便于业务或测试统一开关）。
  final bool hapticsEnabled;

  ZMotionScheme copyWith({
    Duration? fast,
    Duration? normal,
    Duration? slow,
    Duration? exitFast,
    Duration? exitNormal,
    Curve? standardCurve,
    Curve? enter,
    Curve? exit,
    Curve? effects,
    SpringDescription? fastSpatial,
    SpringDescription? defaultSpatial,
    SpringDescription? slowSpatial,
    SpringDescription? fastEffects,
    SpringDescription? defaultEffects,
    Duration? micro,
    Duration? pulse,
    bool? hapticsEnabled,
  }) {
    return ZMotionScheme(
      fast: fast ?? this.fast,
      normal: normal ?? this.normal,
      slow: slow ?? this.slow,
      exitFast: exitFast ?? this.exitFast,
      exitNormal: exitNormal ?? this.exitNormal,
      standardCurve: standardCurve ?? this.standardCurve,
      enter: enter ?? this.enter,
      exit: exit ?? this.exit,
      effects: effects ?? this.effects,
      fastSpatial: fastSpatial ?? this.fastSpatial,
      defaultSpatial: defaultSpatial ?? this.defaultSpatial,
      slowSpatial: slowSpatial ?? this.slowSpatial,
      fastEffects: fastEffects ?? this.fastEffects,
      defaultEffects: defaultEffects ?? this.defaultEffects,
      micro: micro ?? this.micro,
      pulse: pulse ?? this.pulse,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }

  static bool _springEquals(SpringDescription a, SpringDescription b) =>
      a.mass == b.mass && a.stiffness == b.stiffness && a.damping == b.damping;

  static int _springHash(SpringDescription s) =>
      Object.hash(s.mass, s.stiffness, s.damping);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZMotionScheme &&
        other.fast == fast &&
        other.normal == normal &&
        other.slow == slow &&
        other.exitFast == exitFast &&
        other.exitNormal == exitNormal &&
        other.standardCurve == standardCurve &&
        other.enter == enter &&
        other.exit == exit &&
        other.effects == effects &&
        _springEquals(other.fastSpatial, fastSpatial) &&
        _springEquals(other.defaultSpatial, defaultSpatial) &&
        _springEquals(other.slowSpatial, slowSpatial) &&
        _springEquals(other.fastEffects, fastEffects) &&
        _springEquals(other.defaultEffects, defaultEffects) &&
        other.micro == micro &&
        other.pulse == pulse &&
        other.hapticsEnabled == hapticsEnabled;
  }

  @override
  int get hashCode => Object.hash(
        fast,
        normal,
        slow,
        exitFast,
        exitNormal,
        standardCurve,
        enter,
        exit,
        effects,
        _springHash(fastSpatial),
        _springHash(defaultSpatial),
        _springHash(slowSpatial),
        _springHash(fastEffects),
        _springHash(defaultEffects),
        micro,
        pulse,
        hapticsEnabled,
      );
}

/// 动效时长、曲线、弹簧容差与减弱动效策略工具集。
abstract final class ZMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);
  static const Duration exitFast = Duration(milliseconds: 100);
  static const Duration exitNormal = Duration(milliseconds: 175);

  static const Curve standardCurve = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve enterCurve = Cubic(0.05, 0.7, 0.1, 1.0);
  static const Curve exitCurve = Cubic(0.3, 0.0, 0.8, 0.15);
  static const Curve effectsCurve = Curves.easeOutCubic;

  /// 归一化进度（0..1）弹簧收敛容差。
  static const Tolerance springTolerance = Tolerance(
    distance: 0.005,
    velocity: 0.05,
  );

  /// 像素位移弹簧收敛容差。
  static const Tolerance pixelTolerance = Tolerance(
    distance: 0.5,
    velocity: 5.0,
  );

  /// 读取当前上下文挂载的 [ZMotionScheme]。
  static ZMotionScheme of(BuildContext context) => context.zTokens.motion;

  /// 返回当前上下文是否启用了系统减弱动效设置。
  static bool isReduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// 当前上下文是否允许执行空间位移/缩放动画。
  static bool shouldAnimateSpatial(BuildContext context) => !isReduced(context);

  /// 根据系统减弱动效设置解析动效时长；启用减弱动效时返回 [Duration.zero]。
  static Duration resolve(BuildContext context, Duration duration) =>
      isReduced(context) ? Duration.zero : duration;

  /// 读取当前上下文 [ZMotionScheme] 中指定字段的时长；启用减弱动效时返回 [Duration.zero]。
  static Duration duration(
    BuildContext context,
    Duration Function(ZMotionScheme m) selector,
  ) =>
      resolve(context, selector(of(context)));

  /// 读取当前上下文 [ZMotionScheme] 中指定字段的缓动曲线。
  static Curve curve(
    BuildContext context,
    Curve Function(ZMotionScheme m) selector,
  ) =>
      selector(of(context));

  /// 越界拖拽非线性橡皮筋阻尼函数，保留 [overscroll] 符号；[dimension] ≤ 0 时返回 0。
  static double rubberBand(
    double overscroll,
    double dimension, {
    double factor = 0.55,
  }) {
    if (dimension <= 0 || overscroll == 0) {
      return 0.0;
    }
    final abs = overscroll.abs();
    final damped =
        (1.0 - (1.0 / ((abs * factor / dimension) + 1.0))) * dimension;
    return overscroll.isNegative ? -damped : damped;
  }
}
