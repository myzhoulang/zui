import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// 商旅双品牌业务组件演示页（从 Figma 提取并完全白牌脱敏，跟随主题动态变色）。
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

  Future<void> _pickCity(bool isOrigin) async {
    final city = await ZCityPickerSheet.show(
      context: context,
      domesticCities: _domesticCities,
      internationalCities: _intlCities,
      recentCities: [_domesticCities[2], _domesticCities[3]],
      hotCities: _domesticCities,
      onLocate: () async {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        return _domesticCities[2];
      },
    );
    if (city != null && mounted) {
      setState(() {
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
                ? '点击城市调起 ZCityPickerSheet（纯回调 GPS 定位，零内置 JSON）'
                : 'Tap cities to open ZCityPickerSheet with host GPS callback',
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
              onTapOrigin: () => _pickCity(true),
              onTapDestination: () => _pickCity(false),
              onSwap: () => setState(() {
                final tmp = _origin;
                _origin = _destination;
                _destination = tmp;
              }),
              onSearch: () => showZToast(
                context,
                '$_origin → $_destination',
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '行程卡片（ZJourneyCard）' : 'Journey Card',
            child: ZJourneyCard(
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
              onTap: () => ZPriceBreakdownSheet.show(
                context: context,
                groups: const [
                  ZPriceBreakdownGroup(
                    title: '基础票价',
                    items: [
                      ZPriceBreakdownItem(label: '二等座', amountText: '¥538'),
                      ZPriceBreakdownItem(label: '服务费', amountText: '¥0'),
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
          ),
          DemoSection(
            title: isZh ? '审批与超标卡（ZApprovalCard）' : 'Approval Card',
            child: ZApprovalCard(
              title: isZh ? '往返机票超标申请' : 'Over-Policy Flight Approval',
              statusLabel: isZh ? '待审批' : 'Pending',
              metaItems: [
                ZApprovalMetaItem(label: isZh ? '申请人' : 'Applicant', value: '张三'),
                ZApprovalMetaItem(
                  label: isZh ? '行程' : 'Route',
                  value: '$_origin → $_destination',
                ),
              ],
              warningText: isZh
                  ? '报价高于城市差标上限 ¥180，需直属主管复核'
                  : 'Quote exceeds city policy cap by ¥180',
              corporatePayText: '¥1,200',
              personalPayText: '¥180',
              onReject: () => showZToast(context, '已驳回'),
              onApprove: () => showZToast(context, '已同意'),
            ),
          ),
          DemoSection(
            title: isZh ? '费用明细与隐私弹窗' : 'Price Sheet & Privacy Dialog',
            child: Wrap(
              spacing: ZSpacing.s2,
              runSpacing: ZSpacing.s2,
              children: [
                ZBaseButton(
                  label: isZh ? '打开费用明细' : 'Price Breakdown',
                  type: ZBaseButtonType.secondary,
                  onPressed: () => ZPriceBreakdownSheet.show(
                    context: context,
                    groups: const [
                      ZPriceBreakdownGroup(
                        title: '机票费用',
                        items: [
                          ZPriceBreakdownItem(label: '机票票价', amountText: '¥1,100'),
                          ZPriceBreakdownItem(
                            label: '超标差额',
                            amountText: '¥180',
                            highlight: true,
                          ),
                        ],
                      ),
                    ],
                    corporateAmountText: '¥1,100',
                    personalAmountText: '¥180',
                    totalAmountText: '¥1,280',
                  ),
                ),
                ZBaseButton(
                  label: isZh ? '打开隐私弹窗' : 'Privacy Dialog',
                  type: ZBaseButtonType.primary,
                  onPressed: () => ZPrivacyConsentDialog.show(
                    context: context,
                    message: isZh
                        ? '为保障商旅定位、票据上传与行程提醒体验，请先阅读并同意'
                        : 'To enable location, uploads, and trip alerts, please review and agree to',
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
                            : 'For city detection and pickup pin',
                      ),
                      ZPermissionItem(
                        icon: Icons.camera_alt_outlined,
                        title: isZh ? '相机与相册' : 'Camera & Photos',
                        description: isZh
                            ? '用于拍摄或选取差旅票据附件'
                            : 'For uploading travel receipts',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
