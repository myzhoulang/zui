import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_sample_images.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZImage`.
class ZImageShowcase extends StatelessWidget {
  const ZImageShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    final galleryImages = <ImageProvider>[
      MemoryImage(zSampleScenicBlueBytes),
      MemoryImage(zSampleScenicGreenBytes),
      MemoryImage(zSampleScenicAmberBytes),
    ];

    Widget labeledImage(Widget image, String label) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          image,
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
          title: s.pick('裁切形态', 'Shapes'),
          description: s.pick(
            '支持方形、圆角与圆形裁切，点击图片可放大预览',
            'Rectangle, rounded, and circle crops; tap any photo to preview',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Wrap(
              spacing: ZSpacing.s4,
              runSpacing: ZSpacing.s3,
              children: [
                labeledImage(
                  ZImage(
                    image: galleryImages[0],
                    width: 84,
                    height: 84,
                    shape: ZImageShape.rectangle,
                    semanticLabel: s.pick('方形图片', 'Rectangle image'),
                    onTap: () => showZImagePreview(
                      context: context,
                      images: galleryImages,
                      initialIndex: 0,
                    ),
                  ),
                  s.pick('方形', 'Rectangle'),
                ),
                labeledImage(
                  ZImage(
                    image: galleryImages[1],
                    width: 84,
                    height: 84,
                    shape: ZImageShape.rounded,
                    semanticLabel: s.pick('圆角图片', 'Rounded image'),
                    onTap: () => showZImagePreview(
                      context: context,
                      images: galleryImages,
                      initialIndex: 1,
                    ),
                  ),
                  s.pick('圆角', 'Rounded'),
                ),
                labeledImage(
                  ZImage(
                    image: galleryImages[2],
                    width: 84,
                    height: 84,
                    shape: ZImageShape.circle,
                    semanticLabel: s.pick('圆形图片', 'Circle image'),
                    onTap: () => showZImagePreview(
                      context: context,
                      images: galleryImages,
                      initialIndex: 2,
                    ),
                  ),
                  s.pick('圆形', 'Circle'),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('填充模式对比（cover / contain）', 'Fit Modes'),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Wrap(
              spacing: ZSpacing.s4,
              runSpacing: ZSpacing.s3,
              children: [
                labeledImage(
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.bgPage,
                      borderRadius: BorderRadius.circular(ZRadius.md),
                    ),
                    child: ZImage(
                      image: galleryImages[0],
                      width: 120,
                      height: 64,
                      fit: BoxFit.cover,
                      shape: ZImageShape.rounded,
                    ),
                  ),
                  'cover',
                ),
                labeledImage(
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.bgPage,
                      borderRadius: BorderRadius.circular(ZRadius.md),
                    ),
                    child: ZImage(
                      image: galleryImages[2],
                      width: 120,
                      height: 64,
                      fit: BoxFit.contain,
                      shape: ZImageShape.rounded,
                    ),
                  ),
                  'contain',
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('空源与加载失败降级', 'Empty & Error Fallback'),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Wrap(
              spacing: ZSpacing.s4,
              runSpacing: ZSpacing.s3,
              children: [
                labeledImage(
                  const ZImage(
                    width: 104,
                    height: 76,
                    shape: ZImageShape.rounded,
                  ),
                  s.pick('空源占位', 'Empty Source'),
                ),
                labeledImage(
                  ZImage(
                    image: MemoryImage(Uint8List.fromList([1, 2, 3])),
                    width: 104,
                    height: 76,
                    shape: ZImageShape.rounded,
                    errorWidget: ColoredBox(
                      color: t.bgPage,
                      child: Center(
                        child: Text(
                          s.pick('自定义失败', 'Custom Error'),
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.caption.copyWith(
                            color: t.textTertiary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  s.pick('加载失败', 'Error Fallback'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
