import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

final Uint8List _kSampleImageBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

/// Shared showcase for `ZImage`.
class ZImageShowcase extends StatelessWidget {
  const ZImageShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('裁切形态', 'Shapes'),
          description: s.pick(
            '纯 Flutter Image 封装，零第三方图片插件依赖',
            'Pure Flutter Image wrapper with zero external dependencies',
          ),
          child: ZShowcaseCard(
            child: Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              children: [
                ZImage(
                  image: MemoryImage(_kSampleImageBytes),
                  width: 80,
                  height: 80,
                  shape: ZImageShape.rectangle,
                  semanticLabel: s.pick('方形图片', 'Rectangle image'),
                ),
                ZImage(
                  image: MemoryImage(_kSampleImageBytes),
                  width: 80,
                  height: 80,
                  shape: ZImageShape.rounded,
                  semanticLabel: s.pick('圆角图片', 'Rounded image'),
                ),
                ZImage(
                  image: MemoryImage(_kSampleImageBytes),
                  width: 80,
                  height: 80,
                  shape: ZImageShape.circle,
                  semanticLabel: s.pick('圆形图片', 'Circle image'),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('空源与加载失败降级', 'Empty & Error Fallback'),
          child: ZShowcaseCard(
            child: Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              children: [
                const ZImage(
                  width: 96,
                  height: 72,
                  shape: ZImageShape.rounded,
                ),
                ZImage(
                  image: MemoryImage(Uint8List.fromList([1, 2, 3])),
                  width: 96,
                  height: 72,
                  shape: ZImageShape.rounded,
                  errorWidget: ColoredBox(
                    color: context.zTokens.bgPage,
                    child: Center(
                      child: Text(
                        s.pick('自定义失败', 'Custom Error'),
                        style: ZTextStyles.caption.copyWith(
                          color: context.zTokens.textTertiary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
