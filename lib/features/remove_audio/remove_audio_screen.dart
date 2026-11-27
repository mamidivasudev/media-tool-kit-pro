import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/remove_audio_provider.dart';
import '../../providers/merger_provider.dart';
import '../../widgets/video_thumbnail.dart';
import '../../widgets/progress_overlay.dart';
import '../../widgets/tool_widgets.dart' show ResultPanel, FavoriteActionButton;
import '../merger/merger_screen.dart' show InfoBanner, ErrorCard;

class RemoveAudioScreen extends StatelessWidget {
  const RemoveAudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Remove Audio'),
        actions: const [FavoriteActionButton(toolTitle: 'Remove Audio')],
      ),
      body: SafeArea(
        top: false,
        child: Consumer<RemoveAudioProvider>(
          builder: (context, provider, _) {
            return Stack(
              children: [
                _buildBody(context, provider),
                if (provider.state == ProcessingState.processing)
                  ProgressOverlay(
                    onCancel: provider.cancel,
                    progress: provider.progress,
                    message: 'Removing audio...',
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, RemoveAudioProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoBanner(
            icon: Icons.volume_off_rounded,
            text:
                'Select a video and create a silent version with all audio removed.',
          ),
          const SizedBox(height: 24),

          // Input file
          if (provider.inputPath != null) ...[
            Text(
              'Selected Video',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            VideoThumbnail(filePath: provider.inputPath!),
            const SizedBox(height: 16),
          ],

          OutlinedButton.icon(
            onPressed: provider.state != ProcessingState.processing
                ? () => context.read<RemoveAudioProvider>().pickVideo()
                : null,
            icon: const Icon(Icons.video_file_rounded),
            label: Text(provider.hasInput ? 'Change Video' : 'Select Video'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
            ),
          ),
          const SizedBox(height: 16),

          FilledButton.icon(
            onPressed:
                provider.hasInput &&
                    provider.state != ProcessingState.processing
                ? () => context.read<RemoveAudioProvider>().process()
                : null,
            icon: const Icon(Icons.volume_off_rounded),
            label: const Text('Remove Audio'),
          ),

          // Result
          if (provider.state == ProcessingState.done &&
              provider.outputPath != null) ...[
            const SizedBox(height: 24),
            ResultPanel(
              title: 'Muted video ready',
              filePath: provider.outputPath!,
              onSave: provider.saveToGallery,
              onShare: provider.share,
              onEdit: provider.discardResult,
            ),
          ],

          if (provider.state == ProcessingState.error) ...[
            const SizedBox(height: 16),
            ErrorCard(message: provider.errorMessage),
          ],
        ],
      ),
    );
  }
}
