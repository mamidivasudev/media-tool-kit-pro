import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../core/services/download_service.dart';
import '../core/services/ffmpeg_service.dart';
import 'base_provider.dart';

/// Provider for the direct link downloader.
class DownloadProvider extends BaseToolProvider {
  HttpClient? _client;
  bool _connecting = false;

  /// True while the link is being checked, before the download starts.
  bool get connecting => _connecting;

  String get _extension =>
      p.extension(outputPath ?? '').replaceFirst('.', '').toLowerCase();
  bool get isVideo => DownloadService.videoExtensions.contains(_extension);
  bool get isAudio => DownloadService.audioExtensions.contains(_extension);

  Future<void> download(String link) async {
    if (isBusy || _connecting) return;
    await discardResult();

    final uri = DownloadService.parseLink(link);
    if (uri == null) {
      _fail('Paste a full link that starts with http:// or https://');
      return;
    }

    _connecting = true;
    notifyListeners();
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    _client = client;
    try {
      final media = await DownloadService.open(client, uri);
      _connecting = false;
      await runJob(
        suffix: 'download',
        extension: media.extension,
        failMessage: 'Download failed.',
        job: (out, onProgress) async {
          final job = Zone.current[MediaJob] as MediaJob;
          try {
            return await DownloadService.save(
              media.response,
              out,
              isCancelled: () => job.cancelled,
              onProgress: onProgress,
            );
          } catch (e) {
            // Cancelling closes the connection, which also lands here.
            if (!job.cancelled) ffmpeg.lastError = _explain(e);
            return false;
          }
        },
      );
    } catch (e) {
      _connecting = false;
      _fail(_explain(e));
    } finally {
      client.close(force: true);
    }
  }

  void _fail(String message) {
    reportError(message);
    notifyListeners();
  }

  String _explain(Object error) => switch (error) {
    DownloadException() => error.message,
    TimeoutException() => 'The server took too long to answer.',
    SocketException() => 'Could not connect. Check your internet and the link.',
    HandshakeException() => 'Could not make a secure connection to the site.',
    FileSystemException() => 'Could not save the file. Is the phone full?',
    _ => 'The link could not be downloaded.',
  };

  @override
  Future<void> cancel() async {
    await super.cancel();
    _client?.close(force: true);
  }

  @override
  Future<bool> saveToGallery() async {
    final path = outputPath;
    if (path == null) return false;
    return isVideo
        ? storage.saveVideoToGallery(path)
        : storage.saveImageToGallery(path);
  }
}
