import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Uploader 上传器演示页（6 组示例：纯 UI 状态机、模拟上传进度、自定义预览、列数/上限/锁删、只读与禁用、ZForm 校验）。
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

  final List<ZUploadFile> _progressFiles = [
    const ZUploadFile(
      id: 'p1',
      name: 'taxi_01.jpg',
      status: ZUploadStatus.done,
    ),
  ];
  final List<ZUploadFile> _limitedFiles = [
    const ZUploadFile(
      id: 'l1',
      name: 'contract.pdf',
      status: ZUploadStatus.done,
      deletable: false,
    ),
    const ZUploadFile(
      id: 'l2',
      name: 'receipt.png',
      status: ZUploadStatus.done,
    ),
  ];
  final List<ZUploadFile> _formFiles = [];
  final ZFormController _formController = ZFormController();
  final List<Timer> _timers = [];
  int _progressSeed = 1;

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    super.dispose();
  }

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

  void _simulateUpload({bool failAtEnd = false}) {
    final id = 'p_${++_progressSeed}';
    setState(() {
      _progressFiles.add(
        ZUploadFile(
          id: id,
          name: 'bill_$_progressSeed.jpg',
          status: ZUploadStatus.uploading,
          progress: 0.1,
        ),
      );
    });

    double progress = 0.1;
    late Timer timer;
    timer = Timer.periodic(const Duration(milliseconds: 180), (_) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final idx = _progressFiles.indexWhere((f) => f.id == id);
      if (idx == -1) {
        timer.cancel();
        return;
      }
      progress += 0.3;
      if (progress >= 1.0) {
        timer.cancel();
        setState(() {
          _progressFiles[idx] = _progressFiles[idx].copyWith(
            status: failAtEnd ? ZUploadStatus.failed : ZUploadStatus.done,
            progress: failAtEnd ? 0.8 : 1.0,
            errorMessage: failAtEnd ? '网络异常' : null,
          );
        });
      } else {
        setState(() {
          _progressFiles[idx] =
              _progressFiles[idx].copyWith(progress: progress);
        });
      }
    });
    _timers.add(timer);
  }

  Widget _card(BuildContext context, Widget child) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.zTokens.surface,
        borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(ZSpacing.s4),
        child: child,
      ),
    );
  }

  Widget _previewCard(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
  ) {
    return ColoredBox(
      color: color.withValues(alpha: 0.12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: ZSpacing.s1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.tag.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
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
            child: _card(
              context,
              ZUploader(
                files: _files,
                maxCount: 6,
                onPick: _mockPick,
                onDelete: (_, index) => setState(() => _files.removeAt(index)),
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
          DemoSection(
            title: isZh ? '模拟上传进度流与失败重试' : 'Simulated Upload Progress',
            description: isZh
                ? '宿主实时回填 progress (0.0~1.0) 与 status；失败项点击直接重试'
                : 'Host drives progress updates and handles failed retries',
            child: _card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ZUploader(
                    files: _progressFiles,
                    maxCount: 6,
                    onPick: () => _simulateUpload(),
                    onDelete: (_, i) =>
                        setState(() => _progressFiles.removeAt(i)),
                    onRetry: (f, i) => setState(() {
                      _progressFiles[i] = f.copyWith(
                        status: ZUploadStatus.done,
                        progress: 1,
                      );
                    }),
                  ),
                  const SizedBox(height: ZSpacing.s3),
                  Row(
                    children: [
                      Expanded(
                        child: ZBaseButton(
                          label: isZh ? '模拟成功上传' : 'Mock Success',
                          size: ZBaseButtonSize.sm,
                          onPressed: () => _simulateUpload(),
                        ),
                      ),
                      const SizedBox(width: ZSpacing.s2),
                      Expanded(
                        child: ZBaseButton(
                          label: isZh ? '模拟失败上传' : 'Mock Failure',
                          size: ZBaseButtonSize.sm,
                          type: ZBaseButtonType.secondary,
                          onPressed: () => _simulateUpload(failAtEnd: true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title:
                isZh ? '自定义缩略图插槽（previewBuilder）' : 'Custom Preview Builders',
            description: isZh
                ? '通过 previewBuilder 渲染发票、登机牌、行程单等业务缩略图卡片'
                : 'Render custom receipt, boarding pass, or PDF thumbnails',
            child: _card(
              context,
              ZUploader(
                columns: 3,
                showUploadTile: false,
                files: [
                  ZUploadFile(
                    id: 'c1',
                    name: '增值税发票',
                    previewBuilder: (ctx) => _previewCard(
                      ctx,
                      Icons.receipt_long_outlined,
                      '发票',
                      t.primary,
                    ),
                  ),
                  ZUploadFile(
                    id: 'c2',
                    name: '登机牌',
                    previewBuilder: (ctx) => _previewCard(
                      ctx,
                      Icons.flight_takeoff_rounded,
                      '登机牌',
                      t.success,
                    ),
                  ),
                  ZUploadFile(
                    id: 'c3',
                    name: '超标说明',
                    previewBuilder: (ctx) => _previewCard(
                      ctx,
                      Icons.warning_amber_rounded,
                      '说明',
                      t.warning,
                    ),
                  ),
                ],
                onPreview: (f, _) => showZToast(context, '查看：${f.name}'),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '数量上限、3 列布局与锁定项' : 'Max Count, Columns & Locked Item',
            description: isZh
                ? 'maxCount: 3 时满额自动隐藏上传格；首项 deletable: false 不可删除'
                : 'Hides upload tile at maxCount: 3; first item is non-deletable',
            child: _card(
              context,
              ZUploader(
                files: _limitedFiles,
                columns: 3,
                maxCount: 3,
                uploadText: isZh ? '添加凭证' : 'Add File',
                onPick: () => setState(() {
                  _limitedFiles.add(
                    ZUploadFile(
                      id: 'l_${_limitedFiles.length + 1}',
                      name: 'doc_${_limitedFiles.length + 1}.jpg',
                    ),
                  );
                }),
                onDelete: (_, i) => setState(() => _limitedFiles.removeAt(i)),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '只读展示与整体禁用态' : 'Readonly & Disabled',
            description: isZh
                ? '审批详情页可隐藏上传格与删除按钮；disabled 冻结所有交互'
                : 'Hide add/delete controls for readonly details or freeze with disabled',
            child: _card(
              context,
              const ZUploader(
                files: [
                  ZUploadFile(id: 'd1', name: 'audit_1.pdf'),
                  ZUploadFile(id: 'd2', name: 'audit_2.jpg'),
                ],
                disabled: true,
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '与 ZForm 报销凭证校验联动' : 'ZForm Validation',
            description: isZh
                ? '未上传任何附件时触发必填提示，上传后自动清除错误态'
                : 'Requires at least 1 attachment inside ZForm',
            child: ZForm(
              controller: _formController,
              child: _card(
                context,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ZUploader(
                      name: 'receipts',
                      files: _formFiles,
                      maxCount: 4,
                      validator: (list) => (list == null || list.isEmpty)
                          ? (isZh ? '请至少上传 1 张报销凭证' : 'Upload at least 1 file')
                          : null,
                      onPick: () => setState(() {
                        _formFiles.add(
                          ZUploadFile(
                            id: 'f_${_formFiles.length + 1}',
                            name: 'voucher_${_formFiles.length + 1}.jpg',
                          ),
                        );
                      }),
                      onDelete: (_, i) =>
                          setState(() => _formFiles.removeAt(i)),
                    ),
                    const SizedBox(height: ZSpacing.s3),
                    ZBaseButton(
                      label: isZh ? '提交报销单' : 'Submit Expense',
                      onPressed: () {
                        if (_formController.validate()) {
                          showZToast(context, isZh ? '凭证校验通过' : 'Valid!');
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
