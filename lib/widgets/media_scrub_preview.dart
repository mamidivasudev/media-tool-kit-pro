import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Displays a paused video frame scrubbed to [positionSecs], with optional
/// live [blurSigma], [cropAspectRatio] mask, or custom [overlay].
class VideoScrubPreview extends StatefulWidget {
  final String filePath;
  final double positionSecs;
  final double? blurSigma;
  final double? cropAspectRatio;
  final Widget? overlay;

  const VideoScrubPreview({
    super.key,
    required this.filePath,
    this.positionSecs = 0,
    this.blurSigma,
    this.cropAspectRatio,
    this.overlay,
  });

  @override
  State<VideoScrubPreview> createState() => _VideoScrubPreviewState();
}

class _VideoScrubPreviewState extends State<VideoScrubPreview> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _seeking = false;
  double? _pendingSeek;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  Future<void> _initController() async {
    final ctrl = VideoPlayerController.file(File(widget.filePath));
    _controller = ctrl;
    try {
      await ctrl.initialize();
      if (!mounted) return;
      setState(() => _ready = true);
      if (widget.positionSecs > 0) {
        await _seekTo(widget.positionSecs);
      }
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant VideoScrubPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filePath != widget.filePath) {
      _ready = false;
      _controller?.dispose();
      _initController();
    } else if (_ready &&
        (oldWidget.positionSecs - widget.positionSecs).abs() > 0.05) {
      _seekTo(widget.positionSecs);
    }
  }

  Future<void> _seekTo(double secs) async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    if (_seeking) {
      _pendingSeek = secs;
      return;
    }
    _seeking = true;
    try {
      await ctrl.seekTo(Duration(milliseconds: (secs * 1000).round()));
    } finally {
      _seeking = false;
      final next = _pendingSeek;
      _pendingSeek = null;
      if (next != null && mounted) {
        _seekTo(next);
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    final cs = Theme.of(context).colorScheme;
    if (!_ready || ctrl == null || !ctrl.value.isInitialized) {
      return Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    Widget video = AspectRatio(
      aspectRatio: ctrl.value.aspectRatio > 0 ? ctrl.value.aspectRatio : 16 / 9,
      child: VideoPlayer(ctrl),
    );

    if (widget.blurSigma != null && widget.blurSigma! > 0) {
      video = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(
          sigmaX: widget.blurSigma! * 0.6,
          sigmaY: widget.blurSigma! * 0.6,
        ),
        child: video,
      );
    }

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 240),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          video,
          if (widget.cropAspectRatio != null)
            Positioned.fill(
              child: CustomPaint(
                painter: _CropMaskPainter(
                  targetRatio: widget.cropAspectRatio!,
                  videoRatio: ctrl.value.aspectRatio > 0
                      ? ctrl.value.aspectRatio
                      : 16 / 9,
                ),
              ),
            ),
          if (widget.overlay != null) Positioned.fill(child: widget.overlay!),
        ],
      ),
    );
  }
}

class _CropMaskPainter extends CustomPainter {
  final double targetRatio;
  final double videoRatio;
  _CropMaskPainter({required this.targetRatio, required this.videoRatio});

  @override
  void paint(Canvas canvas, Size size) {
    double cropW;
    double cropH;
    if (size.width / size.height > targetRatio) {
      cropH = size.height;
      cropW = cropH * targetRatio;
    } else {
      cropW = size.width;
      cropH = cropW / targetRatio;
    }
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: cropW,
      height: cropH,
    );
    final mask = Path()
      ..addRect(Offset.zero & size)
      ..addRect(rect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(mask, Paint()..color = Colors.black.withValues(alpha: 0.58));
    canvas.drawRect(
      rect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _CropMaskPainter old) =>
      old.targetRatio != targetRatio || old.videoRatio != videoRatio;
}

/// Plays an audio file (or a selected [startSecs]..[endSecs] slice) inline.
class AudioRangePreview extends StatefulWidget {
  final String filePath;
  final double? startSecs;
  final double? endSecs;
  final String label;

  const AudioRangePreview({
    super.key,
    required this.filePath,
    this.startSecs,
    this.endSecs,
    this.label = 'Preview selection',
  });

  @override
  State<AudioRangePreview> createState() => _AudioRangePreviewState();
}

class _AudioRangePreviewState extends State<AudioRangePreview> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _playing = false;
  double _currentSecs = 0;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  Future<void> _initController() async {
    final ctrl = VideoPlayerController.file(File(widget.filePath));
    _controller = ctrl;
    try {
      await ctrl.initialize();
      ctrl.addListener(_onTick);
      if (!mounted) return;
      setState(() {
        _ready = true;
        _currentSecs = widget.startSecs ?? 0;
      });
    } catch (_) {}
  }

  void _onTick() {
    final ctrl = _controller;
    if (ctrl == null || !mounted) return;
    final pos = ctrl.value.position.inMilliseconds / 1000.0;
    final end = widget.endSecs ??
        (ctrl.value.duration.inMilliseconds / 1000.0);
    if (_playing && end > 0 && pos >= end) {
      ctrl.pause();
      setState(() {
        _playing = false;
        _currentSecs = widget.startSecs ?? 0;
      });
      return;
    }
    if (_playing && (pos - _currentSecs).abs() > 0.1) {
      setState(() => _currentSecs = pos);
    }
  }

  @override
  void didUpdateWidget(covariant AudioRangePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filePath != widget.filePath) {
      _ready = false;
      _playing = false;
      _controller?.removeListener(_onTick);
      _controller?.dispose();
      _initController();
    }
  }

  Future<void> _toggle() async {
    final ctrl = _controller;
    if (ctrl == null || !_ready) return;
    if (_playing) {
      await ctrl.pause();
      if (mounted) setState(() => _playing = false);
    } else {
      final start = widget.startSecs ?? 0;
      await ctrl.seekTo(Duration(milliseconds: (start * 1000).round()));
      await ctrl.play();
      if (mounted) {
        setState(() {
          _playing = true;
          _currentSecs = start;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final start = widget.startSecs ?? 0;
    final total = _controller?.value.duration.inMilliseconds != null
        ? _controller!.value.duration.inMilliseconds / 1000.0
        : 0.0;
    final end = widget.endSecs ?? total;
    final span = (end - start).clamp(0.1, 86400.0);
    final progress = _playing
        ? ((_currentSecs - start) / span).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          IconButton.filledTonal(
            onPressed: _ready ? _toggle : null,
            icon: Icon(_playing ? Icons.stop_rounded : Icons.play_arrow_rounded),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.label,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Text(
                      '${_currentSecs.toStringAsFixed(1)}s / ${end.toStringAsFixed(1)}s',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
