import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../core/services/image_service.dart';
import '../base_provider.dart';
import 'base_image_provider.dart';

class ImageSketchProvider extends BaseImageProvider {
  int _sigma = 12;
  int get sigma => _sigma;

  void setSigma(int v) {
    _sigma = v;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'sketch',
      extension: sameFormatExtension,
      failMessage: 'Could not convert image to sketch.',
      job: (out, _) => imageTools.sketch(
        input: inputPath!,
        output: out,
        target: sameFormat,
        sigma: _sigma,
      ),
    );
  }
}

class ImageBlurProvider extends BaseImageProvider {
  double _sigma = 10;
  double get sigma => _sigma;

  void setSigma(double v) {
    _sigma = v;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'blurred',
      extension: sameFormatExtension,
      failMessage: 'Could not blur image.',
      job: (out, _) => imageTools.blur(
        input: inputPath!,
        output: out,
        target: sameFormat,
        sigma: _sigma,
      ),
    );
  }
}

class ColourPickerProvider extends BaseImageProvider {
  ui.Image? _decoded;
  ByteData? _rgba;
  Color? _pickedColor;
  Offset? _normalizedPos;

  Color? get pickedColor => _pickedColor;
  Offset? get normalizedPos => _normalizedPos;

  String get hexCode {
    final c = _pickedColor;
    if (c == null) return '--';
    final r = (c.r * 255).round().toRadixString(16).padLeft(2, '0');
    final g = (c.g * 255).round().toRadixString(16).padLeft(2, '0');
    final b = (c.b * 255).round().toRadixString(16).padLeft(2, '0');
    return '#${r.toUpperCase()}${g.toUpperCase()}${b.toUpperCase()}';
  }

  String get rgbCode {
    final c = _pickedColor;
    if (c == null) return '--';
    return 'rgb(${(c.r * 255).round()}, ${(c.g * 255).round()}, ${(c.b * 255).round()})';
  }

  @override
  Future<void> onInputChanged(String path) async {
    await super.onInputChanged(path);
    _pickedColor = null;
    _normalizedPos = null;
    final bytes = await File(path).readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    _decoded = frame.image;
    _rgba = await _decoded!.toByteData(format: ui.ImageByteFormat.rawRgba);
  }

  void pickAt(Offset normalized) {
    final img = _decoded;
    final data = _rgba;
    if (img == null || data == null) return;
    final nx = normalized.dx.clamp(0.0, 1.0);
    final ny = normalized.dy.clamp(0.0, 1.0);
    _normalizedPos = Offset(nx, ny);
    final x = (nx * (img.width - 1)).round();
    final y = (ny * (img.height - 1)).round();
    final offset = (y * img.width + x) * 4;
    if (offset + 3 >= data.lengthInBytes) return;
    final r = data.getUint8(offset);
    final g = data.getUint8(offset + 1);
    final b = data.getUint8(offset + 2);
    final a = data.getUint8(offset + 3);
    _pickedColor = Color.fromARGB(a, r, g, b);
    notifyListeners();
  }

  @override
  void onReset() {
    super.onReset();
    _decoded = null;
    _rgba = null;
    _pickedColor = null;
    _normalizedPos = null;
  }
}

enum StitchDirection {
  vertical('Vertical'),
  horizontal('Horizontal');

  final String label;
  const StitchDirection(this.label);
}

class ImageStitchProvider extends BaseToolProvider {
  final List<String> _paths = [];
  StitchDirection _direction = StitchDirection.vertical;

  List<String> get paths => List.unmodifiable(_paths);
  StitchDirection get direction => _direction;

  Future<void> addImages() async {
    if (isBusy) return;
    final picked = await fileService.pickImages();
    if (picked == null || picked.isEmpty) return;
    _paths.addAll(picked);
    notifyListeners();
  }

  void removeAt(int index) {
    _paths.removeAt(index);
    notifyListeners();
  }

  void setDirection(StitchDirection d) {
    _direction = d;
    notifyListeners();
  }

  void clearAll() {
    _paths.clear();
    reset();
  }

  Future<void> process() async {
    if (_paths.length < 2) return;
    await runJob(
      suffix: 'stitched',
      extension: 'png',
      failMessage: 'Could not stitch images.',
      job: (out, onProgress) async {
        final images = <ui.Image>[];
        for (var i = 0; i < _paths.length; i++) {
          final bytes = await File(_paths[i]).readAsBytes();
          final codec = await ui.instantiateImageCodec(bytes);
          final frame = await codec.getNextFrame();
          images.add(frame.image);
          onProgress(((i + 1) / _paths.length) * 0.5);
        }

        final isVert = _direction == StitchDirection.vertical;
        final totalW = isVert
            ? images.map((e) => e.width).reduce(math.max)
            : images.fold<int>(0, (s, e) => s + e.width);
        final totalH = isVert
            ? images.fold<int>(0, (s, e) => s + e.height)
            : images.map((e) => e.height).reduce(math.max);

        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawRect(
          Rect.fromLTWH(0, 0, totalW.toDouble(), totalH.toDouble()),
          Paint()..color = Colors.white,
        );
        var offset = 0.0;
        for (final img in images) {
          if (isVert) {
            final dx = (totalW - img.width) / 2.0;
            canvas.drawImage(img, Offset(dx, offset), Paint());
            offset += img.height;
          } else {
            final dy = (totalH - img.height) / 2.0;
            canvas.drawImage(img, Offset(offset, dy), Paint());
            offset += img.width;
          }
        }
        onProgress(0.8);
        final stitched = await recorder.endRecording().toImage(totalW, totalH);
        final png = await stitched.toByteData(format: ui.ImageByteFormat.png);
        if (png == null) return false;
        await File(out).writeAsBytes(png.buffer.asUint8List());
        onProgress(1.0);
        return true;
      },
    );
  }

  @override
  Future<bool> saveToGallery() async {
    final path = outputPath;
    if (path == null) return false;
    return storage.saveImageToGallery(path);
  }

  @override
  void onReset() {
    _paths.clear();
  }
}

enum BulkImageAction {
  compress('Compress (75%)'),
  convertJpg('Convert to JPG'),
  convertWebp('Convert to WEBP');

  final String label;
  const BulkImageAction(this.label);
}

class BulkImageProvider extends BaseToolProvider {
  final List<String> _paths = [];
  List<String> _partPaths = [];
  BulkImageAction _action = BulkImageAction.compress;

  List<String> get paths => List.unmodifiable(_paths);
  List<String> get partPaths => _partPaths;
  BulkImageAction get action => _action;

  Future<void> addImages() async {
    if (isBusy) return;
    final picked = await fileService.pickImages();
    if (picked == null || picked.isEmpty) return;
    _paths.addAll(picked);
    notifyListeners();
  }

  void removeAt(int index) {
    _paths.removeAt(index);
    notifyListeners();
  }

  void setAction(BulkImageAction a) {
    _action = a;
    notifyListeners();
  }

  void clearAll() {
    _paths.clear();
    reset();
  }

  Future<void> process() async {
    if (_paths.isEmpty) return;
    await runJob(
      suffix: 'bulk',
      extension: 'jpg',
      failMessage: 'Bulk processing failed.',
      job: (out, onProgress) async {
        final dir = await ffmpeg.sessionDirectory();
        final outList = <String>[];
        for (var i = 0; i < _paths.length; i++) {
          final src = _paths[i];
          final target = switch (_action) {
            BulkImageAction.compress => ImageFormat.of(src),
            BulkImageAction.convertJpg => ImageFormat.jpg,
            BulkImageAction.convertWebp => ImageFormat.webp,
          };
          final dest = p.join(
            dir.path,
            'bulk_${i + 1}_${DateTime.now().microsecondsSinceEpoch}.${target.extension}',
          );
          final ok = await ImageService.instance.convert(
            input: src,
            output: dest,
            target: target,
            quality: _action == BulkImageAction.compress ? 75 : 90,
          );
          if (!ok) return false;
          outList.add(dest);
          onProgress((i + 1) / _paths.length);
        }
        _partPaths = outList;
        await File(outList.first).copy(out);
        return true;
      },
    );
  }

  Future<bool> saveAllToGallery({
    void Function(double progress)? onProgress,
  }) async {
    if (_partPaths.isEmpty) return false;
    var allOk = true;
    for (var i = 0; i < _partPaths.length; i++) {
      final ok = await storage.saveImageToGallery(_partPaths[i]);
      allOk = allOk && ok;
      onProgress?.call((i + 1) / _partPaths.length);
    }
    return allOk;
  }

  @override
  Future<bool> saveToGallery() => saveAllToGallery();

  @override
  Future<void> share() => storage.shareFiles(_partPaths);

  Future<void> sharePart(String path) => storage.shareFilePath(path);

  @override
  Future<void> onOutputDiscarded() async {
    for (final path in _partPaths) {
      await File(path).delete().catchError((_) => File(path));
    }
    _partPaths = [];
  }

  @override
  void onReset() {
    _paths.clear();
    _partPaths = [];
  }
}

class ImageBase64Provider extends BaseImageProvider {
  bool _includeDataUri = true;
  String _encoded = '';

  bool get includeDataUri => _includeDataUri;
  String get encoded => _encoded;

  void setIncludeDataUri(bool v) {
    _includeDataUri = v;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'base64',
      extension: 'txt',
      failMessage: 'Could not encode image.',
      job: (out, onProgress) async {
        onProgress(0.3);
        final bytes = await File(inputPath!).readAsBytes();
        final b64 = base64Encode(bytes);
        final mime = storage.mimeTypeFor(inputPath!);
        _encoded = _includeDataUri ? 'data:$mime;base64,$b64' : b64;
        await File(out).writeAsString(_encoded);
        onProgress(1.0);
        return true;
      },
    );
  }

  @override
  void onReset() {
    super.onReset();
    _encoded = '';
  }
}
