import 'package:meta/meta.dart';

import '../../models/player/cast_subtitle_track_descriptor.dart';
import '../../results/result_action_type.dart';
import '../base/base_request.dart';

/// Request contract used to load a remote Jellyfin HTTPS media stream onto an
/// active Cast receiver (Chromecast or AirPlay).
@immutable
final class LoadCastMediaRequest extends BaseRequest {
  /// Creates a [LoadCastMediaRequest].
  const LoadCastMediaRequest({
    required this.mediaUrl,
    required this.contentType,
    required this.title,
    this.subtitle,
    this.artworkUrl,
    this.startPosition = Duration.zero,
    this.autoPlay = true,
    this.subtitleTracks = const <CastSubtitleTrackDescriptor>[],
    this.activeSubtitleTrackId,
    super.correlationId,
    super.serverId,
  }) : super(actionType: ResultActionType.command);

  /// Authenticated HTTPS media stream URL (Direct Play MP4 or HLS `.m3u8`).
  final String mediaUrl;

  /// MIME content type advertised to the receiver (for example `'video/mp4'`
  /// or `'application/x-mpegURL'`).
  final String contentType;

  /// Primary media title displayed on the receiver and ambient canvas.
  final String title;

  /// Optional secondary metadata label (for example `"S01E03 · Episode"`).
  final String? subtitle;

  /// Optional HTTPS poster or backdrop artwork URL for receiver overlays.
  final String? artworkUrl;

  /// Initial playback position to seek to on the receiver.
  final Duration startPosition;

  /// Whether playback should start immediately after the stream loads.
  final bool autoPlay;

  /// External WebVTT subtitle tracks available for receiver-side selection.
  final List<CastSubtitleTrackDescriptor> subtitleTracks;

  /// Optional initially active subtitle track identifier from [subtitleTracks].
  final int? activeSubtitleTrackId;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! LoadCastMediaRequest ||
        other.mediaUrl != mediaUrl ||
        other.contentType != contentType ||
        other.title != title ||
        other.subtitle != subtitle ||
        other.artworkUrl != artworkUrl ||
        other.startPosition != startPosition ||
        other.autoPlay != autoPlay ||
        other.activeSubtitleTrackId != activeSubtitleTrackId ||
        other.correlationId != correlationId ||
        other.serverId != serverId ||
        other.subtitleTracks.length != subtitleTracks.length) {
      return false;
    }
    for (var index = 0; index < subtitleTracks.length; index++) {
      if (other.subtitleTracks[index] != subtitleTracks[index]) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    mediaUrl,
    contentType,
    title,
    subtitle,
    artworkUrl,
    startPosition,
    autoPlay,
    Object.hashAll(subtitleTracks),
    activeSubtitleTrackId,
    correlationId,
    serverId,
  );

  @override
  String toString() {
    return 'LoadCastMediaRequest('
        'contentType: $contentType, '
        'title: $title, '
        'startPosition: $startPosition, '
        'autoPlay: $autoPlay, '
        'subtitleTracksCount: ${subtitleTracks.length}, '
        'activeSubtitleTrackId: $activeSubtitleTrackId'
        ')';
  }
}
