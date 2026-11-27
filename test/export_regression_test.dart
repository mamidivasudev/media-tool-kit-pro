import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:video_toolkit_pro/core/services/image_service.dart';
import 'package:video_toolkit_pro/providers/image/image_crop_provider.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_toolkit_pro/core/services/ffmpeg_service.dart';
import 'package:video_toolkit_pro/providers/base_provider.dart';
import 'package:video_toolkit_pro/providers/splitter_provider.dart';
import 'package:video_toolkit_pro/providers/trimmer_provider.dart';

class _SlowSelection extends BaseToolProvider {
  final ready = Completer<void>();
  String? loaded;

  @override
  Future<void> onInputChanged(String path) async {
    await ready.future;
    loaded = path;
  }
}

class _ShortVideo extends Fake implements FFmpegService {
  @override
  Future<double?> getVideoDuration(String inputPath) async => 0.08;

  @override
  Future<Directory> sessionDirectory() async => throw FileSystemException();
}

class _Trimmer extends TrimmerProvider {
  @override
  final ffmpeg = _ShortVideo();
}

class _CacheRoot extends PathProviderPlatform {
  final Directory root;
  _CacheRoot(this.root);
  @override
  Future<String?> getTemporaryPath() async => root.path;
}

class _CropRecorder extends Fake implements ImageService {
  String? source;
  ImageFormat? format;
  Rect? rectangle;

  @override
  Future<bool> crop({
    required String input,
    required String output,
    required ImageFormat target,
    required double left,
    required double top,
    required double width,
    required double height,
  }) async {
    source = input;
    format = target;
    rectangle = Rect.fromLTWH(left, top, width, height);
    await File(output).writeAsBytes([1]);
    return true;
  }
}

class _Crop extends ImageCropProvider {
  @override
  final _CropRecorder imageTools = _CropRecorder();
  @override
  final Uint8List workBytes = Uint8List(24);
  @override
  String get inputPath => 'original.png';
  @override
  bool get isReady => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('export files', () {
    late Directory root;
    late PathProviderPlatform previous;
    setUp(() async {
      root = await Directory.systemTemp.createTemp('vtpro_test_');
      previous = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _CacheRoot(root);
    });
    tearDown(() async {
      PathProviderPlatform.instance = previous;
      await root.delete(recursive: true);
    });

    test(
      'cleanup measures orphan filmstrips and preserves current results',
      () async {
        final ff = FFmpegService.instance;
        final result = File(
          await ff.createOutputPath(suffix: 'result', extension: 'mp4'),
        );
        await result.writeAsBytes([1, 2, 3]);
        for (final name in [
          'trim_strip_123',
          'vtpro_session_123/trim_strip_321',
        ]) {
          final old = await Directory(
            '${root.path}/$name',
          ).create(recursive: true);
          await File('${old.path}/frame.jpg').writeAsBytes([1, 2]);
        }
        expect(await ff.cacheSize(), 4);
        expect(await ff.clearCache(), 4);
        expect(await ff.cacheSize(), 0);
        expect(await result.readAsBytes(), [1, 2, 3]);
      },
    );

    test(
      'crop maps preview pixels to the original and requests PNG output',
      () async {
        final tool = _Crop();
        final header = ByteData.sublistView(tool.workBytes);
        header.setUint32(16, 2560);
        header.setUint32(20, 1280);
        await tool.processCrop(
          const Rect.fromLTWH(640, 0, 1280, 1280),
          tool.workBytes,
        );
        expect(tool.state, ProcessingState.done);
        expect(tool.imageTools.source, 'original.png');
        expect(tool.imageTools.format, ImageFormat.png);
        expect(tool.imageTools.rectangle, const Rect.fromLTWH(.25, 0, .5, 1));
      },
    );
  });

  test(
    'a second selection cannot mix input and metadata during loading',
    () async {
      final tool = _SlowSelection();
      final loading = tool.setInput('first');
      expect(tool.isBusy, isTrue);
      await tool.setInput('second');
      tool.ready.complete();
      await loading;
      expect(tool.inputPath, 'first');
      expect(tool.loaded, tool.inputPath);
      await tool.setInput('second');
      expect(tool.loaded, 'second');
    },
  );

  test('jobs keep errors and cancellation separate between steps', () async {
    final ff = FFmpegService.instance;
    final first = MediaJob();
    final second = MediaJob();
    await first.run(() async {
      ff.lastError = 'first';
      await second.run(() async {
        ff.lastError = 'second';
        await first.cancel();
        expect(ff.wasCancelled, isFalse);
        expect(ff.lastError, 'second');
      });
      expect(ff.wasCancelled, isTrue);
      expect(ff.lastError, 'first');
      expect(await ff.runCommand([]), isFalse);
    });
  });

  test('both timeline handles stay in bounds on an 80 ms clip', () async {
    final tool = _Trimmer();
    await tool.setInput('short');
    tool.nudgeStart(0.1);
    tool.nudgeEnd(-0.1);
    expect(tool.trimRange, const RangeValues(0, 0.08));
  });

  test('equal splitting uses half-second pieces and caps at ten', () {
    expect(SplitterProvider.supportedParts(0.9), 1);
    expect(SplitterProvider.supportedParts(3), 6);
    expect(SplitterProvider.supportedParts(5.5), 10);
  });
}
