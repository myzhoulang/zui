import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_sample_images.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZAvatar` and `ZAvatarGroup`.
class ZAvatarShowcase extends StatelessWidget {
  const ZAvatarShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    Widget captionItem(Widget avatar, String label) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          avatar,
          const SizedBox(height: ZSpacing.s1),
          Text(
            label,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.caption.copyWith(color: t.textTertiary),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('五档预设尺寸', 'Preset Sizes'),
          description: s.pick(
            '提供 xs(24)、sm(32)、md(40)、lg(48)、xl(64) 五种尺寸与圆角形态',
            'xs(24), sm(32), md(40), lg(48), and xl(64) with circle or rounded shapes',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Wrap(
              spacing: ZSpacing.s4,
              runSpacing: ZSpacing.s3,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                captionItem(
                  const ZAvatar(size: ZAvatarSize.xs, text: 'A'),
                  'XS',
                ),
                captionItem(
                  const ZAvatar(size: ZAvatarSize.sm, text: 'B'),
                  'SM',
                ),
                captionItem(
                  const ZAvatar(size: ZAvatarSize.md, text: '陈'),
                  'MD',
                ),
                captionItem(
                  const ZAvatar(
                    size: ZAvatarSize.lg,
                    icon: Icons.person_rounded,
                  ),
                  'LG',
                ),
                captionItem(
                  const ZAvatar(
                    size: ZAvatarSize.xl,
                    shape: ZAvatarShape.rounded,
                    icon: Icons.business_rounded,
                  ),
                  'XL',
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('图片、失败降级与文字首字', 'Image & Fallbacks'),
          description: s.pick(
            '图片加载失败时自动回退到文字首字或默认图标，点击查看反馈',
            'Falls back to initial or icon when image fails; tap for feedback',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Wrap(
              spacing: ZSpacing.s4,
              runSpacing: ZSpacing.s3,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                captionItem(
                  ZAvatar(
                    size: ZAvatarSize.lg,
                    image: MemoryImage(zSampleAvatarBytes),
                    text: '图',
                    semanticLabel: s.pick('示例图片头像', 'Sample avatar'),
                    onTap: () => showZToast(
                      context,
                      s.tappedToast(s.pick('蓝底人像头像', 'Blue avatar')),
                    ),
                  ),
                  s.pick('图片', 'Photo'),
                ),
                captionItem(
                  ZAvatar(
                    size: ZAvatarSize.lg,
                    shape: ZAvatarShape.rounded,
                    image: MemoryImage(zSampleAvatarWarmBytes),
                    text: '暖',
                    semanticLabel: s.pick('圆角人像头像', 'Rounded avatar'),
                    onTap: () => showZToast(
                      context,
                      s.tappedToast(s.pick('圆角头像', 'Rounded avatar')),
                    ),
                  ),
                  s.pick('圆角', 'Rounded'),
                ),
                captionItem(
                  ZAvatar(
                    size: ZAvatarSize.lg,
                    image: MemoryImage(Uint8List.fromList([0, 1, 2])),
                    text: '降',
                    semanticLabel: s.pick('失败回退头像', 'Fallback avatar'),
                  ),
                  s.pick('失败回退', 'Fallback'),
                ),
                captionItem(
                  const ZAvatar(size: ZAvatarSize.lg, text: 'zhang'),
                  s.pick('首字', 'Initial'),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('叠放头像组（ZAvatarGroup）', 'Avatar Group'),
          description: s.pick(
            '超出上限自动汇总人数，点击任意头像查看反馈',
            'Collapses extra members into a +N badge; tap any avatar',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: ZAvatarGroup(
              maxCount: 3,
              items: [
                ZAvatar(
                  image: MemoryImage(zSampleAvatarBytes),
                  text: '张',
                  onTap: () => showZToast(
                    context,
                    s.tappedToast(s.pick('成员 张', 'Member Zhang')),
                  ),
                ),
                ZAvatar(
                  image: MemoryImage(zSampleAvatarWarmBytes),
                  text: '李',
                  onTap: () => showZToast(
                    context,
                    s.tappedToast(s.pick('成员 李', 'Member Li')),
                  ),
                ),
                ZAvatar(
                  text: '王',
                  onTap: () => showZToast(
                    context,
                    s.tappedToast(s.pick('成员 王', 'Member Wang')),
                  ),
                ),
                const ZAvatar(text: '赵'),
                const ZAvatar(text: '陈'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
