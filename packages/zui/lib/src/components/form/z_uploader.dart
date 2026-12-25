import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';
import 'z_form.dart';

/// 上传附件状态。
enum ZUploadStatus { idle, uploading, done, failed }

/// 单个上传附件数据模型（纯 UI，不含任何原生插件对象）。
@immutable
class ZUploadFile {
  const ZUploadFile({
    required this.id,
    this.name,
    this.status = ZUploadStatus.done,
    this.progress,
    this.errorMessage,
    this.imageProvider,
    this.previewBuilder,
    this.deletable = true,
    this.extra,
  });

  final String id;
  final String? name;
  final ZUploadStatus status;

  /// 上传进度 `0.0 ~ 1.0`；为 `null` 时显示不定态进度。
  final double? progress;
  final String? errorMessage;
  final ImageProvider? imageProvider;
  final WidgetBuilder? previewBuilder;
  final bool deletable;
  final Object? extra;

  ZUploadFile copyWith({
    String? id,
    String? name,
    ZUploadStatus? status,
    double? progress,
    String? errorMessage,
    ImageProvider? imageProvider,
    WidgetBuilder? previewBuilder,
    bool? deletable,
    Object? extra,
  }) {
    return ZUploadFile(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      imageProvider: imageProvider ?? this.imageProvider,
      previewBuilder: previewBuilder ?? this.previewBuilder,
      deletable: deletable ?? this.deletable,
      extra: extra ?? this.extra,
    );
  }
}

/// 跨端通用文件/图片上传组件（纯 UI 网格 + 状态机 + 回调槽位，零原生插件强依赖）。
/// 原生选图、拍照、压缩、分片上传与全屏预览能力请由宿主 App 通过回调槽位注入，
/// 详见仓库根目录 `TODOS.md`。
class ZUploader extends StatelessWidget {
  const ZUploader({
    super.key,
    required this.files,
    this.maxCount = 9,
    this.columns = 4,
    this.disabled = false,
    this.deletable = true,
    this.showUploadTile = true,
    this.uploadText,
    this.onPick,
    this.onDelete,
    this.onRetry,
    this.onPreview,
    this.semanticLabel,
    this.name,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
  })  : assert(maxCount >= 0, 'maxCount must be >= 0'),
        assert(columns >= 1, 'columns must be >= 1');

  /// 添加上传格子 Key。
  static const Key addTileKey = ValueKey<String>('z_uploader_add');

  /// 指定索引文件删除按钮 Key。
  static Key deleteKey(int index) => ValueKey<String>('z_uploader_del_$index');

  /// 指定索引文件卡片 Key。
  static Key fileKey(int index) => ValueKey<String>('z_uploader_file_$index');

  final List<ZUploadFile> files;
  final int maxCount;
  final int columns;
  final bool disabled;
  final bool deletable;
  final bool showUploadTile;
  final String? uploadText;
  final VoidCallback? onPick;
  final void Function(ZUploadFile file, int index)? onDelete;
  final void Function(ZUploadFile file, int index)? onRetry;
  final void Function(ZUploadFile file, int index)? onPreview;
  final String? semanticLabel;

  /// [ZForm] 集成字段。
  final String? name;
  final FormFieldValidator<List<ZUploadFile>>? validator;
  final FormFieldSetter<List<ZUploadFile>>? onSaved;
  final AutovalidateMode? autovalidateMode;

  Widget _buildFileTile(
    BuildContext context,
    ZUploadFile file,
    int index,
    double tileSize,
    bool effectiveDisabled,
  ) {
    final t = context.zTokens.uploader;
    final l10n = context.zL10n;
    final canDelete = deletable && file.deletable && !effectiveDisabled;

    Widget content;
    if (file.previewBuilder != null) {
      content = file.previewBuilder!(context);
    } else if (file.imageProvider != null) {
      content = Image(
        image: file.imageProvider!,
        fit: BoxFit.cover,
        width: tileSize,
        height: tileSize,
      );
    } else {
      content = Container(
        color: t.tileBg,
        padding: const EdgeInsets.all(ZSpacing.s2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.insert_drive_file_outlined,
              size: 24,
              color: t.uploadIconColor,
            ),
            if (file.name != null && file.name!.isNotEmpty) ...[
              const SizedBox(height: ZSpacing.s1),
              Text(
                file.name!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.tag.copyWith(color: t.uploadTextColor),
              ),
            ],
          ],
        ),
      );
    }

    Widget? statusOverlay;
    if (file.status == ZUploadStatus.uploading) {
      final pct = file.progress == null
          ? null
          : '${(file.progress!.clamp(0.0, 1.0) * 100).round()}%';
      statusOverlay = ColoredBox(
        color: t.statusScrim,
        child: Padding(
          padding: const EdgeInsets.all(ZSpacing.s1),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  value: file.progress?.clamp(0.0, 1.0),
                  strokeWidth: 2,
                  color: t.statusTextColor,
                  backgroundColor: t.statusTextColor.withValues(alpha: 0.3),
                ),
              ),
              const SizedBox(height: ZSpacing.s1),
              Text(
                pct ?? l10n.uploaderUploading,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.tag.copyWith(color: t.statusTextColor),
              ),
            ],
          ),
        ),
      );
    } else if (file.status == ZUploadStatus.failed) {
      statusOverlay = ColoredBox(
        color: t.errorBg.withValues(alpha: 0.92),
        child: Padding(
          padding: const EdgeInsets.all(ZSpacing.s1),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.refresh_rounded,
                size: 20,
                color: t.errorColor,
              ),
              const SizedBox(height: 2),
              Text(
                file.errorMessage ?? l10n.uploaderRetry,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.tag.copyWith(color: t.errorColor),
              ),
            ],
          ),
        ),
      );
    }

    final onTileTap = effectiveDisabled
        ? null
        : file.status == ZUploadStatus.failed
            ? (onRetry == null ? null : () => onRetry!(file, index))
            : (onPreview == null ? null : () => onPreview!(file, index));

    final tileLabel = file.status == ZUploadStatus.failed
        ? '${file.name ?? l10n.uploaderFailed}, ${l10n.uploaderRetry}'
        : file.status == ZUploadStatus.uploading
            ? '${file.name ?? ''}, ${l10n.uploaderUploading}'
            : (file.name ?? l10n.uploaderSemanticLabel);

    return SizedBox(
      width: tileSize,
      height: tileSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Semantics(
              button: onTileTap != null,
              label: tileLabel,
              child: ZPressable(
                key: fileKey(index),
                disabled: onTileTap == null,
                onTap: onTileTap,
                borderRadius: BorderRadius.circular(t.tileRadius),
                semanticButton: false,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(t.tileRadius),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.tileBg,
                      borderRadius: BorderRadius.circular(t.tileRadius),
                      border: Border.all(color: t.tileBorderColor, width: 1),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        content,
                        if (statusOverlay != null) statusOverlay,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (canDelete)
            Positioned(
              top: -12,
              right: -12,
              child: Semantics(
                button: true,
                label: l10n.uploaderDelete,
                child: ZPressable(
                  key: deleteKey(index),
                  onTap: onDelete == null ? null : () => onDelete!(file, index),
                  minWidth: t.minTouchTarget,
                  minHeight: t.minTouchTarget,
                  borderRadius: BorderRadius.circular(ZRadius.pill),
                  semanticButton: false,
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12, right: 12),
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: t.deleteBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 12,
                          color: t.deleteIconColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAddTile(
    BuildContext context,
    double tileSize,
    bool effectiveDisabled,
  ) {
    final t = context.zTokens.uploader;
    final l10n = context.zL10n;
    final label = uploadText ?? l10n.uploaderAdd;
    final enabled = !effectiveDisabled && onPick != null;

    return SizedBox(
      width: tileSize,
      height: tileSize,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: label,
        child: ZPressable(
          key: addTileKey,
          disabled: !enabled,
          onTap: enabled ? onPick : null,
          minWidth: t.minTouchTarget,
          minHeight: t.minTouchTarget,
          borderRadius: BorderRadius.circular(t.tileRadius),
          semanticButton: false,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: effectiveDisabled ? context.zTokens.disabledBg : t.tileBg,
              borderRadius: BorderRadius.circular(t.tileRadius),
              border: Border.all(color: t.tileBorderColor, width: 1),
            ),
            child: Padding(
              padding: const EdgeInsets.all(ZSpacing.s1),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 24,
                    color: effectiveDisabled
                        ? context.zTokens.disabledText
                        : t.uploadIconColor,
                  ),
                  if (label.isNotEmpty) ...[
                    const SizedBox(height: ZSpacing.s1 / 2),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.tag.copyWith(
                          color: effectiveDisabled
                              ? context.zTokens.disabledText
                              : t.uploadTextColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(
    BuildContext context,
    ZFormFieldState<List<ZUploadFile>>? field,
  ) {
    final t = context.zTokens.uploader;
    final l10n = context.zL10n;
    final effectiveDisabled = disabled || (field?.isDisabled ?? false);
    final canAddMore = showUploadTile && files.length < maxCount;

    final grid = Semantics(
      label: semanticLabel ?? l10n.uploaderSemanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gap = t.gridGap;
          final available =
              constraints.maxWidth.isFinite ? constraints.maxWidth : 328.0;
          final tileSize = ((available - gap * (columns - 1)) / columns)
              .floorToDouble()
              .clamp(
                t.minTouchTarget,
                160.0,
              );

          final children = <Widget>[
            for (var i = 0; i < files.length; i++)
              _buildFileTile(context, files[i], i, tileSize, effectiveDisabled),
            if (canAddMore) _buildAddTile(context, tileSize, effectiveDisabled),
          ];

          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: children,
          );
        },
      ),
    );

    if (field == null || !field.hasError || field.errorText == null) {
      return grid;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        grid,
        const SizedBox(height: ZSpacing.s1),
        Text(
          field.errorText!,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: ZTextStyles.caption.copyWith(color: context.zTokens.danger),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final attachForm = name != null || validator != null || onSaved != null;
    if (!attachForm) {
      return _buildGrid(context, null);
    }

    return ZFormField<List<ZUploadFile>>(
      name: name,
      initialValue: files,
      controlledValue: files,
      syncControlledValue: true,
      validator: validator,
      onSaved: onSaved,
      autovalidateMode: autovalidateMode,
      enabled: !disabled,
      builder: (field) => _buildGrid(context, field),
    );
  }
}
