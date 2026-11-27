import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../providers/video_extra_providers.dart';
import '../../widgets/media_scrub_preview.dart';
import '../../widgets/parts_result.dart';
import '../../widgets/tool_widgets.dart';

class VideoReverseScreen extends StatelessWidget {
  const VideoReverseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<VideoReverseProvider>(
      title: 'Video Reverse',
      infoIcon: Icons.replay_rounded,
      infoText: 'Play your video backwards (reverses both video and audio).',
      progressMessage: 'Reversing video...',
      children: (context, p) => [
        FilePickSection(
          path: p.inputPath,
          enabled: !p.isBusy,
          onPick: p.pickVideo,
        ),
        if (p.inputPath != null) ...[
          const SizedBox(height: 16),
          VideoScrubPreview(filePath: p.inputPath!),
        ],
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Reverse Video',
          icon: Icons.replay_rounded,
          enabled: p.hasInput && !p.isBusy,
          onPressed: p.process,
        ),
        if (p.state == ProcessingState.done && p.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Video reversed!',
            filePath: p.outputPath!,
            onSave: p.saveToGallery,
            onShare: p.share,
            onEdit: p.discardResult,
          ),
        ],
      ],
    );
  }
}

class VideoToImagesScreen extends StatelessWidget {
  const VideoToImagesScreen({super.key});

  static const _fpsOptions = [0.5, 1.0, 2.0, 5.0];

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<VideoToImagesProvider>(
      title: 'Video to Images',
      infoIcon: Icons.burst_mode_rounded,
      infoText: 'Extract a sequence of PNG images from your video.',
      progressMessage: 'Extracting frames...',
      children: (context, p) => [
        FilePickSection(
          path: p.inputPath,
          enabled: !p.isBusy,
          onPick: p.pickVideo,
        ),
        if (p.inputPath != null) ...[
          const SizedBox(height: 16),
          VideoScrubPreview(filePath: p.inputPath!),
        ],
        const SizedBox(height: 20),
        ChoiceSection<double>(
          title: 'Capture rate',
          values: _fpsOptions,
          selected: p.fps,
          labelOf: (v) => v == 0.5 ? '1 frame / 2s' : '${v.toInt()} fps',
          onSelected: p.setFps,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Extract Images',
          icon: Icons.burst_mode_rounded,
          enabled: p.hasInput && !p.isBusy,
          onPressed: p.process,
        ),
        if (p.state == ProcessingState.done && p.partPaths.isNotEmpty) ...[
          const SizedBox(height: 24),
          PartsResult(
            title: '${p.partPaths.length} images extracted!',
            partLabel: 'Frame',
            paths: p.partPaths,
            onSaveAll: p.saveAllToGallery,
            onShareAll: p.share,
            onEdit: p.discardResult,
            onSharePart: p.sharePart,
          ),
        ],
      ],
    );
  }
}

class VideoCropScreen extends StatelessWidget {
  const VideoCropScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<VideoCropProvider>(
      title: 'Video Crop',
      infoIcon: Icons.crop_rounded,
      infoText: 'Center-crop your video to a target aspect ratio.',
      progressMessage: 'Cropping video...',
      children: (context, p) => [
        FilePickSection(
          path: p.inputPath,
          enabled: !p.isBusy,
          onPick: p.pickVideo,
        ),
        if (p.inputPath != null) ...[
          const SizedBox(height: 16),
          VideoScrubPreview(
            filePath: p.inputPath!,
            cropAspectRatio: p.aspect.ratio,
          ),
        ],
        const SizedBox(height: 20),
        ChoiceSection<VideoCropAspect>(
          title: 'Aspect ratio',
          values: VideoCropAspect.values,
          selected: p.aspect,
          labelOf: (a) => a.label,
          onSelected: p.setAspect,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Crop Video',
          icon: Icons.crop_rounded,
          enabled: p.hasInput && !p.isBusy,
          onPressed: p.process,
        ),
        if (p.state == ProcessingState.done && p.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Video cropped!',
            filePath: p.outputPath!,
            onSave: p.saveToGallery,
            onShare: p.share,
            onEdit: p.discardResult,
          ),
        ],
      ],
    );
  }
}

class VideoWatermarkScreen extends StatelessWidget {
  const VideoWatermarkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<VideoWatermarkProvider>(
      title: 'Video Watermark',
      infoIcon: Icons.branding_watermark_rounded,
      infoText: 'Overlay a logo or PNG watermark onto your video.',
      progressMessage: 'Applying watermark...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          enabled: !pr.isBusy,
          onPick: pr.pickVideo,
        ),
        const SizedBox(height: 12),
        ImagePickSection(
          path: pr.watermarkPath,
          label: 'Select watermark image (PNG/JPG)',
          changeLabel: 'Change Watermark',
          enabled: !pr.isBusy,
          onPick: pr.pickWatermark,
        ),
        const SizedBox(height: 20),
        ChoiceSection<VideoWatermarkCorner>(
          title: 'Position',
          values: VideoWatermarkCorner.values,
          selected: pr.corner,
          labelOf: (c) => c.label,
          onSelected: pr.setCorner,
        ),
        const SizedBox(height: 16),
        SliderSection(
          title: 'Opacity',
          valueLabel: '${(pr.opacity * 100).round()}%',
          value: pr.opacity,
          min: 0.2,
          max: 1.0,
          divisions: 8,
          onChanged: pr.setOpacity,
        ),
        if (pr.duration > 0) ...[
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show only during timestamp range'),
            value: pr.useTimeRange,
            onChanged: pr.isBusy ? null : pr.setUseTimeRange,
          ),
          if (pr.useTimeRange) ...[
            Text(
              'Visible: ${pr.start.toStringAsFixed(1)}s – ${pr.end.toStringAsFixed(1)}s',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            RangeSlider(
              values: RangeValues(pr.start, pr.end),
              min: 0,
              max: pr.duration,
              onChanged: pr.isBusy ? null : pr.setTimeRange,
            ),
          ],
        ],
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Apply Watermark',
          icon: Icons.branding_watermark_rounded,
          enabled: pr.hasInput && pr.watermarkPath != null && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Watermark added!',
            filePath: pr.outputPath!,
            onSave: pr.saveToGallery,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}

class VideoThumbnailScreen extends StatefulWidget {
  const VideoThumbnailScreen({super.key});

  @override
  State<VideoThumbnailScreen> createState() => _VideoThumbnailScreenState();
}

class _VideoThumbnailScreenState extends State<VideoThumbnailScreen> {
  final _textCtrl = TextEditingController();

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<VideoThumbnailProvider>(
      title: 'Video Thumbnail Maker',
      infoIcon: Icons.photo_size_select_actual_rounded,
      infoText: 'Pick a frame from your video and add an optional title banner.',
      progressMessage: 'Creating thumbnail...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          enabled: !pr.isBusy,
          onPick: pr.pickVideo,
        ),
        if (pr.duration > 0 && pr.inputPath != null) ...[
          const SizedBox(height: 16),
          VideoScrubPreview(
            filePath: pr.inputPath!,
            positionSecs: pr.position,
            overlay: pr.titleText.trim().isEmpty
                ? null
                : Align(
                    alignment: Alignment.bottomLeft,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(14, 24, 14, 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.82),
                          ],
                        ),
                      ),
                      child: Text(
                        pr.titleText.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          SliderSection(
            title: 'Timestamp',
            valueLabel: '${pr.position.toStringAsFixed(1)}s',
            value: pr.position,
            min: 0,
            max: pr.duration,
            onChanged: pr.setPosition,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _textCtrl,
            onChanged: pr.setTitleText,
            decoration: const InputDecoration(
              labelText: 'Thumbnail title (optional)',
              hintText: 'e.g. Top 5 Editing Tips',
              border: OutlineInputBorder(),
            ),
          ),
        ],
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Create Thumbnail',
          icon: Icons.photo_size_select_actual_rounded,
          enabled: pr.hasInput && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Thumbnail ready!',
            filePath: pr.outputPath!,
            kind: ResultKind.image,
            onSave: pr.saveToGallery,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}

class AddSubtitlesScreen extends StatelessWidget {
  const AddSubtitlesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<AddSubtitlesProvider>(
      title: 'Add Subtitles',
      infoIcon: Icons.subtitles_rounded,
      infoText: 'Burn an .srt, .vtt, or .ass subtitle file into your video.',
      progressMessage: 'Burning subtitles...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          enabled: !pr.isBusy,
          onPick: pr.pickVideo,
        ),
        const SizedBox(height: 12),
        FilePickSection(
          path: pr.subtitlePath,
          label: 'Select subtitle file (.srt, .vtt, .ass)',
          changeLabel: 'Change Subtitle',
          icon: Icons.subtitles_rounded,
          enabled: !pr.isBusy,
          onPick: pr.pickSubtitle,
        ),
        if (pr.subtitlePath != null) ...[
          const SizedBox(height: 8),
          Text(
            'Subtitle: ${p.basename(pr.subtitlePath!)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Burn Subtitles',
          icon: Icons.subtitles_rounded,
          enabled: pr.hasInput && pr.subtitlePath != null && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Subtitles added!',
            filePath: pr.outputPath!,
            onSave: pr.saveToGallery,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}

class VideoBlurScreen extends StatelessWidget {
  const VideoBlurScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<VideoBlurProvider>(
      title: 'Video Blur',
      infoIcon: Icons.blur_on_rounded,
      infoText: 'Apply a smooth blur effect across your video.',
      progressMessage: 'Blurring video...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          enabled: !pr.isBusy,
          onPick: pr.pickVideo,
        ),
        if (pr.inputPath != null) ...[
          const SizedBox(height: 16),
          VideoScrubPreview(
            filePath: pr.inputPath!,
            blurSigma: pr.strength.toDouble(),
          ),
        ],
        const SizedBox(height: 20),
        SliderSection(
          title: 'Blur strength',
          valueLabel: '${pr.strength}',
          value: pr.strength.toDouble(),
          min: 2,
          max: 24,
          divisions: 11,
          onChanged: (v) => pr.setStrength(v.round()),
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Apply Blur',
          icon: Icons.blur_on_rounded,
          enabled: pr.hasInput && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Video blurred!',
            filePath: pr.outputPath!,
            onSave: pr.saveToGallery,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}

class VideoResolutionScreen extends StatelessWidget {
  const VideoResolutionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<VideoResolutionProvider>(
      title: 'Video Resolution',
      infoIcon: Icons.hd_rounded,
      infoText: 'Scale your video to 1080p, 720p, 480p, or 360p.',
      progressMessage: 'Resizing video...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          enabled: !pr.isBusy,
          onPick: pr.pickVideo,
        ),
        const SizedBox(height: 20),
        ChoiceSection<VideoResolutionPreset>(
          title: 'Target resolution',
          values: VideoResolutionPreset.values,
          selected: pr.preset,
          labelOf: (v) => v.label,
          onSelected: pr.setPreset,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Change Resolution',
          icon: Icons.hd_rounded,
          enabled: pr.hasInput && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Resolution updated!',
            filePath: pr.outputPath!,
            onSave: pr.saveToGallery,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}
