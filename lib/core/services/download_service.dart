import 'dart:io';

/// A problem with a link or a download, with a message fit for the user.
class DownloadException implements Exception {
  final String message;
  const DownloadException(this.message);

  @override
  String toString() => message;
}

/// An open connection to a media file that is ready to be saved.
class MediaDownload {
  final HttpClientResponse response;

  /// File extension without the dot, for example `mp4`.
  final String extension;

  const MediaDownload(this.response, this.extension);
}

/// Downloads video, audio and picture files from direct links.
class DownloadService {
  DownloadService._();

  static const _types = {
    'video/mp4': 'mp4',
    'video/quicktime': 'mov',
    'video/webm': 'webm',
    'video/x-matroska': 'mkv',
    'video/x-msvideo': 'avi',
    'audio/mpeg': 'mp3',
    'audio/mp4': 'm4a',
    'audio/x-m4a': 'm4a',
    'audio/wav': 'wav',
    'audio/x-wav': 'wav',
    'image/jpeg': 'jpg',
    'image/png': 'png',
    'image/gif': 'gif',
    'image/webp': 'webp',
  };

  static const videoExtensions = {'mp4', 'mov', 'webm', 'mkv', 'avi'};
  static const audioExtensions = {'mp3', 'm4a', 'wav'};

  static const _notMedia =
      'This link is not a video, audio or picture file. Use a direct link '
      'to the file itself, not to a web page.';

  /// Turns typed or pasted text into a web address, or null if it is not one.
  static Uri? parseLink(String text) {
    final uri = Uri.tryParse(text.trim());
    if (uri == null || uri.host.isEmpty) return null;
    return uri.scheme == 'http' || uri.scheme == 'https' ? uri : null;
  }

  /// Picks the file extension from what the server says the file is, falling
  /// back to the link's own ending for servers that send a generic type.
  static String? extensionFor(String? mimeType, Uri uri) {
    final mime = (mimeType ?? '').toLowerCase();
    final known = _types[mime];
    if (known != null) return known;
    // A web page is never the file, whatever its address ends with.
    if (mime.startsWith('text/')) return null;
    final last = uri.pathSegments.isEmpty ? '' : uri.pathSegments.last;
    final ext = last.contains('.') ? last.split('.').last.toLowerCase() : '';
    return _types.containsValue(ext) ? ext : null;
  }

  /// Connects to [uri] and checks that it really is a media file.
  static Future<MediaDownload> open(HttpClient client, Uri uri) async {
    final request = await client.getUrl(uri);
    final response = await request.close().timeout(const Duration(seconds: 30));
    if (response.statusCode != HttpStatus.ok) {
      throw DownloadException(
        'The server refused the link (error ${response.statusCode}).',
      );
    }
    var finalUri = uri;
    for (final redirect in response.redirects) {
      finalUri = finalUri.resolveUri(redirect.location);
    }
    final extension = extensionFor(
      response.headers.contentType?.mimeType,
      finalUri,
    );
    if (extension == null) throw const DownloadException(_notMedia);
    return MediaDownload(response, extension);
  }

  /// Writes the file to [path]. Returns false if [isCancelled] became true.
  static Future<bool> save(
    HttpClientResponse response,
    String path, {
    required bool Function() isCancelled,
    required void Function(double) onProgress,
  }) async {
    final total = response.contentLength;
    var received = 0;
    final sink = File(path).openWrite();
    try {
      await for (final chunk in response.timeout(const Duration(seconds: 30))) {
        if (isCancelled()) return false;
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) onProgress((received / total).clamp(0.0, 1.0));
      }
    } finally {
      await sink.close();
    }
    if (received == 0 || (total > 0 && received < total)) {
      throw const DownloadException('The download stopped before it finished.');
    }
    return true;
  }
}
