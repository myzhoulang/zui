import 'dart:math' as math;
import 'dart:typed_data';

/// Generates crisp, zero-dependency 24-bit BMP images for showcase demos so
/// `ZImage`, `ZAvatar`, and `ZImagePreview` render real graphics offline and
/// inside widget tests.
Uint8List _buildBmp(
  int width,
  int height,
  (int r, int g, int b) Function(int x, int y, int w, int h) pixel,
) {
  final rowStride = (width * 3 + 3) & ~3;
  final imageSize = rowStride * height;
  final fileSize = 54 + imageSize;
  final data = Uint8List(fileSize);
  final header = ByteData.view(data.buffer);

  // BITMAPFILEHEADER (14 bytes)
  data[0] = 0x42; // B
  data[1] = 0x4D; // M
  header.setUint32(2, fileSize, Endian.little);
  header.setUint32(10, 54, Endian.little);

  // BITMAPINFOHEADER (40 bytes)
  header.setUint32(14, 40, Endian.little);
  header.setInt32(18, width, Endian.little);
  header.setInt32(22, height, Endian.little);
  header.setUint16(26, 1, Endian.little);
  header.setUint16(28, 24, Endian.little);
  header.setUint32(34, imageSize, Endian.little);
  header.setUint32(38, 2835, Endian.little);
  header.setUint32(42, 2835, Endian.little);

  for (var y = 0; y < height; y++) {
    final rowOffset = 54 + (height - 1 - y) * rowStride;
    for (var x = 0; x < width; x++) {
      final (r, g, b) = pixel(x, y, width, height);
      final idx = rowOffset + x * 3;
      data[idx] = b.clamp(0, 255);
      data[idx + 1] = g.clamp(0, 255);
      data[idx + 2] = r.clamp(0, 255);
    }
  }
  return data;
}

int _lerpInt(int a, int b, double t) => (a + (b - a) * t).round();

Uint8List _scenicBmp({
  required (int, int, int) skyTop,
  required (int, int, int) skyBottom,
  required (int, int, int) hillFar,
  required (int, int, int) hillNear,
  required (int, int, int) sunColor,
  required double sunX,
  required double sunY,
}) {
  return _buildBmp(160, 120, (x, y, w, h) {
    final u = x / (w - 1);
    final v = y / (h - 1);

    final farLine = 0.56 + 0.08 * math.sin(u * math.pi * 2.1 + 0.6);
    final nearLine = 0.72 + 0.09 * math.sin(u * math.pi * 1.7 + 2.2);

    if (v >= nearLine) return hillNear;
    if (v >= farLine) return hillFar;

    final dx = (u - sunX) * (w / h);
    final dy = v - sunY;
    if (dx * dx + dy * dy <= 0.013) return sunColor;

    return (
      _lerpInt(skyTop.$1, skyBottom.$1, v / 0.7),
      _lerpInt(skyTop.$2, skyBottom.$2, v / 0.7),
      _lerpInt(skyTop.$3, skyBottom.$3, v / 0.7),
    );
  });
}

Uint8List _avatarBmp({
  required (int, int, int) bgTop,
  required (int, int, int) bgBottom,
  required (int, int, int) figure,
}) {
  return _buildBmp(80, 80, (x, y, w, h) {
    final u = x / (w - 1);
    final v = y / (h - 1);

    // Head circle
    final hdx = u - 0.5;
    final hdy = v - 0.36;
    if (hdx * hdx + hdy * hdy <= 0.032) return figure;

    // Shoulders arc
    final sdx = (u - 0.5) / 0.34;
    final sdy = (v - 0.96) / 0.34;
    if (v >= 0.56 && sdx * sdx + sdy * sdy <= 1.0) return figure;

    return (
      _lerpInt(bgTop.$1, bgBottom.$1, v),
      _lerpInt(bgTop.$2, bgBottom.$2, v),
      _lerpInt(bgTop.$3, bgBottom.$3, v),
    );
  });
}

/// Blue sky and mountain illustration (160x120 BMP).
final Uint8List zSampleScenicBlueBytes = _scenicBmp(
  skyTop: (48, 108, 214),
  skyBottom: (174, 212, 250),
  hillFar: (68, 122, 186),
  hillNear: (36, 78, 134),
  sunColor: (255, 236, 173),
  sunX: 0.72,
  sunY: 0.28,
);

/// Emerald hills illustration (160x120 BMP).
final Uint8List zSampleScenicGreenBytes = _scenicBmp(
  skyTop: (26, 148, 106),
  skyBottom: (176, 236, 210),
  hillFar: (44, 152, 108),
  hillNear: (20, 102, 74),
  sunColor: (255, 244, 196),
  sunX: 0.28,
  sunY: 0.26,
);

/// Sunset amber ridges illustration (160x120 BMP).
final Uint8List zSampleScenicAmberBytes = _scenicBmp(
  skyTop: (218, 92, 62),
  skyBottom: (252, 206, 142),
  hillFar: (168, 78, 64),
  hillNear: (92, 42, 46),
  sunColor: (255, 248, 214),
  sunX: 0.52,
  sunY: 0.38,
);

/// Clean geometric portrait avatar (80x80 BMP).
final Uint8List zSampleAvatarBytes = _avatarBmp(
  bgTop: (46, 134, 222),
  bgBottom: (116, 185, 255),
  figure: (245, 248, 252),
);

/// Warm geometric portrait avatar (80x80 BMP).
final Uint8List zSampleAvatarWarmBytes = _avatarBmp(
  bgTop: (230, 126, 34),
  bgBottom: (248, 196, 113),
  figure: (255, 250, 242),
);
