import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../../providers/image/image_extra_providers.dart';
import '../../widgets/parts_result.dart';
import '../../widgets/tool_widgets.dart';

class ImageSketchScreen extends StatelessWidget {
  const ImageSketchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<ImageSketchProvider>(
      title: 'Image to Sketch',
      infoIcon: Icons.draw_rounded,
      infoText: 'Turn any photo into a pencil sketch drawing.',
      progressMessage: 'Creating sketch...',
      children: (context, pr) => [
        ImagePickSection(
          path: pr.inputPath,
          label: 'Select an image',
          changeLabel: 'Change Image',
          enabled: !pr.isBusy,
          onPick: pr.pickImage,
        ),
        const SizedBox(height: 20),
        SliderSection(
          title: 'Line softness',
          valueLabel: '${pr.sigma}',
          value: pr.sigma.toDouble(),
          min: 4,
          max: 24,
          divisions: 10,
          onChanged: (v) => pr.setSigma(v.round()),
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Convert to Sketch',
          icon: Icons.draw_rounded,
          enabled: pr.isReady && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Sketch ready!',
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

class ImageBlurScreen extends StatelessWidget {
  const ImageBlurScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<ImageBlurProvider>(
      title: 'Image Blur',
      infoIcon: Icons.blur_on_rounded,
      infoText: 'Apply a smooth Gaussian blur to any photo.',
      progressMessage: 'Blurring image...',
      children: (context, pr) => [
        ImagePickSection(
          path: pr.inputPath,
          label: 'Select an image',
          changeLabel: 'Change Image',
          enabled: !pr.isBusy,
          onPick: pr.pickImage,
        ),
        const SizedBox(height: 20),
        SliderSection(
          title: 'Blur radius',
          valueLabel: pr.sigma.round().toString(),
          value: pr.sigma,
          min: 2,
          max: 25,
          divisions: 23,
          onChanged: pr.setSigma,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Apply Blur',
          icon: Icons.blur_on_rounded,
          enabled: pr.isReady && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Image blurred!',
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

class ColourPickerScreen extends StatelessWidget {
  const ColourPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<ColourPickerProvider>(
      title: 'Colour Picker',
      infoIcon: Icons.colorize_rounded,
      infoText: 'Tap anywhere on an image to inspect and copy its Hex & RGB.',
      progressMessage: 'Loading image...',
      children: (context, pr) => [
        ImagePickSection(
          path: pr.inputPath,
          label: 'Select an image',
          changeLabel: 'Change Image',
          enabled: !pr.isBusy,
          onPick: pr.pickImage,
        ),
        if (pr.isReady && pr.inputPath != null) ...[
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final ratio = pr.imageWidth > 0 && pr.imageHeight > 0
                  ? pr.imageWidth / pr.imageHeight
                  : 1.0;
              // Shrink both sides together so the picture is never stretched.
              final w = math.min(constraints.maxWidth, 380.0 * ratio);
              final h = w / ratio;
              final picker = GestureDetector(
                onTapDown: (details) => pr.pickAt(
                  Offset(
                    details.localPosition.dx / w,
                    details.localPosition.dy / h,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: w,
                    height: h,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(File(pr.inputPath!), fit: BoxFit.fill),
                        if (pr.normalizedPos != null)
                          Positioned(
                            left: pr.normalizedPos!.dx * w - 12,
                            top: pr.normalizedPos!.dy * h - 12,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: pr.pickedColor ?? Colors.transparent,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black54,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
              return Center(child: picker);
            },
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: pr.pickedColor ?? Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              title: Text(
                pr.pickedColor == null
                    ? 'Tap image to pick colour'
                    : pr.hexCode,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(pr.rgbCode),
              trailing: pr.pickedColor == null
                  ? null
                  : IconButton(
                      tooltip: 'Copy Hex',
                      icon: const Icon(Icons.copy_rounded),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: pr.hexCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Copied ${pr.hexCode}')),
                        );
                      },
                    ),
            ),
          ),
        ],
      ],
    );
  }
}

class ImageStitchScreen extends StatelessWidget {
  const ImageStitchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<ImageStitchProvider>(
      title: 'Image Stitching',
      infoIcon: Icons.view_day_rounded,
      infoText:
          'Stitch screenshots or photos together vertically or horizontally.',
      progressMessage: 'Stitching images...',
      children: (context, pr) => [
        FilledButton.tonalIcon(
          onPressed: pr.isBusy ? null : pr.addImages,
          icon: const Icon(Icons.add_photo_alternate_rounded),
          label: const Text('Add Images'),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < pr.paths.length; i++)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(
                p.basename(pr.paths[i]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: pr.isBusy ? null : () => pr.removeAt(i),
              ),
            ),
          ),
        const SizedBox(height: 16),
        ChoiceSection<StitchDirection>(
          title: 'Direction',
          values: StitchDirection.values,
          selected: pr.direction,
          labelOf: (d) => d.label,
          onSelected: pr.setDirection,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Stitch ${pr.paths.length} Images',
          icon: Icons.view_day_rounded,
          enabled: pr.paths.length >= 2 && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Stitched image ready!',
            filePath: pr.outputPath!,
            kind: ResultKind.image,
            onSave: pr.saveToGallery,
            onShare: pr.share,
            onEdit: pr.clearAll,
          ),
        ],
      ],
    );
  }
}

class BulkImageScreen extends StatelessWidget {
  const BulkImageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<BulkImageProvider>(
      title: 'Bulk Image Processing',
      infoIcon: Icons.dynamic_feed_rounded,
      infoText: 'Compress or convert multiple images in one batch.',
      progressMessage: 'Processing batch...',
      children: (context, pr) => [
        FilledButton.tonalIcon(
          onPressed: pr.isBusy ? null : pr.addImages,
          icon: const Icon(Icons.add_photo_alternate_rounded),
          label: Text(
            pr.paths.isEmpty
                ? 'Select Images'
                : 'Add More (${pr.paths.length} selected)',
          ),
        ),
        const SizedBox(height: 16),
        ChoiceSection<BulkImageAction>(
          title: 'Batch action',
          values: BulkImageAction.values,
          selected: pr.action,
          labelOf: (a) => a.label,
          onSelected: pr.setAction,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Process ${pr.paths.length} Images',
          icon: Icons.dynamic_feed_rounded,
          enabled: pr.paths.isNotEmpty && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.partPaths.isNotEmpty) ...[
          const SizedBox(height: 24),
          PartsResult(
            title: '${pr.partPaths.length} images processed!',
            partLabel: 'Image',
            paths: pr.partPaths,
            onSaveAll: pr.saveAllToGallery,
            onShareAll: pr.share,
            onEdit: pr.clearAll,
            onSharePart: pr.sharePart,
          ),
        ],
      ],
    );
  }
}

class ImageBase64Screen extends StatelessWidget {
  const ImageBase64Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<ImageBase64Provider>(
      title: 'Image to Base64',
      infoIcon: Icons.code_rounded,
      infoText: 'Encode an image to Base64 / Data URI for web or APIs.',
      progressMessage: 'Encoding Base64...',
      children: (context, pr) => [
        ImagePickSection(
          path: pr.inputPath,
          label: 'Select an image',
          changeLabel: 'Change Image',
          enabled: !pr.isBusy,
          onPick: pr.pickImage,
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Include data:image/...;base64, prefix'),
          value: pr.includeDataUri,
          onChanged: pr.isBusy ? null : pr.setIncludeDataUri,
        ),
        const SizedBox(height: 16),
        ProcessButton(
          label: 'Encode to Base64',
          icon: Icons.code_rounded,
          enabled: pr.isReady && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Encoded (${pr.encoded.length} chars)',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pr.encoded.length > 180
                        ? '${pr.encoded.substring(0, 180)}...'
                        : pr.encoded,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: pr.encoded));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Base64 copied!')),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('Copy Base64'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ResultPanel(
            title: 'Base64 text saved!',
            filePath: pr.outputPath!,
            kind: ResultKind.document,
            onSaveToDevice: pr.saveToDevice,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}
