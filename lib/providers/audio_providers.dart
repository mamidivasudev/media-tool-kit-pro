import 'package:flutter/material.dart';

import 'base_provider.dart';

class AudioTrimmerProvider extends BaseToolProvider {
  double _duration = 0;
  double _start = 0;
  double _end = 0;

  double get duration => _duration;
  double get start => _start;
  double get end => _end;

  Future<void> pickAudio() async {
    if (isBusy) return;
    final path = await fileService.pickAudio();
    if (path == null) return;
    await setInput(path);
  }

  @override
  Future<void> onInputChanged(String path) async {
    final info = await ffmpeg.probe(path);
    _duration = info.durationSecs;
    _start = 0;
    _end = _duration;
  }

  void setRange(RangeValues values) {
    _start = values.start.clamp(0, _duration);
    _end = values.end.clamp(_start + 0.2, _duration);
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null || _end <= _start) return;
    await runJob(
      suffix: 'trimmed_audio',
      extension: 'mp3',
      failMessage: 'Could not trim audio.',
      job: (out, onProgress) => ffmpeg.trimAudio(
        inputPath: inputPath!,
        outputPath: out,
        startSecs: _start,
        endSecs: _end,
        onProgress: onProgress,
      ),
    );
  }

  @override
  void onReset() {
    _duration = 0;
    _start = 0;
    _end = 0;
  }
}

class AudioMergerProvider extends BaseToolProvider {
  final List<String> _audioPaths = [];
  List<String> get audioPaths => List.unmodifiable(_audioPaths);

  Future<void> addAudios() async {
    if (isBusy) return;
    final picked = await fileService.pickMultipleAudio();
    if (picked == null || picked.isEmpty) return;
    _audioPaths.addAll(picked);
    notifyListeners();
  }

  void removeAt(int index) {
    _audioPaths.removeAt(index);
    notifyListeners();
  }

  void clearAll() {
    _audioPaths.clear();
    reset();
  }

  Future<void> process() async {
    if (_audioPaths.length < 2) return;
    await runJob(
      suffix: 'merged_audio',
      extension: 'mp3',
      failMessage: 'Could not merge audio files.',
      job: (out, onProgress) => ffmpeg.mergeAudio(
        inputPaths: _audioPaths,
        outputPath: out,
        onProgress: onProgress,
      ),
    );
  }

  @override
  void onReset() {
    _audioPaths.clear();
  }
}

enum AudioBitratePreset {
  kbps64('64 kbps (Smallest)', 64),
  kbps96('96 kbps (Compact)', 96),
  kbps128('128 kbps (Standard)', 128),
  kbps192('192 kbps (High)', 192);

  final String label;
  final int kbps;
  const AudioBitratePreset(this.label, this.kbps);
}

class AudioCompressorProvider extends BaseToolProvider {
  AudioBitratePreset _preset = AudioBitratePreset.kbps96;
  AudioBitratePreset get preset => _preset;

  Future<void> pickAudio() async {
    if (isBusy) return;
    final path = await fileService.pickAudio();
    if (path == null) return;
    await setInput(path);
  }

  void setPreset(AudioBitratePreset p) {
    _preset = p;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'compressed_audio',
      extension: 'mp3',
      failMessage: 'Could not compress audio.',
      job: (out, onProgress) => ffmpeg.convertAudio(
        inputPath: inputPath!,
        outputPath: out,
        extension: 'mp3',
        bitrateKbps: _preset.kbps,
        onProgress: onProgress,
      ),
    );
  }
}

enum AudioConvertTarget {
  mp3('MP3', 'mp3'),
  m4a('M4A (AAC)', 'm4a'),
  wav('WAV', 'wav'),
  ogg('OGG', 'ogg');

  final String label;
  final String ext;
  const AudioConvertTarget(this.label, this.ext);
}

class AudioConverterProvider extends BaseToolProvider {
  AudioConvertTarget _target = AudioConvertTarget.mp3;
  AudioConvertTarget get target => _target;

  Future<void> pickAudio() async {
    if (isBusy) return;
    final path = await fileService.pickAudio();
    if (path == null) return;
    await setInput(path);
  }

  void setTarget(AudioConvertTarget t) {
    _target = t;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'converted_audio',
      extension: _target.ext,
      failMessage: 'Could not convert audio.',
      job: (out, onProgress) => ffmpeg.convertAudio(
        inputPath: inputPath!,
        outputPath: out,
        extension: _target.ext,
        onProgress: onProgress,
      ),
    );
  }
}

class RingtoneMakerProvider extends BaseToolProvider {
  double _duration = 0;
  double _start = 0;
  double _end = 0;
  bool _fade = true;

  double get duration => _duration;
  double get start => _start;
  double get end => _end;
  bool get fade => _fade;

  Future<void> pickAudio() async {
    if (isBusy) return;
    final path = await fileService.pickAudio();
    if (path == null) return;
    await setInput(path);
  }

  @override
  Future<void> onInputChanged(String path) async {
    final info = await ffmpeg.probe(path);
    _duration = info.durationSecs;
    _start = 0;
    _end = _duration.clamp(0, 30);
  }

  void setRange(RangeValues values) {
    _start = values.start.clamp(0, _duration);
    _end = values.end.clamp(_start + 0.5, _duration);
    notifyListeners();
  }

  void setFade(bool v) {
    _fade = v;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null || _end <= _start) return;
    await runJob(
      suffix: 'ringtone',
      extension: 'mp3',
      failMessage: 'Could not create ringtone.',
      job: (out, onProgress) => ffmpeg.trimAudio(
        inputPath: inputPath!,
        outputPath: out,
        startSecs: _start,
        endSecs: _end,
        fadeInSecs: _fade ? 1.0 : 0,
        fadeOutSecs: _fade ? 1.5 : 0,
        onProgress: onProgress,
      ),
    );
  }

  @override
  void onReset() {
    _duration = 0;
    _start = 0;
    _end = 0;
    _fade = true;
  }
}

class VolumeBoosterProvider extends BaseToolProvider {
  double _gain = 1.8;
  bool _normalize = true;

  double get gain => _gain;
  bool get normalize => _normalize;

  Future<void> pickAudio() async {
    if (isBusy) return;
    final path = await fileService.pickAudio();
    if (path == null) return;
    await setInput(path);
  }

  void setGain(double v) {
    _gain = v;
    notifyListeners();
  }

  void setNormalize(bool v) {
    _normalize = v;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    final filter = _normalize
        ? 'volume=${_gain.toStringAsFixed(2)},dynaudnorm'
        : 'volume=${_gain.toStringAsFixed(2)}';
    await runJob(
      suffix: 'boosted',
      extension: 'mp3',
      failMessage: 'Could not boost audio volume.',
      job: (out, onProgress) => ffmpeg.filterAudio(
        inputPath: inputPath!,
        outputPath: out,
        audioFilter: filter,
        onProgress: onProgress,
      ),
    );
  }
}

class AudioSpeedProvider extends BaseToolProvider {
  double _speed = 1.25;
  double get speed => _speed;

  Future<void> pickAudio() async {
    if (isBusy) return;
    final path = await fileService.pickAudio();
    if (path == null) return;
    await setInput(path);
  }

  void setSpeed(double v) {
    _speed = v;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'speed_audio',
      extension: 'mp3',
      failMessage: 'Could not change audio speed.',
      job: (out, onProgress) async {
        final info = await ffmpeg.probe(inputPath!);
        final expected = info.durationSecs > 0
            ? info.durationSecs / _speed
            : null;
        return ffmpeg.filterAudio(
          inputPath: inputPath!,
          outputPath: out,
          audioFilter: ffmpeg.buildAtempoChain(_speed),
          expectedSecs: expected,
          onProgress: onProgress,
        );
      },
    );
  }
}

class AudioReverseProvider extends BaseToolProvider {
  Future<void> pickAudio() async {
    if (isBusy) return;
    final path = await fileService.pickAudio();
    if (path == null) return;
    await setInput(path);
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'reversed_audio',
      extension: 'mp3',
      failMessage: 'Could not reverse audio.',
      job: (out, onProgress) => ffmpeg.filterAudio(
        inputPath: inputPath!,
        outputPath: out,
        audioFilter: 'areverse',
        onProgress: onProgress,
      ),
    );
  }
}

enum NoiseReductionLevel {
  light('Light', 'highpass=f=80,afftdn=nf=-20'),
  medium('Medium', 'highpass=f=100,afftdn=nf=-25'),
  strong('Strong', 'highpass=f=120,afftdn=nf=-32');

  final String label;
  final String filter;
  const NoiseReductionLevel(this.label, this.filter);
}

class NoiseRemoverProvider extends BaseToolProvider {
  NoiseReductionLevel _level = NoiseReductionLevel.medium;
  NoiseReductionLevel get level => _level;

  Future<void> pickAudio() async {
    if (isBusy) return;
    final path = await fileService.pickAudio();
    if (path == null) return;
    await setInput(path);
  }

  void setLevel(NoiseReductionLevel l) {
    _level = l;
    notifyListeners();
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'denoised',
      extension: 'mp3',
      failMessage: 'Could not reduce background noise.',
      job: (out, onProgress) => ffmpeg.filterAudio(
        inputPath: inputPath!,
        outputPath: out,
        audioFilter: _level.filter,
        onProgress: onProgress,
      ),
    );
  }
}

class VocalRemoverProvider extends BaseToolProvider {
  Future<void> pickAudio() async {
    if (isBusy) return;
    final path = await fileService.pickAudio();
    if (path == null) return;
    await setInput(path);
  }

  Future<void> process() async {
    if (inputPath == null) return;
    await runJob(
      suffix: 'instrumental',
      extension: 'mp3',
      failMessage: 'Could not process stereo channels.',
      job: (out, onProgress) => ffmpeg.filterAudio(
        inputPath: inputPath!,
        outputPath: out,
        audioFilter: 'pan=stereo|c0=c0-c1|c1=c1-c0',
        onProgress: onProgress,
      ),
    );
  }
}
