import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import 'base_provider.dart';

class VideoReverseProvider extends BaseToolProvider {
  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'reversed',
      extension: 'mp4',
      failMessage: 'Could not reverse this video.',
      job: (out, onProgress) => ffmpeg.reverseVideo(
        inputPath: inputPath!,
        outputPath: out,
        onProgress: onProgress,
      ),
    );
  }
}

class VideoToImagesProvider extends BaseToolProvider {
  double _fps = 1.0;
  List<String> _partPaths = [];

  double get fps => _fps;
  List<String> get partPaths => _partPaths;

  void setFps(double v) {
    _fps = v;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'frames',
      extension: 'png',
      failMessage: 'Could not extract frames.',
      job: (out, onProgress) async {
        final dir = await ffmpeg.sessionDirectory();
        final batchDir = Directory(
          p.join(dir.path, 'frames_${DateTime.now().microsecondsSinceEpoch}'),
        )..createSync(recursive: true);
        final pattern = p.join(batchDir.path, 'frame_%04d.png');
        final ok = await ffmpeg.videoToImages(
          inputPath: inputPath!,
          outputPattern: pattern,
          fps: _fps,
          onProgress: onProgress,
        );
        if (!ok) return false;
        final files = batchDir
            .listSync()
            .whereType<File>()
            .map((f) => f.path)
            .toList()
          ..sort();
        if (files.isEmpty) return false;
        _partPaths = files;
        await File(files.first).copy(out);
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
    _fps = 1.0;
    _partPaths = [];
  }
}

enum VideoCropAspect {
  square('1:1 Square', 1.0),
  landscape('16:9 Wide', 16 / 9),
  portrait('9:16 Reels', 9 / 16),
  classic('4:3 Classic', 4 / 3),
  social('4:5 Post', 4 / 5);

  final String label;
  final double ratio;
  const VideoCropAspect(this.label, this.ratio);
}

class VideoCropProvider extends BaseToolProvider {
  VideoCropAspect _aspect = VideoCropAspect.square;
  VideoCropAspect get aspect => _aspect;

  void setAspect(VideoCropAspect a) {
    _aspect = a;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'cropped',
      extension: 'mp4',
      failMessage: 'Could not crop this video.',
      job: (out, onProgress) => ffmpeg.cropVideo(
        inputPath: inputPath!,
        outputPath: out,
        aspectRatio: _aspect.ratio,
        onProgress: onProgress,
      ),
    );
  }
}

enum VideoWatermarkCorner {
  topLeft('Top Left', '24:24'),
  topRight('Top Right', 'W-w-24:24'),
  bottomLeft('Bottom Left', '24:H-h-24'),
  bottomRight('Bottom Right', 'W-w-24:H-h-24'),
  center('Center', '(W-w)/2:(H-h)/2');

  final String label;
  final String expr;
  const VideoWatermarkCorner(this.label, this.expr);
}

class VideoWatermarkProvider extends BaseToolProvider {
  String? _watermarkPath;
  VideoWatermarkCorner _corner = VideoWatermarkCorner.bottomRight;
  double _opacity = 0.85;
  double _duration = 0;
  bool _useTimeRange = false;
  double _start = 0;
  double _end = 0;

  String? get watermarkPath => _watermarkPath;
  VideoWatermarkCorner get corner => _corner;
  double get opacity => _opacity;
  double get duration => _duration;
  bool get useTimeRange => _useTimeRange;
  double get start => _start;
  double get end => _end;

  @override
  Future<void> onInputChanged(String path) async {
    final info = await ffmpeg.probe(path);
    _duration = info.durationSecs;
    _start = 0;
    _end = _duration;
  }

  Future<void> pickWatermark() async {
    if (isBusy) return;
    final path = await fileService.pickImage();
    if (path == null) return;
    _watermarkPath = path;
    notifyListeners();
  }

  void setCorner(VideoWatermarkCorner c) {
    _corner = c;
    notifyListeners();
  }

  void setOpacity(double v) {
    _opacity = v;
    notifyListeners();
  }

  void setUseTimeRange(bool v) {
    _useTimeRange = v;
    notifyListeners();
  }

  void setTimeRange(RangeValues values) {
    _start = values.start.clamp(0, _duration);
    _end = values.end.clamp(_start + 0.2, _duration);
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null || _watermarkPath == null) return;
    await runJob(
      suffix: 'watermarked',
      extension: 'mp4',
      failMessage: 'Could not add watermark to video.',
      job: (out, onProgress) => ffmpeg.watermarkVideo(
        inputPath: inputPath!,
        watermarkPath: _watermarkPath!,
        outputPath: out,
        overlayExpr: _corner.expr,
        opacity: _opacity,
        startSecs: _useTimeRange ? _start : null,
        endSecs: _useTimeRange ? _end : null,
        onProgress: onProgress,
      ),
    );
  }

  @override
  void onReset() {
    _watermarkPath = null;
    _corner = VideoWatermarkCorner.bottomRight;
    _opacity = 0.85;
    _duration = 0;
    _useTimeRange = false;
    _start = 0;
    _end = 0;
  }
}

class VideoThumbnailProvider extends BaseToolProvider {
  double _duration = 0;
  double _position = 0;
  String _titleText = '';

  double get duration => _duration;
  double get position => _position;
  String get titleText => _titleText;

  @override
  Future<void> onInputChanged(String path) async {
    final info = await ffmpeg.probe(path);
    _duration = info.durationSecs;
    _position = (_duration * 0.2).clamp(0, _duration);
  }

  void setPosition(double v) {
    _position = v.clamp(0, _duration);
    notifyListeners();
  }

  void setTitleText(String text) {
    _titleText = text;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'thumbnail',
      extension: 'png',
      failMessage: 'Could not create thumbnail.',
      job: (out, onProgress) async {
        onProgress(0.2);
        final ok = await ffmpeg.extractFrame(
          inputPath: inputPath!,
          outputPath: out,
          atSecs: _position,
        );
        if (!ok) return false;
        onProgress(0.6);
        final caption = _titleText.trim();
        if (caption.isEmpty) {
          onProgress(1.0);
          return true;
        }
        final bytes = await File(out).readAsBytes();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        final img = frame.image;
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawImage(img, Offset.zero, Paint());

        final bannerH = (img.height * 0.18).clamp(60.0, 220.0);
        final gradientPaint = Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, img.height - bannerH * 1.4),
            Offset(0, img.height.toDouble()),
            [Colors.transparent, Colors.black.withValues(alpha: 0.82)],
          );
        canvas.drawRect(
          Rect.fromLTWH(
            0,
            img.height - bannerH * 1.4,
            img.width.toDouble(),
            bannerH * 1.4,
          ),
          gradientPaint,
        );

        final pb = ui.ParagraphBuilder(
          ui.ParagraphStyle(
            textAlign: TextAlign.left,
            maxLines: 2,
            ellipsis: '...',
          ),
        )
          ..pushStyle(
            ui.TextStyle(
              color: Colors.white,
              fontSize: (img.height * 0.055).clamp(22.0, 72.0),
              fontWeight: FontWeight.w800,
              shadows: const [
                Shadow(
                  color: Colors.black87,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          )
          ..addText(caption);
        final paragraph = pb.build()
          ..layout(ui.ParagraphConstraints(width: img.width - 48.0));
        canvas.drawParagraph(
          paragraph,
          Offset(24, img.height - paragraph.height - 24),
        );

        final rendered = await recorder.endRecording().toImage(
          img.width,
          img.height,
        );
        final pngData = await rendered.toByteData(
          format: ui.ImageByteFormat.png,
        );
        if (pngData == null) return false;
        await File(out).writeAsBytes(pngData.buffer.asUint8List());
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
    _duration = 0;
    _position = 0;
    _titleText = '';
  }
}

class AddSubtitlesProvider extends BaseToolProvider {
  String? _subtitlePath;
  String? get subtitlePath => _subtitlePath;

  Future<void> pickSubtitle() async {
    if (isBusy) return;
    final path = await fileService.pickSubtitle();
    if (path == null) return;
    _subtitlePath = path;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null || _subtitlePath == null) return;
    await runJob(
      suffix: 'subtitled',
      extension: 'mp4',
      failMessage: 'Could not burn subtitles into video.',
      job: (out, onProgress) => ffmpeg.burnSubtitles(
        inputPath: inputPath!,
        subtitlePath: _subtitlePath!,
        outputPath: out,
        onProgress: onProgress,
      ),
    );
  }

  @override
  void onReset() {
    _subtitlePath = null;
  }
}

class VideoBlurProvider extends BaseToolProvider {
  int _strength = 10;
  int get strength => _strength;

  void setStrength(int v) {
    _strength = v;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'blurred',
      extension: 'mp4',
      failMessage: 'Could not blur this video.',
      job: (out, onProgress) => ffmpeg.blurVideo(
        inputPath: inputPath!,
        outputPath: out,
        strength: _strength,
        onProgress: onProgress,
      ),
    );
  }
}

enum VideoResolutionPreset {
  p1080('1080p Full HD', 1080),
  p720('720p HD', 720),
  p480('480p SD', 480),
  p360('360p Compact', 360);

  final String label;
  final int height;
  const VideoResolutionPreset(this.label, this.height);
}

class VideoResolutionProvider extends BaseToolProvider {
  VideoResolutionPreset _preset = VideoResolutionPreset.p720;
  VideoResolutionPreset get preset => _preset;

  void setPreset(VideoResolutionPreset p) {
    _preset = p;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'resized_${_preset.height}p',
      extension: 'mp4',
      failMessage: 'Could not change video resolution.',
      job: (out, onProgress) => ffmpeg.resizeVideo(
        inputPath: inputPath!,
        outputPath: out,
        targetHeight: _preset.height,
        onProgress: onProgress,
      ),
    );
  }
}
