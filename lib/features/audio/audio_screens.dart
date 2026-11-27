import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../providers/audio_providers.dart';
import '../../widgets/media_scrub_preview.dart';
import '../../widgets/tool_widgets.dart';

class AudioTrimmerScreen extends StatelessWidget {
  const AudioTrimmerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<AudioTrimmerProvider>(
      title: 'Audio Trimmer',
      infoIcon: Icons.content_cut_rounded,
      infoText: 'Cut an audio file to your exact start and end timestamps.',
      progressMessage: 'Trimming audio...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          label: 'Select an audio file',
          changeLabel: 'Change Audio',
          icon: Icons.audiotrack_rounded,
          enabled: !pr.isBusy,
          onPick: pr.pickAudio,
        ),
        if (pr.duration > 0) ...[
          const SizedBox(height: 20),
          Text(
            'Range: ${pr.start.toStringAsFixed(1)}s – ${pr.end.toStringAsFixed(1)}s',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          RangeSlider(
            values: RangeValues(pr.start, pr.end),
            min: 0,
            max: pr.duration,
            onChanged: pr.isBusy ? null : pr.setRange,
          ),
          if (pr.inputPath != null) ...[
            const SizedBox(height: 8),
            AudioRangePreview(
              filePath: pr.inputPath!,
              startSecs: pr.start,
              endSecs: pr.end,
              label: 'Listen to selected clip',
            ),
          ],
        ],
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Trim Audio',
          icon: Icons.content_cut_rounded,
          enabled: pr.hasInput && pr.duration > 0 && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Audio trimmed!',
            filePath: pr.outputPath!,
            kind: ResultKind.audio,
            onSaveToDevice: pr.saveToDevice,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}

class AudioMergerScreen extends StatelessWidget {
  const AudioMergerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<AudioMergerProvider>(
      title: 'Audio Merger',
      infoIcon: Icons.queue_music_rounded,
      infoText: 'Join two or more audio tracks together in sequence.',
      progressMessage: 'Merging audio...',
      children: (context, pr) => [
        FilledButton.tonalIcon(
          onPressed: pr.isBusy ? null : pr.addAudios,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Audio Files'),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < pr.audioPaths.length; i++)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(
                p.basename(pr.audioPaths[i]),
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
        ProcessButton(
          label: 'Merge ${pr.audioPaths.length} Tracks',
          icon: Icons.queue_music_rounded,
          enabled: pr.audioPaths.length >= 2 && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Audio merged!',
            filePath: pr.outputPath!,
            kind: ResultKind.audio,
            onSaveToDevice: pr.saveToDevice,
            onShare: pr.share,
            onEdit: pr.clearAll,
          ),
        ],
      ],
    );
  }
}

class AudioCompressorScreen extends StatelessWidget {
  const AudioCompressorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<AudioCompressorProvider>(
      title: 'Audio Compressor',
      infoIcon: Icons.compress_rounded,
      infoText: 'Reduce audio file size by lowering bitrate.',
      progressMessage: 'Compressing audio...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          label: 'Select an audio file',
          changeLabel: 'Change Audio',
          icon: Icons.audiotrack_rounded,
          enabled: !pr.isBusy,
          onPick: pr.pickAudio,
        ),
        const SizedBox(height: 20),
        ChoiceSection<AudioBitratePreset>(
          title: 'Target bitrate',
          values: AudioBitratePreset.values,
          selected: pr.preset,
          labelOf: (b) => b.label,
          onSelected: pr.setPreset,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Compress Audio',
          icon: Icons.compress_rounded,
          enabled: pr.hasInput && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Audio compressed!',
            filePath: pr.outputPath!,
            kind: ResultKind.audio,
            onSaveToDevice: pr.saveToDevice,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}

class AudioConverterScreen extends StatelessWidget {
  const AudioConverterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<AudioConverterProvider>(
      title: 'Audio Converter',
      infoIcon: Icons.swap_horiz_rounded,
      infoText: 'Convert audio between MP3, M4A, WAV, and OGG formats.',
      progressMessage: 'Converting audio...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          label: 'Select an audio file',
          changeLabel: 'Change Audio',
          icon: Icons.audiotrack_rounded,
          enabled: !pr.isBusy,
          onPick: pr.pickAudio,
        ),
        const SizedBox(height: 20),
        ChoiceSection<AudioConvertTarget>(
          title: 'Output format',
          values: AudioConvertTarget.values,
          selected: pr.target,
          labelOf: (t) => t.label,
          onSelected: pr.setTarget,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Convert Audio',
          icon: Icons.swap_horiz_rounded,
          enabled: pr.hasInput && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Audio converted!',
            filePath: pr.outputPath!,
            kind: ResultKind.audio,
            onSaveToDevice: pr.saveToDevice,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}

class RingtoneMakerScreen extends StatelessWidget {
  const RingtoneMakerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<RingtoneMakerProvider>(
      title: 'Ringtone Maker',
      infoIcon: Icons.notifications_active_rounded,
      infoText: 'Clip your favorite chorus with smooth fade-in and fade-out.',
      progressMessage: 'Creating ringtone...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          label: 'Select an audio track',
          changeLabel: 'Change Audio',
          icon: Icons.audiotrack_rounded,
          enabled: !pr.isBusy,
          onPick: pr.pickAudio,
        ),
        if (pr.duration > 0) ...[
          const SizedBox(height: 20),
          Text(
            'Clip: ${pr.start.toStringAsFixed(1)}s – ${pr.end.toStringAsFixed(1)}s '
            '(${(pr.end - pr.start).toStringAsFixed(1)}s)',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          RangeSlider(
            values: RangeValues(pr.start, pr.end),
            min: 0,
            max: pr.duration,
            onChanged: pr.isBusy ? null : pr.setRange,
          ),
          if (pr.inputPath != null) ...[
            const SizedBox(height: 8),
            AudioRangePreview(
              filePath: pr.inputPath!,
              startSecs: pr.start,
              endSecs: pr.end,
              label: 'Listen to ringtone clip',
            ),
            const SizedBox(height: 8),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Smooth fade-in & fade-out'),
            value: pr.fade,
            onChanged: pr.isBusy ? null : pr.setFade,
          ),
        ],
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Create Ringtone',
          icon: Icons.notifications_active_rounded,
          enabled: pr.hasInput && pr.duration > 0 && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Ringtone ready!',
            filePath: pr.outputPath!,
            kind: ResultKind.audio,
            onSaveToDevice: pr.saveToDevice,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}

class VolumeBoosterScreen extends StatelessWidget {
  const VolumeBoosterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<VolumeBoosterProvider>(
      title: 'Volume Booster',
      infoIcon: Icons.volume_up_rounded,
      infoText: 'Amplify quiet audio tracks with optional dynamic normalization.',
      progressMessage: 'Boosting volume...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          label: 'Select an audio file',
          changeLabel: 'Change Audio',
          icon: Icons.audiotrack_rounded,
          enabled: !pr.isBusy,
          onPick: pr.pickAudio,
        ),
        const SizedBox(height: 20),
        SliderSection(
          title: 'Gain multiplier',
          valueLabel: '${pr.gain.toStringAsFixed(1)}x',
          value: pr.gain,
          min: 0.5,
          max: 3.0,
          divisions: 10,
          onChanged: pr.setGain,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Normalize loudness'),
          value: pr.normalize,
          onChanged: pr.isBusy ? null : pr.setNormalize,
        ),
        const SizedBox(height: 16),
        ProcessButton(
          label: 'Boost Volume',
          icon: Icons.volume_up_rounded,
          enabled: pr.hasInput && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Volume boosted!',
            filePath: pr.outputPath!,
            kind: ResultKind.audio,
            onSaveToDevice: pr.saveToDevice,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}

class AudioSpeedScreen extends StatelessWidget {
  const AudioSpeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<AudioSpeedProvider>(
      title: 'Audio Speed Changer',
      infoIcon: Icons.speed_rounded,
      infoText: 'Slow down or speed up audio playback (0.5x to 2.0x).',
      progressMessage: 'Changing audio speed...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          label: 'Select an audio file',
          changeLabel: 'Change Audio',
          icon: Icons.audiotrack_rounded,
          enabled: !pr.isBusy,
          onPick: pr.pickAudio,
        ),
        const SizedBox(height: 20),
        SliderSection(
          title: 'Playback speed',
          valueLabel: '${pr.speed.toStringAsFixed(2)}x',
          value: pr.speed,
          min: 0.5,
          max: 2.0,
          divisions: 6,
          onChanged: pr.setSpeed,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Apply Speed',
          icon: Icons.speed_rounded,
          enabled: pr.hasInput && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Audio speed updated!',
            filePath: pr.outputPath!,
            kind: ResultKind.audio,
            onSaveToDevice: pr.saveToDevice,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}

class AudioReverseScreen extends StatelessWidget {
  const AudioReverseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<AudioReverseProvider>(
      title: 'Audio Reverse',
      infoIcon: Icons.replay_rounded,
      infoText: 'Play any audio track backwards.',
      progressMessage: 'Reversing audio...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          label: 'Select an audio file',
          changeLabel: 'Change Audio',
          icon: Icons.audiotrack_rounded,
          enabled: !pr.isBusy,
          onPick: pr.pickAudio,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Reverse Audio',
          icon: Icons.replay_rounded,
          enabled: pr.hasInput && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Audio reversed!',
            filePath: pr.outputPath!,
            kind: ResultKind.audio,
            onSaveToDevice: pr.saveToDevice,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}

class NoiseRemoverScreen extends StatelessWidget {
  const NoiseRemoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<NoiseRemoverProvider>(
      title: 'Noise Remover',
      infoIcon: Icons.graphic_eq_rounded,
      infoText: 'Reduce steady background hiss and low-frequency hum.',
      progressMessage: 'Cleaning audio...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          label: 'Select an audio file',
          changeLabel: 'Change Audio',
          icon: Icons.audiotrack_rounded,
          enabled: !pr.isBusy,
          onPick: pr.pickAudio,
        ),
        const SizedBox(height: 20),
        ChoiceSection<NoiseReductionLevel>(
          title: 'Reduction strength',
          values: NoiseReductionLevel.values,
          selected: pr.level,
          labelOf: (l) => l.label,
          onSelected: pr.setLevel,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Remove Noise',
          icon: Icons.graphic_eq_rounded,
          enabled: pr.hasInput && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Noise reduced!',
            filePath: pr.outputPath!,
            kind: ResultKind.audio,
            onSaveToDevice: pr.saveToDevice,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}

class VocalRemoverScreen extends StatelessWidget {
  const VocalRemoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold<VocalRemoverProvider>(
      title: 'Vocal Remover',
      infoIcon: Icons.mic_off_rounded,
      infoText: 'Suppress centered vocals using stereo phase cancellation.',
      progressMessage: 'Processing stereo channels...',
      children: (context, pr) => [
        FilePickSection(
          path: pr.inputPath,
          label: 'Select a stereo song',
          changeLabel: 'Change Audio',
          icon: Icons.audiotrack_rounded,
          enabled: !pr.isBusy,
          onPick: pr.pickAudio,
        ),
        const SizedBox(height: 20),
        ProcessButton(
          label: 'Create Instrumental',
          icon: Icons.mic_off_rounded,
          enabled: pr.hasInput && !pr.isBusy,
          onPressed: pr.process,
        ),
        if (pr.state == ProcessingState.done && pr.outputPath != null) ...[
          const SizedBox(height: 24),
          ResultPanel(
            title: 'Instrumental ready!',
            filePath: pr.outputPath!,
            kind: ResultKind.audio,
            onSaveToDevice: pr.saveToDevice,
            onShare: pr.share,
            onEdit: pr.discardResult,
          ),
        ],
      ],
    );
  }
}
