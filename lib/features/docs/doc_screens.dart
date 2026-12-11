import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../providers/doc_providers.dart';
import '../../widgets/tool_widgets.dart';

class ExamPhotoScreen extends StatelessWidget {
  const ExamPhotoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<ExamPhotoProvider>(
      title: 'Exam Photo Maker',
      infoIcon: Icons.portrait_rounded,
      infoText:
          'Resize and compress photos to official SSC, UPSC, NEET, or GATE specs.',
      progressMessage: 'Preparing exam photo...',
      children: (context, pr) => [
        ImagePickSection(
          path: pr.inputPath,
          label: 'Select a portrait photo',
          changeLabel: 'Change Photo',
          enabled: !pr.isBusy,
          onPick: pr.pickImage,
        ),
        const SizedBox(height: 20),
        ChoiceSection<ExamPhotoPreset>(
          title: 'Exam preset',
          values: ExamPhotoPreset.values,
          selected: pr.preset,
          labelOf: (v) => v.label,
          onSelected: pr.setPreset,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Generate Exam Photo',
          icon: Icons.portrait_rounded,
          enabled: pr.isReady && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Exam photo ready!',
            detail: 'Size: ${pr.outputSizeText}',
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

class SignatureResizerScreen extends StatelessWidget {
  const SignatureResizerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<SignatureResizerProvider>(
      title: 'Signature Resizer',
      infoIcon: Icons.gesture_rounded,
      infoText:
          'Clean up ink contrast and resize signatures to portal KB limits.',
      progressMessage: 'Resizing signature...',
      children: (context, pr) => [
        ImagePickSection(
          path: pr.inputPath,
          label: 'Select signature photo',
          changeLabel: 'Change Signature',
          enabled: !pr.isBusy,
          onPick: pr.pickImage,
        ),
        const SizedBox(height: 20),
        ChoiceSection<SignaturePreset>(
          title: 'Signature preset',
          values: SignaturePreset.values,
          selected: pr.preset,
          labelOf: (v) => v.label,
          onSelected: pr.setPreset,
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Enhance ink contrast (B&W cleanup)'),
          value: pr.enhanceInk,
          onChanged: pr.isBusy ? null : pr.setEnhanceInk,
        ),
        const SizedBox(height: 16),
        ProcessButton(
          label: 'Resize Signature',
          icon: Icons.gesture_rounded,
          enabled: pr.isReady && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Signature ready!',
            detail: 'Size: ${pr.outputSizeText}',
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

class PhotoSignatureCombinerScreen extends StatelessWidget {
  const PhotoSignatureCombinerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<PhotoSignatureCombinerProvider>(
      title: 'Photo & Signature',
      infoIcon: Icons.assignment_ind_rounded,
      infoText:
          'Combine your passport photo and signature into a single image.',
      progressMessage: 'Combining...',
      children: (context, pr) => [
        ImagePickSection(
          path: pr.photoPath,
          label: 'Select photo',
          changeLabel: 'Change Photo',
          enabled: !pr.isBusy,
          onPick: pr.pickPhoto,
        ),
        const SizedBox(height: 12),
        ImagePickSection(
          path: pr.signaturePath,
          label: 'Select signature',
          changeLabel: 'Change Signature',
          enabled: !pr.isBusy,
          onPick: pr.pickSignature,
        ),
        const SizedBox(height: 16),
        ChoiceSection<bool>(
          title: 'Layout',
          values: const [true, false],
          selected: pr.vertical,
          labelOf: (v) => v ? 'Photo above signature' : 'Side by side',
          onSelected: pr.setVertical,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Combine',
          icon: Icons.assignment_ind_rounded,
          enabled:
              pr.photoPath != null && pr.signaturePath != null && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Combined image ready!',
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

class ExactSizePdfScreen extends StatelessWidget {
  const ExactSizePdfScreen({super.key});

  static const _kbTargets = [100, 200, 300, 500, 1024];

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<ExactSizePdfProvider>(
      title: 'Exact Size PDF',
      infoIcon: Icons.picture_as_pdf_rounded,
      infoText: 'Convert images into a PDF compressed under a strict KB limit.',
      progressMessage: 'Building compressed PDF...',
      children: (context, pr) => [
        FilledButton.tonalIcon(
          onPressed: pr.isBusy ? null : pr.addImages,
          icon: const Icon(Icons.add_photo_alternate_rounded),
          label: const Text('Add Document Images'),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < pr.imagePaths.length; i++)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(
                p.basename(pr.imagePaths[i]),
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
        ChoiceSection<int>(
          title: 'Maximum PDF size',
          values: _kbTargets,
          selected: pr.targetKb,
          labelOf: (kb) => kb >= 1024 ? '1 MB' : '$kb KB',
          onSelected: pr.setTargetKb,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Create Exact PDF',
          icon: Icons.picture_as_pdf_rounded,
          enabled: pr.imagePaths.isNotEmpty && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'PDF ready!',
            detail: 'Final size: ${pr.resultSize}',
            filePath: pr.outputPath!,
            kind: ResultKind.document,
            onSaveToDevice: pr.saveToDevice,
            onShare: pr.share,
            onEdit: pr.clearAll,
          ),
        ],
      ],
    );
  }
}

class DocumentRedactionScreen extends StatefulWidget {
  const DocumentRedactionScreen({super.key});

  @override
  State<DocumentRedactionScreen> createState() =>
      _DocumentRedactionScreenState();
}

class _DocumentRedactionScreenState extends State<DocumentRedactionScreen> {
  Offset? _dragStart;
  Offset? _dragCurrent;

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<DocumentRedactionProvider>(
      title: 'Document Redaction',
      infoIcon: Icons.visibility_off_rounded,
      infoText: 'Drag over sensitive areas to permanently black them out.',
      progressMessage: 'Burning redactions...',
      children: (context, pr) => [
        ImagePickSection(
          path: pr.inputPath,
          label: 'Select a document image',
          changeLabel: 'Change Document',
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
              final w = math.min(constraints.maxWidth, 420.0 * ratio);
              final h = w / ratio;
              Offset at(Offset local) => Offset(
                (local.dx / w).clamp(0.0, 1.0),
                (local.dy / h).clamp(0.0, 1.0),
              );
              final box = RawGestureDetector(
                // Claims the finger at once, so dragging draws a box instead
                // of scrolling the page.
                gestures: {
                  _DrawRecognizer:
                      GestureRecognizerFactoryWithHandlers<_DrawRecognizer>(
                        _DrawRecognizer.new,
                        (r) => r
                          ..onStart = (d) {
                            setState(() {
                              _dragStart = at(d.localPosition);
                              _dragCurrent = _dragStart;
                            });
                          }
                          ..onUpdate = (d) {
                            setState(() => _dragCurrent = at(d.localPosition));
                          }
                          ..onEnd = (_) {
                            if (_dragStart != null && _dragCurrent != null) {
                              pr.addNormalizedBox(
                                Rect.fromPoints(_dragStart!, _dragCurrent!),
                              );
                            }
                            setState(() {
                              _dragStart = null;
                              _dragCurrent = null;
                            });
                          },
                      ),
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: w,
                    height: h,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(File(pr.inputPath!), fit: BoxFit.fill),
                        CustomPaint(
                          painter: _RedactionPainter(
                            boxes: pr.boxes,
                            active: _dragStart != null && _dragCurrent != null
                                ? Rect.fromPoints(_dragStart!, _dragCurrent!)
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
              return Center(child: box);
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              TextButton.icon(
                onPressed: pr.boxes.isEmpty || pr.isBusy ? null : pr.undoLast,
                icon: const Icon(Icons.undo_rounded),
                label: const Text('Undo box'),
              ),
              TextButton.icon(
                onPressed: pr.boxes.isEmpty || pr.isBusy ? null : pr.clearBoxes,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Clear all'),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        ProcessButton(
          label: 'Apply Redaction (${pr.boxes.length})',
          icon: Icons.visibility_off_rounded,
          enabled: pr.isReady && pr.boxes.isNotEmpty && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Document redacted!',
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

/// A drag recogniser that wins over the surrounding scroll view.
class _DrawRecognizer extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _RedactionPainter extends CustomPainter {
  final List<Rect> boxes;
  final Rect? active;
  _RedactionPainter({required this.boxes, this.active});

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = Colors.black;
    for (final b in boxes) {
      canvas.drawRect(
        Rect.fromLTRB(
          b.left * size.width,
          b.top * size.height,
          b.right * size.width,
          b.bottom * size.height,
        ),
        fill,
      );
    }
    if (active != null) {
      final a = active!;
      canvas.drawRect(
        Rect.fromLTRB(
          a.left * size.width,
          a.top * size.height,
          a.right * size.width,
          a.bottom * size.height,
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.65),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RedactionPainter oldDelegate) => true;
}

class IdCardCombinerScreen extends StatelessWidget {
  const IdCardCombinerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<IdCardCombinerProvider>(
      title: 'ID Card Front & Back',
      infoIcon: Icons.credit_card_rounded,
      infoText: 'Place front and back of an ID card onto one printable image.',
      progressMessage: 'Combining ID card...',
      children: (context, pr) => [
        ImagePickSection(
          path: pr.frontPath,
          label: 'Select front side',
          changeLabel: 'Change Front Side',
          enabled: !pr.isBusy,
          onPick: pr.pickFront,
        ),
        const SizedBox(height: 12),
        ImagePickSection(
          path: pr.backPath,
          label: 'Select back side',
          changeLabel: 'Change Back Side',
          enabled: !pr.isBusy,
          onPick: pr.pickBack,
        ),
        const SizedBox(height: 16),
        ChoiceSection<bool>(
          title: 'Layout',
          values: const [true, false],
          selected: pr.stacked,
          labelOf: (v) => v ? 'Top & bottom' : 'Side by side',
          onSelected: pr.setStacked,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Combine ID Card',
          icon: Icons.credit_card_rounded,
          enabled: pr.frontPath != null && pr.backPath != null && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'ID card sheet ready!',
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
