import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/services/image_service.dart';
import '../core/utils/file_utils.dart';
import 'base_provider.dart';
import 'image/base_image_provider.dart';

enum ExamPhotoPreset {
  ssc('SSC (100×120 · <50 KB)', 100, 120, 50),
  upsc('UPSC (350×350 · <300 KB)', 350, 350, 300),
  neetJee('NEET / JEE (200×230 · <200 KB)', 200, 230, 200),
  gate('GATE (240×320 · <200 KB)', 240, 320, 200);

  final String label;
  final int width;
  final int height;
  final int maxKb;
  const ExamPhotoPreset(this.label, this.width, this.height, this.maxKb);
}

class ExamPhotoProvider extends BaseImageProvider {
  ExamPhotoPreset _preset = ExamPhotoPreset.ssc;
  ExamPhotoPreset get preset => _preset;

  void setPreset(ExamPhotoPreset v) {
    _preset = v;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'exam_photo',
      extension: 'jpg',
      failMessage: 'Could not resize exam photo.',
      job: (out, _) async {
        final dir = await ffmpeg.sessionDirectory();
        final resized = p.join(
          dir.path,
          'exam_tmp_${DateTime.now().microsecondsSinceEpoch}.jpg',
        );
        final okResize = await imageTools.resize(
          input: inputPath!,
          output: resized,
          width: _preset.width,
          height: _preset.height,
          target: ImageFormat.jpg,
          quality: 95,
        );
        if (!okResize) return false;
        final okKb = await imageTools.fitToKb(
          input: resized,
          output: out,
          target: ImageFormat.jpg,
          maxBytes: _preset.maxKb * 1024,
        );
        await File(resized).delete().catchError((_) => File(resized));
        return okKb;
      },
    );
  }
}

enum SignaturePreset {
  ssc('SSC (140×60 · <20 KB)', 140, 60, 20),
  upsc('UPSC (350×150 · <100 KB)', 350, 150, 100),
  bank('IBPS / Bank (140×60 · <20 KB)', 140, 60, 20);

  final String label;
  final int width;
  final int height;
  final int maxKb;
  const SignaturePreset(this.label, this.width, this.height, this.maxKb);
}

class SignatureResizerProvider extends BaseImageProvider {
  SignaturePreset _preset = SignaturePreset.ssc;
  bool _enhanceInk = true;

  SignaturePreset get preset => _preset;
  bool get enhanceInk => _enhanceInk;

  void setPreset(SignaturePreset v) {
    _preset = v;
    notifyListeners();
  }

  void setEnhanceInk(bool v) {
    _enhanceInk = v;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'signature',
      extension: 'jpg',
      failMessage: 'Could not resize signature.',
      job: (out, _) async {
        final dir = await ffmpeg.sessionDirectory();
        var current = inputPath!;
        String? tempClean;
        if (_enhanceInk) {
          tempClean = p.join(
            dir.path,
            'sig_clean_${DateTime.now().microsecondsSinceEpoch}.jpg',
          );
          final okClean = await imageTools.enhanceSignature(
            input: current,
            output: tempClean,
            target: ImageFormat.jpg,
          );
          if (!okClean) return false;
          current = tempClean;
        }
        final resized = p.join(
          dir.path,
          'sig_tmp_${DateTime.now().microsecondsSinceEpoch}.jpg',
        );
        final okResize = await imageTools.resize(
          input: current,
          output: resized,
          width: _preset.width,
          height: _preset.height,
          target: ImageFormat.jpg,
          quality: 95,
        );
        if (tempClean != null) {
          await File(tempClean).delete().catchError((_) => File(tempClean!));
        }
        if (!okResize) return false;
        final okKb = await imageTools.fitToKb(
          input: resized,
          output: out,
          target: ImageFormat.jpg,
          maxBytes: _preset.maxKb * 1024,
        );
        await File(resized).delete().catchError((_) => File(resized));
        return okKb;
      },
    );
  }
}

class PhotoSignatureCombinerProvider extends BaseToolProvider {
  String? _photoPath;
  String? _signaturePath;
  bool _vertical = true;

  String? get photoPath => _photoPath;
  String? get signaturePath => _signaturePath;
  bool get vertical => _vertical;

  Future<void> pickPhoto() async {
    if (isBusy) return;
    final path = await fileService.pickImage();
    if (path != null) {
      _photoPath = path;
      notifyListeners();
    }
  }

  Future<void> pickSignature() async {
    if (isBusy) return;
    final path = await fileService.pickImage();
    if (path != null) {
      _signaturePath = path;
      notifyListeners();
    }
  }

  void setVertical(bool v) {
    _vertical = v;
    notifyListeners();
  }

  Future<void> process() async {
    if (_photoPath == null || _signaturePath == null) return;
    await runJob(
      suffix: 'photo_sig',
      extension: 'png',
      failMessage: 'Could not combine photo and signature.',
      job: (out, onProgress) async {
        onProgress(0.2);
        final pImg = await _decodeImage(_photoPath!);
        final sImg = await _decodeImage(_signaturePath!);
        onProgress(0.5);

        const pad = 24.0;
        const gap = 20.0;
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);

        int outW;
        int outH;
        if (_vertical) {
          final targetW = pImg.width.toDouble();
          final sigScale = targetW / sImg.width;
          final sigH = sImg.height * sigScale;
          outW = (targetW + pad * 2).round();
          outH = (pImg.height + sigH + gap + pad * 2).round();
          canvas.drawRect(
            Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble()),
            Paint()..color = Colors.white,
          );
          canvas.drawImage(pImg, const Offset(pad, pad), Paint());
          canvas.drawImageRect(
            sImg,
            Rect.fromLTWH(0, 0, sImg.width.toDouble(), sImg.height.toDouble()),
            Rect.fromLTWH(pad, pad + pImg.height + gap, targetW, sigH),
            Paint()..filterQuality = FilterQuality.high,
          );
        } else {
          final targetH = pImg.height.toDouble();
          final sigScale = targetH / sImg.height;
          final sigW = sImg.width * sigScale;
          outW = (pImg.width + sigW + gap + pad * 2).round();
          outH = (targetH + pad * 2).round();
          canvas.drawRect(
            Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble()),
            Paint()..color = Colors.white,
          );
          canvas.drawImage(pImg, const Offset(pad, pad), Paint());
          canvas.drawImageRect(
            sImg,
            Rect.fromLTWH(0, 0, sImg.width.toDouble(), sImg.height.toDouble()),
            Rect.fromLTWH(pad + pImg.width + gap, pad, sigW, targetH),
            Paint()..filterQuality = FilterQuality.high,
          );
        }

        final img = await recorder.endRecording().toImage(outW, outH);
        final png = await img.toByteData(format: ui.ImageByteFormat.png);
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
    _photoPath = null;
    _signaturePath = null;
  }
}

class ExactSizePdfProvider extends BaseToolProvider {
  final List<String> _imagePaths = [];
  int _targetKb = 200;
  String _resultSize = '';

  List<String> get imagePaths => List.unmodifiable(_imagePaths);
  int get targetKb => _targetKb;
  String get resultSize => _resultSize;

  Future<void> addImages() async {
    if (isBusy) return;
    final picked = await fileService.pickImages();
    if (picked == null || picked.isEmpty) return;
    _imagePaths.addAll(picked);
    notifyListeners();
  }

  void removeAt(int index) {
    _imagePaths.removeAt(index);
    notifyListeners();
  }

  void setTargetKb(int kb) {
    _targetKb = kb;
    notifyListeners();
  }

  void clearAll() {
    _imagePaths.clear();
    reset();
  }

  Future<void> process() async {
    if (_imagePaths.isEmpty) return;
    await runJob(
      suffix: 'exact_pdf',
      extension: 'pdf',
      failMessage: 'Could not generate PDF under $_targetKb KB.',
      job: (out, onProgress) async {
        final dir = await ffmpeg.sessionDirectory();
        final maxBytes = _targetKb * 1024;
        const qualities = [80, 60, 45, 30, 20];

        for (var qIdx = 0; qIdx < qualities.length; qIdx++) {
          final q = qualities[qIdx];
          final doc = pw.Document();
          for (var i = 0; i < _imagePaths.length; i++) {
            final tmp = p.join(
              dir.path,
              'epdf_${q}_${i}_${DateTime.now().microsecondsSinceEpoch}.jpg',
            );
            await ImageService.instance.convert(
              input: _imagePaths[i],
              output: tmp,
              target: ImageFormat.jpg,
              quality: q,
            );
            final bytes = await File(tmp).readAsBytes();
            await File(tmp).delete().catchError((_) => File(tmp));
            final img = pw.MemoryImage(bytes);
            doc.addPage(
              pw.Page(
                pageFormat: PdfPageFormat.a4,
                margin: const pw.EdgeInsets.all(16),
                build: (_) =>
                    pw.Center(child: pw.Image(img, fit: pw.BoxFit.contain)),
              ),
            );
          }
          final pdfBytes = await doc.save();
          onProgress((qIdx + 1) / qualities.length);
          if (pdfBytes.length <= maxBytes || qIdx == qualities.length - 1) {
            await File(out).writeAsBytes(pdfBytes);
            _resultSize = FileUtils.formatFileSize(pdfBytes.length);
            onProgress(1.0);
            return true;
          }
        }
        return false;
      },
    );
  }

  @override
  void onReset() {
    _imagePaths.clear();
    _resultSize = '';
  }
}

class DocumentRedactionProvider extends BaseImageProvider {
  final List<Rect> _boxes = [];
  List<Rect> get boxes => List.unmodifiable(_boxes);

  void addNormalizedBox(Rect rect) {
    final clamped = Rect.fromLTRB(
      rect.left.clamp(0.0, 1.0),
      rect.top.clamp(0.0, 1.0),
      rect.right.clamp(0.0, 1.0),
      rect.bottom.clamp(0.0, 1.0),
    );
    if (clamped.width < 0.01 || clamped.height < 0.01) return;
    _boxes.add(clamped);
    notifyListeners();
  }

  void undoLast() {
    if (_boxes.isEmpty) return;
    _boxes.removeLast();
    notifyListeners();
  }

  void clearBoxes() {
    _boxes.clear();
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null || _boxes.isEmpty) return;
    await runJob(
      suffix: 'redacted',
      extension: 'png',
      failMessage: 'Could not redact document.',
      job: (out, onProgress) async {
        onProgress(0.3);
        final img = await _decodeImage(inputPath!);
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawImage(img, Offset.zero, Paint());
        final paint = Paint()..color = Colors.black;
        for (final b in _boxes) {
          canvas.drawRect(
            Rect.fromLTRB(
              b.left * img.width,
              b.top * img.height,
              b.right * img.width,
              b.bottom * img.height,
            ),
            paint,
          );
        }
        final rendered = await recorder.endRecording().toImage(
          img.width,
          img.height,
        );
        final png = await rendered.toByteData(format: ui.ImageByteFormat.png);
        if (png == null) return false;
        await File(out).writeAsBytes(png.buffer.asUint8List());
        onProgress(1.0);
        return true;
      },
    );
  }

  @override
  void onReset() {
    super.onReset();
    _boxes.clear();
  }
}

class IdCardCombinerProvider extends BaseToolProvider {
  String? _frontPath;
  String? _backPath;
  bool _stacked = true;

  String? get frontPath => _frontPath;
  String? get backPath => _backPath;
  bool get stacked => _stacked;

  Future<void> pickFront() async {
    if (isBusy) return;
    final path = await fileService.pickImage();
    if (path != null) {
      _frontPath = path;
      notifyListeners();
    }
  }

  Future<void> pickBack() async {
    if (isBusy) return;
    final path = await fileService.pickImage();
    if (path != null) {
      _backPath = path;
      notifyListeners();
    }
  }

  void setStacked(bool v) {
    _stacked = v;
    notifyListeners();
  }

  Future<void> process() async {
    if (_frontPath == null || _backPath == null) return;
    await runJob(
      suffix: 'id_card',
      extension: 'png',
      failMessage: 'Could not combine ID card sides.',
      job: (out, onProgress) async {
        onProgress(0.2);
        final fImg = await _decodeImage(_frontPath!);
        final bImg = await _decodeImage(_backPath!);
        onProgress(0.5);

        const pad = 40.0;
        const gap = 32.0;
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);

        int outW;
        int outH;
        if (_stacked) {
          final targetW = math.max(fImg.width, bImg.width).toDouble();
          final fH = fImg.height * (targetW / fImg.width);
          final bH = bImg.height * (targetW / bImg.width);
          outW = (targetW + pad * 2).round();
          outH = (fH + bH + gap + pad * 2).round();
          canvas.drawRect(
            Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble()),
            Paint()..color = Colors.white,
          );
          canvas.drawImageRect(
            fImg,
            Rect.fromLTWH(0, 0, fImg.width.toDouble(), fImg.height.toDouble()),
            Rect.fromLTWH(pad, pad, targetW, fH),
            Paint()..filterQuality = FilterQuality.high,
          );
          canvas.drawImageRect(
            bImg,
            Rect.fromLTWH(0, 0, bImg.width.toDouble(), bImg.height.toDouble()),
            Rect.fromLTWH(pad, pad + fH + gap, targetW, bH),
            Paint()..filterQuality = FilterQuality.high,
          );
        } else {
          final targetH = math.max(fImg.height, bImg.height).toDouble();
          final fW = fImg.width * (targetH / fImg.height);
          final bW = bImg.width * (targetH / bImg.height);
          outW = (fW + bW + gap + pad * 2).round();
          outH = (targetH + pad * 2).round();
          canvas.drawRect(
            Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble()),
            Paint()..color = Colors.white,
          );
          canvas.drawImageRect(
            fImg,
            Rect.fromLTWH(0, 0, fImg.width.toDouble(), fImg.height.toDouble()),
            Rect.fromLTWH(pad, pad, fW, targetH),
            Paint()..filterQuality = FilterQuality.high,
          );
          canvas.drawImageRect(
            bImg,
            Rect.fromLTWH(0, 0, bImg.width.toDouble(), bImg.height.toDouble()),
            Rect.fromLTWH(pad + fW + gap, pad, bW, targetH),
            Paint()..filterQuality = FilterQuality.high,
          );
        }

        final img = await recorder.endRecording().toImage(outW, outH);
        final png = await img.toByteData(format: ui.ImageByteFormat.png);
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
    _frontPath = null;
    _backPath = null;
  }
}

Future<ui.Image> _decodeImage(String path) async {
  final bytes = await File(path).readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  return frame.image;
}
