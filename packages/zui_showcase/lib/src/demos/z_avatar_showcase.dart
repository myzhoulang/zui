import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

final Uint8List _kSampleAvatarBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

/// Shared showcase for `ZAvatar` and `ZAvatarGroup`.
class ZAvatarShowcase extends StatelessWidget {
  const ZAvatarShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('五档预设尺寸', 'Preset Sizes'),
          description: s.pick(
            '覆盖 xs(24) / sm(32) / md(40) / lg(48) / xl(64)',
            'Covers xs(24), sm(32), md(40), lg(48), and xl(64)',
          ),
          child: const ZShowcaseCard(
            child: Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ZAvatar(size: ZAvatarSize.xs, text: 'A'),
                ZAvatar(size: ZAvatarSize.sm, text: 'B'),
                ZAvatar(size: ZAvatarSize.md, text: '陈'),
                ZAvatar(size: ZAvatarSize.lg, icon: Icons.person_rounded),
                ZAvatar(
                  size: ZAvatarSize.xl,
                  shape: ZAvatarShape.rounded,
                  icon: Icons.business_rounded,
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('图片、失败降级与文字首字', 'Image & Fallbacks'),
          child: ZShowcaseCard(
            child: Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ZAvatar(
                  image: MemoryImage(_kSampleAvatarBytes),
                  text: '图',
                  semanticLabel: s.pick('示例图片头像', 'Sample avatar'),
                ),
                ZAvatar(
                  image: MemoryImage(Uint8List.fromList([0, 1, 2])),
                  text: '降',
                  semanticLabel: s.pick('失败回退头像', 'Fallback avatar'),
                ),
                const ZAvatar(text: 'zhang'),
                const ZAvatar(shape: ZAvatarShape.rounded, text: '李'),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('叠放头像组（ZAvatarGroup）', 'Avatar Group'),
          child: const ZShowcaseCard(
            child: ZAvatarGroup(
              maxCount: 3,
              items: [
                ZAvatar(text: '张'),
                ZAvatar(text: '李'),
                ZAvatar(text: '王'),
                ZAvatar(text: '赵'),
                ZAvatar(text: '陈'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
