import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 表单行布局方向：
/// - [horizontal] 左右并排（默认）
/// - [vertical] 标签在上、输入/内容在下（适合长备注、多行说明）
enum ZFormRowLayout { horizontal, vertical }

/// 表单行右侧内容/值对齐方式。
enum ZFormRowValueAlignment { start, end }

class _ZFormFieldHandle {
  const _ZFormFieldHandle({
    required this.contextGetter,
    required this.validate,
    required this.onServerErrorChanged,
  });

  final BuildContext Function() contextGetter;
  final bool Function() validate;
  final VoidCallback onServerErrorChanged;
}

/// 表单统一控制器（混合架构：驱动原生 [FormState] + 命名字段注册表 + 服务端错误态）。
class ZFormController {
  /// 底层 Flutter 原生 [Form] 的 key，兼容同表单内混排的 `TextFormField` 等标准组件。
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final Map<String, _ZFormFieldHandle> _fields = <String, _ZFormFieldHandle>{};
  final Map<String, String?> _serverErrors = <String, String?>{};

  /// 获取底层 [FormState]。
  FormState? get formState => formKey.currentState;

  void _register(String name, _ZFormFieldHandle handle) {
    _fields[name] = handle;
  }

  void _unregister(String name, _ZFormFieldHandle handle) {
    if (identical(_fields[name], handle)) {
      _fields.remove(name);
    }
  }

  void _clearServerErrorSilently(String name) {
    _serverErrors.remove(name);
  }

  /// 读取字段当前的服务端 / 外部错误文案。
  String? errorOf(String name) => _serverErrors[name];

  /// 设置或清除指定字段的服务端 / 外部错误文案（传 `null` 或空串表示清除）。
  void setError(String name, String? message) {
    if (message == null || message.isEmpty) {
      _serverErrors.remove(name);
    } else {
      _serverErrors[name] = message;
    }
    _fields[name]?.onServerErrorChanged();
  }

  /// 批量设置或清除多个字段的服务端 / 外部错误文案。
  void setErrors(Map<String, String?> errors) {
    final affected = <String>{};
    for (final entry in errors.entries) {
      if (entry.value == null || entry.value!.isEmpty) {
        _serverErrors.remove(entry.key);
      } else {
        _serverErrors[entry.key] = entry.value;
      }
      affected.add(entry.key);
    }
    for (final name in affected) {
      _fields[name]?.onServerErrorChanged();
    }
  }

  /// 清除全部或指定字段的服务端 / 外部错误文案。
  void clearErrors([Iterable<String>? names]) {
    if (names == null) {
      if (_serverErrors.isEmpty) return;
      final affected = _serverErrors.keys.toList();
      _serverErrors.clear();
      for (final name in affected) {
        _fields[name]?.onServerErrorChanged();
      }
      return;
    }
    for (final name in names) {
      if (_serverErrors.remove(name) != null) {
        _fields[name]?.onServerErrorChanged();
      }
    }
  }

  BuildContext? _resolveFirstErrorContext(
    Set<FormFieldState<Object?>> invalidFields,
  ) {
    if (invalidFields.isNotEmpty) {
      return invalidFields.first.context;
    }
    for (final entry in _fields.entries) {
      final err = _serverErrors[entry.key];
      if (err != null && err.isNotEmpty) {
        return entry.value.contextGetter();
      }
    }
    return null;
  }

  bool _hasActiveServerError() {
    for (final entry in _serverErrors.entries) {
      final err = entry.value;
      if (err != null && err.isNotEmpty && _fields.containsKey(entry.key)) {
        return true;
      }
    }
    return _serverErrors.values.any((e) => e != null && e.isNotEmpty);
  }

  /// 同步校验整个表单（同时覆盖命名 [ZFormField] 与混排的原生 `FormField`），
  /// 并在校验失败时默认滚动定位到首个错误字段。
  bool validate({
    bool scrollToFirstError = true,
    double scrollAlignment = 0.2,
    Duration scrollDuration = ZMotion.normal,
    Curve scrollCurve = Curves.easeOutCubic,
  }) {
    final invalidFields =
        formState?.validateGranularly() ?? const <FormFieldState<Object?>>{};
    final hasServerError = _hasActiveServerError();
    if (invalidFields.isEmpty && !hasServerError) {
      return true;
    }

    if (scrollToFirstError) {
      final firstContext = _resolveFirstErrorContext(invalidFields);
      if (firstContext != null && firstContext.mounted) {
        unawaited(
          Scrollable.ensureVisible(
            firstContext,
            alignment: scrollAlignment,
            duration: scrollDuration,
            curve: scrollCurve,
          ),
        );
      }
    }
    return false;
  }

  /// 异步校验整个表单并等待滚动定位到首个错误字段完成。
  Future<bool> validateAndScroll({
    double scrollAlignment = 0.2,
    Duration scrollDuration = ZMotion.normal,
    Curve scrollCurve = Curves.easeOutCubic,
  }) async {
    final invalidFields =
        formState?.validateGranularly() ?? const <FormFieldState<Object?>>{};
    final hasServerError = _hasActiveServerError();
    if (invalidFields.isEmpty && !hasServerError) {
      return true;
    }

    final firstContext = _resolveFirstErrorContext(invalidFields);
    if (firstContext != null && firstContext.mounted) {
      await Scrollable.ensureVisible(
        firstContext,
        alignment: scrollAlignment,
        duration: scrollDuration,
        curve: scrollCurve,
      );
    }
    return false;
  }

  /// 仅校验指定命名字段（含检查其服务端 / 外部错误）。
  bool validateField(String name) {
    final handle = _fields[name];
    final hasServerError =
        _serverErrors[name] != null && _serverErrors[name]!.isNotEmpty;
    if (handle == null) {
      return !hasServerError;
    }
    final localValid = handle.validate();
    return localValid && !hasServerError;
  }

  /// 滚动到指定命名字段。
  Future<void> scrollToField(
    String name, {
    double alignment = 0.2,
    Duration duration = ZMotion.normal,
    Curve curve = Curves.easeOutCubic,
  }) async {
    final handle = _fields[name];
    if (handle == null) return;
    final ctx = handle.contextGetter();
    if (!ctx.mounted) return;
    await Scrollable.ensureVisible(
      ctx,
      alignment: alignment,
      duration: duration,
      curve: curve,
    );
  }

  /// 重置表单值并清空所有服务端错误。
  void reset() {
    final affected = _serverErrors.keys.toList();
    _serverErrors.clear();
    formState?.reset();
    for (final name in affected) {
      _fields[name]?.onServerErrorChanged();
    }
  }

  /// 触发原生 [FormState.save]。
  void save() {
    formState?.save();
  }
}

/// 表单作用域，向子树透传控制器与表单级默认配置。
class ZFormScope extends InheritedWidget {
  const ZFormScope({
    super.key,
    required this.controller,
    required this.disabled,
    required this.readOnly,
    required this.autovalidateMode,
    this.layout,
    this.valueAlignment,
    required super.child,
  });

  final ZFormController? controller;
  final bool disabled;
  final bool readOnly;
  final ZFormRowLayout? layout;
  final ZFormRowValueAlignment? valueAlignment;
  final AutovalidateMode autovalidateMode;

  static ZFormScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ZFormScope>();
  }

  @override
  bool updateShouldNotify(ZFormScope oldWidget) {
    return controller != oldWidget.controller ||
        disabled != oldWidget.disabled ||
        readOnly != oldWidget.readOnly ||
        layout != oldWidget.layout ||
        valueAlignment != oldWidget.valueAlignment ||
        autovalidateMode != oldWidget.autovalidateMode;
  }
}

/// 跨端统一表单容器（混合架构：原生 [Form] + [ZFormScope] + [ZFormController]）。
class ZForm extends StatefulWidget {
  const ZForm({
    super.key,
    required this.child,
    this.controller,
    this.disabled = false,
    this.readOnly = false,
    this.layout,
    this.valueAlignment,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.onChanged,
    this.canPop,
    this.onPopInvokedWithResult,
  });

  final Widget child;
  final ZFormController? controller;
  final bool disabled;
  final bool readOnly;
  final ZFormRowLayout? layout;
  final ZFormRowValueAlignment? valueAlignment;
  final AutovalidateMode autovalidateMode;
  final VoidCallback? onChanged;
  final bool? canPop;
  final PopInvokedWithResultCallback<Object?>? onPopInvokedWithResult;

  /// 获取上层 [ZForm] 关联的 [ZFormController]。
  static ZFormController? maybeControllerOf(BuildContext context) {
    return ZFormScope.maybeOf(context)?.controller;
  }

  @override
  State<ZForm> createState() => _ZFormState();
}

class _ZFormState extends State<ZForm> {
  ZFormController? _ownedController;

  ZFormController get _effectiveController {
    if (widget.controller != null) return widget.controller!;
    _ownedController ??= ZFormController();
    return _ownedController!;
  }

  @override
  void didUpdateWidget(ZForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != null && _ownedController != null) {
      _ownedController = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _effectiveController;
    return ZFormScope(
      controller: controller,
      disabled: widget.disabled,
      readOnly: widget.readOnly,
      layout: widget.layout,
      valueAlignment: widget.valueAlignment,
      autovalidateMode: widget.autovalidateMode,
      child: Form(
        key: controller.formKey,
        autovalidateMode: widget.autovalidateMode,
        onChanged: widget.onChanged,
        canPop: widget.canPop,
        onPopInvokedWithResult: widget.onPopInvokedWithResult,
        child: widget.child,
      ),
    );
  }
}

/// 表单卡片分组容器：替代业务侧重复手写的圆角 `ClipRRect + DecoratedBox + Column`。
/// 仅引用组件层 tokens（`context.zTokens.form`）。
class ZFormGroup extends StatelessWidget {
  const ZFormGroup({
    super.key,
    required this.children,
    this.title,
    this.footer,
    this.inset = false,
    this.bordered = false,
    this.backgroundColor,
    this.borderRadius,
  });

  final List<Widget> children;
  final String? title;
  final String? footer;
  final bool inset;
  final bool bordered;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.form;
    final effectiveRadius =
        borderRadius ?? BorderRadius.all(Radius.circular(t.groupRadius));
    final hasTitle = title != null && title!.isNotEmpty;
    final hasFooter = footer != null && footer!.isNotEmpty;

    Widget body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasTitle)
          Padding(
            padding: EdgeInsets.fromLTRB(
              t.headerPaddingH,
              t.headerPaddingTop,
              t.headerPaddingH,
              t.headerPaddingBottom,
            ),
            child: Text(
              title!,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.caption.copyWith(color: t.headerColor),
            ),
          ),
        ClipRRect(
          borderRadius: effectiveRadius,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: backgroundColor ?? t.groupBg,
              borderRadius: effectiveRadius,
              border: bordered
                  ? Border.all(
                      color: t.groupBorderColor,
                      width: t.groupBorderWidth,
                    )
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
        if (hasFooter)
          Padding(
            padding: EdgeInsets.fromLTRB(
              t.footerPaddingH,
              t.footerPaddingTop,
              t.footerPaddingH,
              t.footerPaddingBottom,
            ),
            child: Text(
              footer!,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.caption.copyWith(color: t.footerColor),
            ),
          ),
      ],
    );

    if (inset) {
      body = Padding(
        padding: EdgeInsets.symmetric(horizontal: t.insetPaddingH),
        child: body,
      );
    }

    return body;
  }
}

/// 桥接 [ZFormController]、[ZFormScope] 与原生 [FormField] 的通用表单字段。
class ZFormField<T> extends FormField<T> {
  ZFormField({
    super.key,
    this.name,
    super.initialValue,
    this.controlledValue,
    this.syncControlledValue = false,
    super.validator,
    super.onSaved,
    super.autovalidateMode,
    super.enabled = true,
    super.restorationId,
    this.onReset,
    required Widget Function(ZFormFieldState<T> field) builder,
  }) : super(
          builder: (state) => builder(state as ZFormFieldState<T>),
        );

  final String? name;
  final T? controlledValue;
  final bool syncControlledValue;
  final VoidCallback? onReset;

  @override
  ZFormFieldState<T> createState() => ZFormFieldState<T>();
}

/// [ZFormField] 对应的状态对象。
class ZFormFieldState<T> extends FormFieldState<T> {
  ZFormScope? _scope;
  ZFormController? _attachedController;
  String? _registeredName;
  late final _ZFormFieldHandle _handle;

  @override
  ZFormField<T> get widget => super.widget as ZFormField<T>;

  String? get _serverError {
    final name = widget.name;
    if (name == null) return null;
    return _attachedController?.errorOf(name);
  }

  /// 当前字段合并服务端错误与本地 validator 后的错误文案。
  @override
  String? get errorText => _serverError ?? super.errorText;

  @override
  bool get hasError =>
      (_serverError != null && _serverError!.isNotEmpty) || super.hasError;

  @override
  bool get isValid =>
      (_serverError == null || _serverError!.isEmpty) && super.isValid;

  /// 字段是否处于禁用态（自身禁用或上层 [ZForm] 禁用）。
  bool get isDisabled => !widget.enabled || (_scope?.disabled ?? false);

  /// 字段是否处于上层 [ZForm] 的只读态。
  bool get isReadOnly => _scope?.readOnly ?? false;

  @override
  void initState() {
    super.initState();
    _handle = _ZFormFieldHandle(
      contextGetter: () => context,
      validate: validate,
      onServerErrorChanged: () {
        if (mounted) {
          setState(() {});
        }
      },
    );
  }

  void _syncRegistration() {
    final nextController = _scope?.controller;
    final nextName = widget.name;
    if (_attachedController == nextController && _registeredName == nextName) {
      return;
    }
    if (_registeredName != null) {
      _attachedController?._unregister(_registeredName!, _handle);
    }
    _attachedController = nextController;
    _registeredName = nextName;
    if (_registeredName != null) {
      _attachedController?._register(_registeredName!, _handle);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = ZFormScope.maybeOf(context);
    _syncRegistration();
  }

  @override
  void didUpdateWidget(ZFormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.name != oldWidget.name) {
      _syncRegistration();
    }
    if (widget.syncControlledValue && widget.controlledValue != value) {
      setValue(widget.controlledValue);
      if (widget.controlledValue != oldWidget.controlledValue &&
          widget.name != null) {
        _attachedController?._clearServerErrorSilently(widget.name!);
      }
    }
  }

  @override
  void dispose() {
    if (_registeredName != null) {
      _attachedController?._unregister(_registeredName!, _handle);
    }
    super.dispose();
  }

  @override
  void didChange(T? value) {
    final name = widget.name;
    if (name != null) {
      _attachedController?._clearServerErrorSilently(name);
    }
    super.didChange(value);
  }

  @override
  void reset() {
    final name = widget.name;
    if (name != null) {
      _attachedController?._clearServerErrorSilently(name);
    }
    widget.onReset?.call();
    super.reset();
  }
}
