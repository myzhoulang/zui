import 'package:flutter/material.dart';

import '../../components/basic/z_base_button.dart';
import '../../core/theme/theme.dart';

/// 司机接驾 / 已到达 / 行程中通用司机信息卡
class DriverStatusCard extends StatelessWidget {
  const DriverStatusCard({
    required this.plateNumber,
    required this.vehicleDesc,
    required this.driverName,
    required this.statusHeadline,
    this.rating = '4.9',
    this.tagLabel,
    this.onCallPressed,
    this.onChatPressed,
    super.key,
  });

  final String plateNumber;
  final String vehicleDesc;
  final String driverName;
  final String statusHeadline;
  final String rating;
  final String? tagLabel;
  final VoidCallback? onCallPressed;
  final VoidCallback? onChatPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                statusHeadline,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.section.copyWith(
                  color: t.textPrimary,
                ),
              ),
            ),
            if (tagLabel != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: ZSpacing.s2,
                  vertical: ZSpacing.s1 / 2,
                ),
                decoration: BoxDecoration(
                  color: t.primarySoft,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(ZRadius.sm),
                  ),
                ),
                child: Text(
                  tagLabel!,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(
                    color: t.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: ZSpacing.s3),
        Container(
          padding: const EdgeInsets.all(ZSpacing.s3),
          decoration: BoxDecoration(
            color: t.bgPage,
            borderRadius: const BorderRadius.all(
              Radius.circular(ZRadius.md),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plateNumber,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.display.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: t.textPrimary,
                      ),
                    ),
                    const SizedBox(height: ZSpacing.s1),
                    Text(
                      '$vehicleDesc · $driverName · ★ $rating',
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(
                        color: t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onChatPressed != null) ...[
                ZBaseButton(
                  label: '消息',
                  type: ZBaseButtonType.defaultType,
                  size: ZBaseButtonSize.sm,
                  autoInsertSpace: false,
                  onPressed: onChatPressed,
                ),
                const SizedBox(width: ZSpacing.s2),
              ],
              if (onCallPressed != null)
                ZBaseButton(
                  label: '联系',
                  type: ZBaseButtonType.secondary,
                  size: ZBaseButtonSize.sm,
                  autoInsertSpace: false,
                  onPressed: onCallPressed,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
