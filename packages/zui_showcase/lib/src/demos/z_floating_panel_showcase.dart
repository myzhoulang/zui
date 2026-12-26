import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZFloatingPanel`.
class ZFloatingPanelShowcase extends StatefulWidget {
  const ZFloatingPanelShowcase({super.key});

  @override
  State<ZFloatingPanelShowcase> createState() => _ZFloatingPanelShowcaseState();
}

class _ZFloatingPanelShowcaseState extends State<ZFloatingPanelShowcase> {
  final ZFloatingPanelController _controller = ZFloatingPanelController();
  int _anchorIndex = 0;
  String _selectedPickup = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('多锚点拖拽面板', 'Draggable Multi-Anchor Panel'),
          description: _selectedPickup.isEmpty
              ? s.pick(
                  '当前档位：${_anchorIndex + 1} / 3（支持上下拖拽或按钮切换）',
                  'Anchor: ${_anchorIndex + 1} / 3 (drag or use controls)',
                )
              : s.pick(
                  '当前档位：${_anchorIndex + 1} / 3 · 已选：$_selectedPickup',
                  'Anchor: ${_anchorIndex + 1} / 3 · Selected: $_selectedPickup',
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: ZSpacing.s2,
                children: [
                  for (var i = 0; i < 3; i++)
                    ZFilterChip(
                      label: switch (i) {
                        0 => s.pick('收起', 'Collapsed'),
                        1 => s.pick('半屏', 'Half'),
                        _ => s.pick('展开', 'Expanded'),
                      },
                      selected: _anchorIndex == i,
                      onTap: () => _controller.animateToAnchor(i),
                    ),
                ],
              ),
              const SizedBox(height: ZSpacing.s3),
              ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.primarySoft,
                    border: Border.all(color: t.border, width: 0.5),
                  ),
                  child: SizedBox(
                    height: 360,
                    child: Stack(
                      children: [
                        Positioned(
                          top: ZSpacing.s4,
                          left: ZSpacing.s4,
                          right: ZSpacing.s4,
                          child: Row(
                            children: [
                              Icon(Icons.map_outlined, color: t.primary),
                              const SizedBox(width: ZSpacing.s2),
                              Text(
                                s.pick('地图底图占位区', 'Map Canvas Placeholder'),
                                style: ZTextStyles.body.copyWith(
                                  color: t.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ZFloatingPanel(
                          controller: _controller,
                          anchors: const [96, 190, 300],
                          initialAnchorIndex: 0,
                          useSafeArea: false,
                          onAnchorChanged: (index) =>
                              setState(() => _anchorIndex = index),
                          header: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              ZSpacing.s4,
                              0,
                              ZSpacing.s4,
                              ZSpacing.s2,
                            ),
                            child: Text(
                              s.pick('附近推荐上车点', 'Nearby Pickup Points'),
                              style: ZTextStyles.section.copyWith(
                                color: t.textPrimary,
                              ),
                            ),
                          ),
                          child: ListView(
                            padding: EdgeInsets.zero,
                            children: [
                              for (var i = 1; i <= 5; i++)
                                ZListTile(
                                  title: s.pick(
                                    '推荐上车点 $i',
                                    'Pickup Point $i',
                                  ),
                                  subtitle: s.pick(
                                    '步行约 ${i * 30}m',
                                    '${i * 30}m walk',
                                  ),
                                  showDivider: i < 5,
                                  onTap: () {
                                    final label = s.pick(
                                      '推荐上车点 $i',
                                      'Pickup Point $i',
                                    );
                                    setState(() => _selectedPickup = label);
                                    showZToast(context, s.tappedToast(label));
                                  },
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
