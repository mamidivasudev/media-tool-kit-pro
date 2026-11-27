import 'dart:ui';
import 'dart:typed_data';

import '../../core/services/image_service.dart';
import 'base_image_provider.dart';

/// Fixed shapes the crop frame can have. [ratio] null means free.
enum CropRatio {
  free('Free', null),
  square('1:1', 1.0),
  r43('4:3', 4 / 3),
  r34('3:4', 3 / 4),
  r169('16:9', 16 / 9),
  r916('9:16', 9 / 16);

  final String label;
  final double? ratio;
  const CropRatio(this.label, this.ratio);
}

/// Exports the selected preview rectangle from the original image.
class ImageCropProvider extends BaseImageProvider {
  String resultDetails = '';

  @override
  Future<void> onSuccess(String outputPath) async {
    await super.onSuccess(outputPath);
    final info = await ffmpeg.probe(outputPath);
    final formatLabel = ImageFormat.of(outputPath).label;
    resultDetails = info.width > 0 && info.height > 0
        ? '$dimensionsText \u2192 ${info.width} \u00d7 ${info.height} px \u00b7 $formatLabel'
        : '$outputSizeText \u00b7 $formatLabel';
  }

  CropRatio _ratio = CropRatio.free;
  ImageFormat? _format;

  CropRatio get ratio => _ratio;
  ImageFormat get format => _format ?? sameFormat;

  @override
  bool get needsWorkBytes => true;

  void setRatio(CropRatio ratio) {
    _ratio = ratio;
    notifyListeners();
  }

  void setFormat(ImageFormat format) {
    _format = format;
    notifyListeners();
  }

  Future<void> processCrop(Rect area, Uint8List preview) {
    if (!identical(preview, workBytes) || !isReady || area.isEmpty) {
      return Future.value();
    }
    // The preview is a normalized PNG. IHDR stores its displayed dimensions.
    final header = ByteData.sublistView(preview);
    final w = header.getUint32(16);
    final h = header.getUint32(20);
    final rect = Rect.fromLTRB(
      area.left / w,
      area.top / h,
      area.right / w,
      area.bottom / h,
    ).intersect(const Rect.fromLTWH(0, 0, 1, 1));
    if (rect.isEmpty) return Future.value();
    final target = format;
    final input = inputPath!;
    return runJob(
      suffix: 'cropped',
      extension: target.extension,
      failMessage: 'Cropping failed.',
      job: (out, _) => imageTools.crop(
        input: input,
        output: out,
        target: target,
        left: rect.left,
        top: rect.top,
        width: rect.width,
        height: rect.height,
      ),
    );
  }

  @override
  void onReset() {
    super.onReset();
    _ratio = CropRatio.free;
    _format = null;
  }
}
