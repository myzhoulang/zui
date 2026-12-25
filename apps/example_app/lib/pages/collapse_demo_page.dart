import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Collapse 折叠面板演示页（6 组示例：手风琴卡片、受控全展/全收、通栏无边框、自定义标题插槽、内嵌交互控件、商旅 FAQ）。
class CollapseDemoPage extends StatefulWidget {
  const CollapseDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<CollapseDemoPage> createState() => _CollapseDemoPageState();
}

class _CollapseDemoPageState extends State<CollapseDemoPage> {
  Set<String> _multiExpanded = {'flight'};
  bool _autoInvoice = true;
  double _baggage = 1;
  bool _confirmPolicy = true;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Collapse 折叠面板' : 'Collapse',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '手风琴卡片模式' : 'Accordion Card Mode',
            description: isZh
                ? '同一时间仅展开一项，带展开态 Semantics 与禁用控制'
                : 'Single expanded panel at a time with expanded Semantics',
            child: const ZCollapse(
              accordion: true,
              card: true,
              initialExpandedIds: {'rules'},
              items: [
                ZCollapseItem(
                  id: 'rules',
                  title: '退改签规则',
                  value: '起飞前2h免费',
                  child: Text('起飞前 2 小时（含）申请退票免手续费；起飞前 2 小时内收取 10% 退票费。'),
                ),
                ZCollapseItem(
                  id: 'baggage',
                  title: '免费行李额',
                  value: '20kg',
                  child: Text('每位旅客可免费携带 1 件不超过 7kg 的手提行李及 20kg 托运行李。'),
                ),
                ZCollapseItem(
                  id: 'invoice',
                  title: '企业月结发票说明',
                  disabled: true,
                  child: Text('管理员已关闭自助修改权限。'),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '受控多选与一键全展/全收' : 'Controlled Multi-Expand',
            description: isZh
                ? '通过 expandedIds 外部受控，支持一键展开全部或全部收起'
                : 'Control expanded panels externally with expand-all / collapse-all',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ZBaseButton(
                        label: isZh ? '全部展开' : 'Expand All',
                        size: ZBaseButtonSize.sm,
                        type: ZBaseButtonType.secondary,
                        onPressed: () => setState(
                          () => _multiExpanded = {'flight', 'hotel', 'train'},
                        ),
                      ),
                    ),
                    const SizedBox(width: ZSpacing.s2),
                    Expanded(
                      child: ZBaseButton(
                        label: isZh ? '全部收起' : 'Collapse All',
                        size: ZBaseButtonSize.sm,
                        type: ZBaseButtonType.secondary,
                        onPressed: () => setState(() => _multiExpanded = {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s2),
                ZCollapse(
                  card: true,
                  expandedIds: _multiExpanded,
                  onChanged: (next) => setState(() => _multiExpanded = next),
                  items: const [
                    ZCollapseItem(
                      id: 'flight',
                      title: '机票差标说明',
                      child: Text('国内航线原则上预订经济舱 7 折以下票价。'),
                    ),
                    ZCollapseItem(
                      id: 'hotel',
                      title: '酒店差标说明',
                      child: Text('一线城市住宿上限 ¥600/晚，新一线 ¥450/晚。'),
                    ),
                    ZCollapseItem(
                      id: 'train',
                      title: '火车差标说明',
                      child: Text('高铁/动车默认二等座，跨夜卧铺可申请硬卧。'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '通栏无边框样式' : 'Borderless Full-Bleed',
            description: isZh
                ? '关闭 card 与 bordered 后适合简洁问答区域'
                : 'Clean flat look with card: false and bordered: false',
            child: const ZCollapse(
              card: false,
              bordered: false,
              initialExpandedIds: {'q1'},
              items: [
                ZCollapseItem(
                  id: 'q1',
                  title: '如何申请因公超标审批？',
                  child: Text('提交填单时填写超标原因，系统将自动抄送直属主管审批。'),
                ),
                ZCollapseItem(
                  id: 'q2',
                  title: '报销发票多久到账？',
                  child: Text('电子行程单与增值税发票将在行程结束后 24 小时内推送至邮箱。'),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '自定义标题插槽与图标' : 'Leading Icon & Title Widget',
            description: isZh
                ? '支持 leading 前置图标与 titleWidget 内嵌 ZTag 标签'
                : 'Combine icons and tags in collapse headers',
            child: ZCollapse(
              card: true,
              items: [
                ZCollapseItem(
                  id: 'slot1',
                  title: '航意延误险',
                  leading: Icon(
                    Icons.verified_user_outlined,
                    size: 18,
                    color: t.primary,
                  ),
                  titleWidget: const Wrap(
                    spacing: ZSpacing.s2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('航意延误险'),
                      ZTag(
                        label: '推荐',
                        color: ZTagColor.success,
                        variant: ZTagVariant.soft,
                        size: ZTagSize.sm,
                      ),
                    ],
                  ),
                  value: '¥30/份',
                  child: const Text('航班延误 2 小时起自动理赔，最高赔付 ¥1,200。'),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '内嵌表单与交互控件' : 'Nested Interactive Controls',
            description: isZh
                ? '展开区域可直接放置 ZSwitch、ZStepper、ZCheckbox 等组件'
                : 'Embed switches, steppers, and checkboxes inside panels',
            child: ZCollapse(
              card: true,
              initialExpandedIds: const {'opts'},
              items: [
                ZCollapseItem(
                  id: 'opts',
                  title: '报销与附加服务设置',
                  value: _autoInvoice ? '已开票' : '未开票',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ZFormRow(
                        label: isZh ? '行程结束自动开票' : 'Auto Invoice',
                        trailing: ZSwitch(
                          value: _autoInvoice,
                          onChanged: (v) => setState(() => _autoInvoice = v),
                        ),
                      ),
                      ZFormRow(
                        label: isZh ? '额外托运行李（件）' : 'Extra Bags',
                        showDivider: false,
                        trailing: ZStepper(
                          value: _baggage,
                          min: 0,
                          max: 3,
                          theme: ZStepperTheme.round,
                          disableInput: true,
                          onChanged: (v) => setState(() => _baggage = v),
                        ),
                      ),
                      const SizedBox(height: ZSpacing.s2),
                      ZCheckbox(
                        value: _confirmPolicy,
                        label: '我已知晓上述费用计入本次差旅账单',
                        onChanged: (v) => setState(() => _confirmPolicy = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '商旅常见问题 FAQ' : 'Travel Policy FAQ',
            description: isZh
                ? '典型企业差旅帮助中心布局'
                : 'Realistic help center accordion list',
            child: const ZCollapse(
              card: true,
              items: [
                ZCollapseItem(
                  id: 'faq1',
                  title: '1. 能否为同事代订机票或酒店？',
                  child: Text('拥有代订权限的员工可在首页切换“代订模式”选择乘机人后下单。'),
                ),
                ZCollapseItem(
                  id: 'faq2',
                  title: '2. 临时变更行程如何改签？',
                  child: Text('在订单详情页点击“申请改签”，系统自动对比原票价与差额。'),
                ),
                ZCollapseItem(
                  id: 'faq3',
                  title: '3. 个人自付超标部分如何开票？',
                  child: Text('企业支付与个人补差将分别生成对应抬头的电子发票。'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
