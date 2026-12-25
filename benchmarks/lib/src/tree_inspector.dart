import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Deterministic structural snapshot of a rendered widget subtree.
class SubtreeSnapshot {
  const SubtreeSnapshot({
    required this.elements,
    required this.renderObjects,
    required this.statefulElements,
    required this.animatedWidgets,
    required this.repaintBoundaries,
    required this.activeTickers,
    required this.hasScheduledFrame,
  });

  final int elements;
  final int renderObjects;
  final int statefulElements;
  final int animatedWidgets;
  final int repaintBoundaries;
  final int activeTickers;
  final int hasScheduledFrame;

  Map<String, int> toMetricMap({Map<String, int> extra = const {}}) =>
      <String, int>{
        'elements': elements,
        'renderObjects': renderObjects,
        'statefulElements': statefulElements,
        'animatedWidgets': animatedWidgets,
        'repaintBoundaries': repaintBoundaries,
        'activeTickers': activeTickers,
        'hasScheduledFrame': hasScheduledFrame,
        ...extra,
      };
}

/// Inspects [root] and all its descendants to produce deterministic tree counts.
///
/// Uses only standard Flutter framework APIs so the same probe works across
/// arbitrary historical commits during `git worktree` A/B comparisons.
SubtreeSnapshot inspectSubtree(Element root) {
  var elements = 0;
  var renderObjects = 0;
  var statefulElements = 0;
  var animatedWidgets = 0;
  var repaintBoundaries = 0;

  void visit(Element element) {
    elements++;
    final widget = element.widget;

    if (element is RenderObjectElement) {
      renderObjects++;
      if (element.renderObject is RenderRepaintBoundary) {
        repaintBoundaries++;
      }
    }
    if (element is StatefulElement) {
      statefulElements++;
    }
    if (widget is ImplicitlyAnimatedWidget || widget is AnimatedWidget) {
      animatedWidgets++;
    }

    element.visitChildElements(visit);
  }

  visit(root);

  final scheduler = SchedulerBinding.instance;
  return SubtreeSnapshot(
    elements: elements,
    renderObjects: renderObjects,
    statefulElements: statefulElements,
    animatedWidgets: animatedWidgets,
    repaintBoundaries: repaintBoundaries,
    activeTickers: scheduler.transientCallbackCount,
    hasScheduledFrame: scheduler.hasScheduledFrame ? 1 : 0,
  );
}

/// Counts dirty-widget rebuilds triggered during [action].
///
/// If [scope] is provided, only rebuilds of [scope] itself or its descendants
/// are counted (isolating the measured component or demo page from host
/// scaffold rebuilds).
Future<int> countRebuilds(
  Future<void> Function() action, {
  Element? scope,
}) async {
  var count = 0;
  final previous = debugOnRebuildDirtyWidget;
  debugOnRebuildDirtyWidget = (Element element, bool builtOnce) {
    previous?.call(element, builtOnce);
    if (scope == null || _isSameOrDescendantOf(element, scope)) {
      count++;
    }
  };
  try {
    await action();
  } finally {
    debugOnRebuildDirtyWidget = previous;
  }
  return count;
}

bool _isSameOrDescendantOf(Element element, Element ancestor) {
  if (identical(element, ancestor)) {
    return true;
  }
  var found = false;
  element.visitAncestorElements((parent) {
    if (identical(parent, ancestor)) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}
