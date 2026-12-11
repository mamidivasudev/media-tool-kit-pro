import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:video_toolkit_pro/core/services/download_service.dart';

void main() {
  test('only web links are accepted', () {
    expect(DownloadService.parseLink(' https://a.com/v.mp4 '), isNotNull);
    expect(DownloadService.parseLink('file:///etc/hosts'), isNull);
    expect(DownloadService.parseLink('hello'), isNull);
  });

  test('web pages are rejected even when the address looks like a file', () {
    final uri = Uri.parse('https://a.com/v.mp4');
    expect(DownloadService.extensionFor('text/html', uri), isNull);
    expect(DownloadService.extensionFor('application/octet-stream', uri), 'mp4');
    expect(DownloadService.extensionFor('video/quicktime', uri), 'mov');
  });

  test('downloads a file from a server and rejects a page', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) {
      final page = request.uri.path == '/page';
      request.response.headers.contentType = page
          ? ContentType.html
          : ContentType('video', 'mp4');
      request.response.add(List.filled(4096, 7));
      request.response.close();
    });
    final dir = await Directory.systemTemp.createTemp('download_test');
    final client = HttpClient();
    final base = 'http://127.0.0.1:${server.port}';
    try {
      final media = await DownloadService.open(client, Uri.parse('$base/clip'));
      expect(media.extension, 'mp4');
      final file = File('${dir.path}/clip.mp4');
      final ok = await DownloadService.save(
        media.response,
        file.path,
        isCancelled: () => false,
        onProgress: (_) {},
      );
      expect(ok, isTrue);
      expect(await file.length(), 4096);

      await expectLater(
        DownloadService.open(client, Uri.parse('$base/page')),
        throwsA(isA<DownloadException>()),
      );
    } finally {
      client.close(force: true);
      await server.close(force: true);
      await dir.delete(recursive: true);
    }
  });
}
