import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// 商旅双品牌业务组件演示页（6 组示例，覆盖全部 6 个 Figma 抽离白牌业务组件及多种业务状态）。
class TravelComponentsDemoPage extends StatefulWidget {
  const TravelComponentsDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<TravelComponentsDemoPage> createState() =>
      _TravelComponentsDemoPageState();
}

class _TravelComponentsDemoPageState extends State<TravelComponentsDemoPage> {
  static const _domesticCities = [
    ZCityOption(code: 'BJS', name: '北京', groupKey: 'B', subLabel: 'PEK / PKX'),
    ZCityOption(code: 'CTU', name: '成都', groupKey: 'C', subLabel: 'CTU / TFU'),
    ZCityOption(code: 'HGH', name: '杭州', groupKey: 'H', subLabel: 'HGH'),
    ZCityOption(code: 'SHA', name: '上海', groupKey: 'S', subLabel: 'SHA / PVG'),
    ZCityOption(code: 'SZX', name: '深圳', groupKey: 'S', subLabel: 'SZX'),
  ];
  static const _intlCities = [
    ZCityOption(code: 'TYO', name: '东京', groupKey: 'D', subLabel: 'HND / NRT'),
    ZCityOption(code: 'SIN', name: '新加坡', groupKey: 'X', subLabel: 'SIN'),
  ];

  bool _isBusiness = true;
  int _modeIndex = 0;
  String _origin = '杭州';
  String _destination = '北京';
  Set<String> _searchTags = {'direct'};
  String _pickedCitySummary = '尚未选择';
  String _approvalStatus = '待审批';
  ZTagColor _approvalColor = ZTagColor.warning;

  Future<void> _pickCity({
    required bool isOrigin,
    bool simulateLocateFail = false,
    bool includeIntl = true,
    String? selectedCode,
  }) async {
    final city = await ZCityPickerSheet.show(
      context: context,
      domesticCities: _domesticCities,
      internationalCities: includeIntl ? _intlCities : const [],
      recentCities: [_domesticCities[2], _domesticCities[3]],
      hotCities: _domesticCities,
      selectedCode: selectedCode,
      onLocate: () async {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        if (simulateLocateFail) return null;
        return _domesticCities[2];
      },
    );
    if (city != null && mounted) {
      setState(() {
        _pickedCitySummary = '${city.name} (${city.code})';
        if (isOrigin) {
          _origin = city.name;
        } else {
          _destination = city.name;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? '商旅业务组件' : 'Travel Features',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '检索卡片（ZTravelSearchCard）' : 'Search Card',
            description: isZh
                ? '因公/因私切换、单程/往返/多程 Tab、政策提醒、城市交换与扩展筛选标签槽位'
                : 'Business toggle, mode tabs, notice banner, city swap and extraSlot filters',
            child: ZTravelSearchCard(
              origin: _origin,
              destination: _destination,
              dateLabel: isZh ? '12月28日 周一' : 'Dec 28, Mon',
              dateSubtitle: isZh ? '出差 2 晚' : '2 nights',
              isBusiness: _isBusiness,
              onTripTypeChanged: (v) => setState(() => _isBusiness = v),
              modes: isZh
                  ? const ['单程', '往返', '多程']
                  : const ['One-way', 'Round-trip', 'Multi-city'],
              activeModeIndex: _modeIndex,
              onModeChanged: (i) => setState(() => _modeIndex = i),
              noticeText: isZh
                  ? '根据企业差旅规则，预订机票前请确认关联有效申请单'
                  : 'Please link an approved travel request before booking',
              extraSlot: ZFilterChipGroup<String>(
                values: _searchTags,
                options: const [
                  ZFilterChipOption(value: 'direct', label: '仅看直飞'),
                  ZFilterChipOption(value: 'inPolicy', label: '差规内'),
                  ZFilterChipOption(value: 'refund', label: '可退改'),
                ],
                onChanged: (next) => setState(() => _searchTags = next),
              ),
              onTapOrigin: () => _pickCity(isOrigin: true),
              onTapDestination: () => _pickCity(isOrigin: false),
              onSwap: () => setState(() {
                final tmp = _origin;
                _origin = _destination;
                _destination = tmp;
              }),
              onTapDate: () => showZToast(context, '可接入 ZCalendarSheet 选择日期'),
              onSearch: () => showZToast(
                context,
                '$_origin → $_destination (${_isBusiness ? '因公' : '因私'})',
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '城市选择器（ZCityPickerSheet）' : 'City Picker Sheet',
            description: isZh
                ? '演示国内+海外 Tab、GPS 定位成功/失败重试态及预选高亮（零内置城市 JSON）'
                : 'Domestic/intl tabs, GPS success/retry states and selectedCode highlight',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(ZRadius.lg),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ZSpacing.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isZh
                          ? '最近选中：$_pickedCitySummary'
                          : 'Last picked: $_pickedCitySummary',
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: ZSpacing.s3),
                    Wrap(
                      spacing: ZSpacing.s2,
                      runSpacing: ZSpacing.s2,
                      children: [
                        ZBaseButton(
                          label: isZh ? '国内 + 海外' : 'Domestic & Intl',
                          size: ZBaseButtonSize.sm,
                          onPressed: () => _pickCity(isOrigin: true),
                        ),
                        ZBaseButton(
                          label: isZh ? '模拟定位失败' : 'Locate Failure',
                          size: ZBaseButtonSize.sm,
                          type: ZBaseButtonType.secondary,
                          onPressed: () => _pickCity(
                            isOrigin: false,
                            simulateLocateFail: true,
                          ),
                        ),
                        ZBaseButton(
                          label: isZh ? '预选上海' : 'Preset SHA',
                          size: ZBaseButtonSize.sm,
                          type: ZBaseButtonType.secondary,
                          onPressed: () => _pickCity(
                            isOrigin: false,
                            includeIntl: false,
                            selectedCode: 'SHA',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '行程卡片（ZJourneyCard）' : 'Journey Cards',
            description: isZh
                ? '对比高铁直达卡与跨日 +1 中转航班多标签操作卡'
                : 'Direct rail card vs overnight transfer flight card with actions',
            child: Column(
              children: [
                ZJourneyCard(
                  headerLabel: '2026-12-28',
                  statusTag: buildZJourneyStatusTag(
                    isZh ? '已出票' : 'Issued',
                    color: ZTagColor.success,
                  ),
                  departureTime: '08:30',
                  departureStation: isZh ? '杭州东站' : 'Hangzhou East',
                  arrivalTime: '13:05',
                  arrivalStation: isZh ? '北京南站' : 'Beijing South',
                  durationText: '4h35m',
                  carrierText: 'G12 复兴号',
                  priceText: '¥538',
                  priceSuffix: isZh ? '起' : 'from',
                  tags: [
                    ZTag(
                      label: isZh ? '差规内' : 'In Policy',
                      color: ZTagColor.success,
                      variant: ZTagVariant.soft,
                      size: ZTagSize.sm,
                    ),
                  ],
                  onTap: () => showZToast(context, '查看车次详情'),
                ),
                const SizedBox(height: ZSpacing.s3),
                ZJourneyCard(
                  headerLabel: '2026-12-29',
                  statusTag: buildZJourneyStatusTag(
                    isZh ? '超标需批' : 'Over Policy',
                    color: ZTagColor.warning,
                  ),
                  departureTime: '21:15',
                  departureStation: isZh ? '萧山 T3' : 'HGH T3',
                  arrivalTime: '01:40',
                  arrivalStation: isZh ? '首都 T2' : 'PEK T2',
                  dayOffsetText: '+1',
                  durationText: '4h25m',
                  transferText: isZh ? '中转1次' : '1 stop',
                  carrierText: 'CA1721 · 经济舱',
                  priceText: '¥1,280',
                  tags: const [
                    ZTag(
                      label: '可退改',
                      color: ZTagColor.primary,
                      variant: ZTagVariant.soft,
                      size: ZTagSize.sm,
                    ),
                    ZTag(
                      label: '超¥180',
                      color: ZTagColor.warning,
                      variant: ZTagVariant.outlined,
                      size: ZTagSize.sm,
                    ),
                  ],
                  footerActions: [
                    ZBaseButton(
                      label: isZh ? '退改' : 'Rules',
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () => showZToast(context, '查看退改规则'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '审批与超标卡（ZApprovalCard）' : 'Approval Cards',
            description: isZh
                ? '点击同意/驳回实时切换单据状态，下方附合规已通过只读态对比'
                : 'Interactive pending approval card alongside approved readonly card',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZApprovalCard(
                  title: isZh ? '往返机票超标申请' : 'Over-Policy Flight Approval',
                  statusLabel: _approvalStatus,
                  statusColor: _approvalColor,
                  metaItems: [
                    ZApprovalMetaItem(
                      label: isZh ? '申请人' : 'Applicant',
                      value: '张三（移动端）',
                    ),
                    ZApprovalMetaItem(
                      label: isZh ? '行程' : 'Route',
                      value: '$_origin → $_destination',
                    ),
                    ZApprovalMetaItem(
                      label: isZh ? '申请单号' : 'Request ID',
                      value: 'TR-20261228-042',
                    ),
                  ],
                  warningText: isZh
                      ? '报价高于城市差标上限 ¥180，需直属主管复核'
                      : 'Quote exceeds city policy cap by ¥180',
                  corporatePayText: '¥1,200',
                  personalPayText: '¥180',
                  onReject: _approvalStatus == '待审批'
                      ? () => setState(() {
                            _approvalStatus = '已驳回';
                            _approvalColor = ZTagColor.danger;
                          })
                      : null,
                  onApprove: _approvalStatus == '待审批'
                      ? () => setState(() {
                            _approvalStatus = '已通过';
                            _approvalColor = ZTagColor.success;
                          })
                      : null,
                ),
                if (_approvalStatus != '待审批')
                  Padding(
                    padding: const EdgeInsets.only(top: ZSpacing.s2),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: ZBaseButton(
                        label: isZh ? '重置为待审批' : 'Reset Pending',
                        size: ZBaseButtonSize.sm,
                        variant: ZBaseButtonVariant.text,
                        onPressed: () => setState(() {
                          _approvalStatus = '待审批';
                          _approvalColor = ZTagColor.warning;
                        }),
                      ),
                    ),
                  ),
                const SizedBox(height: ZSpacing.s3),
                const ZApprovalCard(
                  title: '高铁出差申请（合规免审）',
                  statusLabel: '已通过',
                  statusColor: ZTagColor.success,
                  metaItems: [
                    ZApprovalMetaItem(label: '申请人', value: '李四'),
                    ZApprovalMetaItem(label: '行程', value: '上海虹桥 → 杭州东'),
                  ],
                  corporatePayText: '¥73',
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '费用明细弹窗（ZPriceBreakdownSheet）' : 'Price Breakdown',
            description: isZh
                ? '对比差规内企业全额结算与超标公私分摊高亮支付'
                : 'In-policy corporate billing vs split excess payment sheet',
            child: Wrap(
              spacing: ZSpacing.s2,
              runSpacing: ZSpacing.s2,
              children: [
                ZBaseButton(
                  label: isZh ? '差规内明细' : 'In-Policy',
                  type: ZBaseButtonType.secondary,
                  onPressed: () => ZPriceBreakdownSheet.show(
                    context: context,
                    groups: const [
                      ZPriceBreakdownGroup(
                        title: '高铁票价',
                        items: [
                          ZPriceBreakdownItem(
                            label: '二等座票价',
                            amountText: '¥538',
                          ),
                          ZPriceBreakdownItem(label: '平台服务费', amountText: '¥0'),
                        ],
                      ),
                    ],
                    corporateAmountText: '¥538',
                    totalAmountText: '¥538',
                    note: '符合企业差旅标准，无需个人补差。',
                    confirmText: '知道了',
                    onConfirm: () {},
                  ),
                ),
                ZBaseButton(
                  label: isZh ? '超标公私分摊' : 'Split Excess',
                  onPressed: () => ZPriceBreakdownSheet.show(
                    context: context,
                    groups: const [
                      ZPriceBreakdownGroup(
                        title: '机票费用',
                        items: [
                          ZPriceBreakdownItem(
                            label: '成人票价',
                            amountText: '¥1,100',
                          ),
                          ZPriceBreakdownItem(
                            label: '机建燃油费',
                            amountText: '¥120',
                          ),
                        ],
                      ),
                      ZPriceBreakdownGroup(
                        title: '超标差额',
                        items: [
                          ZPriceBreakdownItem(
                            label: '超出差标上限',
                            subtitle: '需个人补差支付',
                            amountText: '¥180',
                            highlight: true,
                          ),
                        ],
                      ),
                    ],
                    corporateAmountText: '¥1,220',
                    personalAmountText: '¥180',
                    totalAmountText: '¥1,400',
                    confirmText: '确认支付',
                    onConfirm: () => showZToast(context, '唤起宿主收银台'),
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '隐私协议与权限弹窗（ZPrivacyConsentDialog）' : 'Privacy Dialog',
            description: isZh
                ? '演示极简协议告知与含 4 项系统权限清单的异步授权回调弹窗'
                : 'Minimal consent modal vs full OS permission pre-prompt dialog',
            child: Wrap(
              spacing: ZSpacing.s2,
              runSpacing: ZSpacing.s2,
              children: [
                ZBaseButton(
                  label: isZh ? '极简协议弹窗' : 'Simple Consent',
                  type: ZBaseButtonType.secondary,
                  onPressed: () async {
                    final ok = await ZPrivacyConsentDialog.show(
                      context: context,
                      message: isZh
                          ? '欢迎使用商旅出行服务，使用前请阅读并同意'
                          : 'Before continuing, please read and agree to',
                      links: [
                        ZConsentLink(
                          label: isZh ? '《服务协议》' : 'Terms',
                          onTap: () => showZToast(context, '打开服务协议'),
                        ),
                        ZConsentLink(
                          label: isZh ? '《隐私政策》' : 'Privacy Policy',
                          onTap: () => showZToast(context, '打开隐私政策'),
                        ),
                      ],
                    );
                    if (context.mounted && ok != null) {
                      showZToast(context, ok ? '已同意' : '暂不同意');
                    }
                  },
                ),
                ZBaseButton(
                  label: isZh ? '含 4 项权限预告知' : 'With Permissions',
                  onPressed: () async {
                    final ok = await ZPrivacyConsentDialog.show(
                      context: context,
                      message: isZh
                          ? '为保障定位、票据上传与行程提醒体验，请先阅读并同意'
                          : 'To enable location, uploads, and trip alerts, agree to',
                      links: [
                        ZConsentLink(
                          label: isZh ? '《隐私政策》' : 'Privacy Policy',
                          onTap: () => showZToast(context, '打开隐私政策'),
                        ),
                      ],
                      permissions: [
                        ZPermissionItem(
                          icon: Icons.location_on_outlined,
                          title: isZh ? '位置信息' : 'Location',
                          description: isZh
                              ? '用于自动定位出发城市与接送机选点'
                              : 'City detection and pickup pin',
                        ),
                        ZPermissionItem(
                          icon: Icons.camera_alt_outlined,
                          title: isZh ? '相机与相册' : 'Camera & Photos',
                          description:
                              isZh ? '用于拍摄或选取差旅报销票据' : 'Upload travel receipts',
                        ),
                        ZPermissionItem(
                          icon: Icons.calendar_today_outlined,
                          title: isZh ? '日历权限' : 'Calendar',
                          description:
                              isZh ? '用于同步航班与高铁出行日程' : 'Sync trip itineraries',
                        ),
                        ZPermissionItem(
                          icon: Icons.notifications_outlined,
                          title: isZh ? '通知权限' : 'Notifications',
                          description: isZh
                              ? '用于接收审批结果与航班变动提醒'
                              : 'Approval and flight alerts',
                        ),
                      ],
                      onRequestPermissions: () async {
                        await Future<void>.delayed(
                          const Duration(milliseconds: 350),
                        );
                        return true;
                      },
                    );
                    if (context.mounted && ok != null) {
                      showZToast(context, ok ? '已同意并授权' : '暂不同意');
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
