import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../providers/base_provider.dart';
import '../../providers/compressor_provider.dart';
import '../../providers/download_provider.dart';
import '../../providers/extract_mp3_provider.dart';
import '../../providers/trimmer_provider.dart';
import '../../widgets/tool_widgets.dart';
import '../compressor/compressor_screen.dart';
import '../extract_mp3/extract_mp3_screen.dart';
import '../trimmer/trimmer_screen.dart';

class DownloadScreen extends StatefulWidget {
  const DownloadScreen({super.key});

  @override
  State<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends State<DownloadScreen> {
  final _link = TextEditingController();

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text != null && text.isNotEmpty) _link.text = text;
  }

  /// Hands a copy of the download to another tool and opens it. A copy, so the
  /// tool keeps its file when the next download replaces this one.
  Future<void> _openIn(
    DownloadProvider download,
    BaseToolProvider tool,
    Widget screen,
  ) async {
    final source = download.outputPath;
    if (source == null || tool.isBusy) return;
    final navigator = Navigator.of(context);
    final copy = await download.ffmpeg.createOutputPath(
      suffix: 'from_link',
      extension: p.extension(source).replaceFirst('.', ''),
    );
    await File(source).copy(copy);
    await tool.setInput(copy);
    if (!mounted) return;
    navigator.push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<DownloadProvider>(
      title: 'Link Downloader',
      infoIcon: Icons.link_rounded,
      infoText:
          'Paste a direct link to a video, audio or picture file, such as one '
          'ending in .mp4. Links to web pages, including YouTube and Instagram '
          'posts, do not work. Needs internet.',
      progressMessage: 'Downloading...',
      children: (context, d) => [
        TextField(
          controller: _link,
          keyboardType: TextInputType.url,
          autocorrect: false,
          enabled: !d.connecting,
          decoration: InputDecoration(
            labelText: 'File link',
            hintText: 'https://example.com/video.mp4',
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              tooltip: 'Paste',
              icon: const Icon(Icons.content_paste_rounded),
              onPressed: _paste,
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: d.connecting ? null : () => d.download(_link.text),
          icon: const Icon(Icons.download_rounded),
          label: Text(d.connecting ? 'Checking link...' : 'Download'),
        ),
        if (d.state == ProcessingState.done && d.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Downloaded!',
            filePath: d.outputPath!,
            kind: d.isVideo
                ? ResultKind.video
                : d.isAudio
                ? ResultKind.audio
                : ResultKind.image,
            onSave: d.isAudio ? null : d.saveToGallery,
            onSaveToDevice: d.saveToDevice,
            onShare: d.share,
          ),
          if (d.isVideo) ...[
            const SizedBox(height: 8),
            Text(
              'Edit this video',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.content_cut_rounded),
                  label: const Text('Trim'),
                  onPressed: () => _openIn(
                    d,
                    context.read<TrimmerProvider>(),
                    const TrimmerScreen(),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.compress_rounded),
                  label: const Text('Compress'),
                  onPressed: () => _openIn(
                    d,
                    context.read<CompressorProvider>(),
                    const CompressorScreen(),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.music_note_rounded),
                  label: const Text('Extract audio'),
                  onPressed: () => _openIn(
                    d,
                    context.read<ExtractMp3Provider>(),
                    const ExtractMp3Screen(),
                  ),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}
