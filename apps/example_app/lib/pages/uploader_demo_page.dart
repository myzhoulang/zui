import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Uploader 上传器演示页（纯 UI + 回调槽位，不依赖任何原生选图插件）。
class UploaderDemoPage extends StatefulWidget {
  const UploaderDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<UploaderDemoPage> createState() => _UploaderDemoPageState();
}

class _UploaderDemoPageState extends State<UploaderDemoPage> {
  int _seed = 3;
  final List<ZUploadFile> _files = [
    const ZUploadFile(
      id: '1',
      name: 'invoice_01.pdf',
      status: ZUploadStatus.done,
    ),
    const ZUploadFile(
      id: '2',
      name: 'hotel_bill.jpg',
      status: ZUploadStatus.uploading,
      progress: 0.62,
    ),
    const ZUploadFile(
      id: '3',
      name: 'train_ticket.png',
      status: ZUploadStatus.failed,
    ),
  ];

  void _mockPick() {
    setState(() {
      _seed++;
      _files.add(
        ZUploadFile(
          id: '$_seed',
          name: 'receipt_$_seed.jpg',
          status: ZUploadStatus.done,
        ),
      );
    });
    showZToast(context, '已通过 onPick 回调模拟添加附件');
  }

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    return DemoPageScaffold(
      title: isZh ? 'Uploader 上传' : 'Uploader',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '纯 UI 状态机与回调槽位' : 'Pure UI States & Callbacks',
            description: isZh
                ? '展示已完成、上传中（进度）与失败重试三态；原生选图与上传通道见 TODOS.md'
                : 'Done, uploading, and failed retry states with host callback slots',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.zTokens.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ZSpacing.s4),
                child: ZUploader(
                  files: _files,
                  maxCount: 6,
                  onPick: _mockPick,
                  onDelete: (_, index) =>
                      setState(() => _files.removeAt(index)),
                  onRetry: (file, index) => setState(() {
                    _files[index] = file.copyWith(
                      status: ZUploadStatus.done,
                      progress: 1,
                    );
                  }),
                  onPreview: (file, _) =>
                      showZToast(context, '预览：${file.name ?? file.id}'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
