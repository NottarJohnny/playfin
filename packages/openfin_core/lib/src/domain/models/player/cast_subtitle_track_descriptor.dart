import 'package:meta/meta.dart';

/// Pure-Dart descriptor for an external subtitle track delivered to a Cast
/// receiver (typically WebVTT over HTTPS).
@immutable
final class CastSubtitleTrackDescriptor {
  /// Creates a [CastSubtitleTrackDescriptor].
  const CastSubtitleTrackDescriptor({
    required this.trackId,
    required this.streamIndex,
    required this.url,
    required this.title,
    this.languageCode,
    this.mimeType = 'text/vtt',
  });

  /// Numeric track identifier passed to the Cast receiver media track list.
  final int trackId;

  /// Corresponding Jellyfin media stream index for telemetry and switching.
  final int streamIndex;

  /// Authenticated HTTPS URL pointing to the external subtitle resource.
  final String url;

  /// Human-readable display label shown on the receiver/player.
  final String title;

  /// Optional ISO-639 language tag (for example `"en"` or `"fr"`).
  final String? languageCode;

  /// MIME type of the external subtitle track (defaults to `'text/vtt'`).
  final String mimeType;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CastSubtitleTrackDescriptor &&
        other.trackId == trackId &&
        other.streamIndex == streamIndex &&
        other.url == url &&
        other.title == title &&
        other.languageCode == languageCode &&
        other.mimeType == mimeType;
  }

  @override
  int get hashCode =>
      Object.hash(trackId, streamIndex, url, title, languageCode, mimeType);

  @override
  String toString() {
    return 'CastSubtitleTrackDescriptor('
        'trackId: $trackId, '
        'streamIndex: $streamIndex, '
        'title: $title, '
        'languageCode: $languageCode, '
        'mimeType: $mimeType'
        ')';
  }
}
