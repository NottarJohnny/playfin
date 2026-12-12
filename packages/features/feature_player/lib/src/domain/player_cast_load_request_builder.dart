import 'package:openfin_core/openfin_core.dart';

import '../l10n/player_title_formatter.dart';

/// Pure domain builder transforming an active [MediaPlaybackIntent] and
/// negotiated [JellyfinPlaybackSource] into a typed [LoadCastMediaRequest]
/// ready for `PlayerCastService.loadMedia`.
abstract final class PlayerCastLoadRequestBuilder {
  /// MIME type advertised for HLS transcoding playlists (`.m3u8`).
  static const String hlsContentType = 'application/x-mpegURL';

  /// MIME type advertised for Direct Play MP4/M4V containers.
  static const String mp4ContentType = 'video/mp4';

  /// MIME type advertised for Direct Play WebM containers.
  static const String webmContentType = 'video/webm';

  /// Builds a [LoadCastMediaRequest] with external WebVTT subtitle tracks and
  /// matched active subtitle track ID.
  static LoadCastMediaRequest build({
    required MediaPlaybackIntent intent,
    required JellyfinPlaybackSource source,
    required Duration startPosition,
    required bool autoPlay,
    String? artworkUrl,
    int? activeSubtitleStreamIndex,
  }) {
    final String formattedTitle = PlayerTitleFormatter.formatTitle(
      title: intent.title,
      isSeries: intent.isSeries,
      seasonNumber: intent.seasonNumber,
      episodeNumber: intent.episodeNumber,
    );

    final List<CastSubtitleTrackDescriptor> castSubtitleTracks =
        <CastSubtitleTrackDescriptor>[];
    int? matchedActiveTrackId;
    int nextTrackId = 1;

    for (final JellyfinMediaStreamTrack track in source.subtitleTracks) {
      final String? deliveryUrl = track.externalDeliveryUrl?.trim();
      if (deliveryUrl == null || deliveryUrl.isEmpty) {
        continue;
      }
      final String normalizedCodec = (track.codec ?? '').trim().toLowerCase();
      final bool isVttUrl = deliveryUrl.toLowerCase().contains('.vtt');
      final bool isTextVttCompatible =
          isVttUrl ||
          normalizedCodec == 'vtt' ||
          normalizedCodec == 'webvtt' ||
          track.isTextSubtitle;
      if (!isTextVttCompatible) {
        continue;
      }
      final int assignedTrackId = nextTrackId++;
      castSubtitleTracks.add(
        CastSubtitleTrackDescriptor(
          trackId: assignedTrackId,
          streamIndex: track.index,
          url: deliveryUrl,
          title: track.displayTitle.isNotEmpty
              ? track.displayTitle
              : '#${track.index}',
          languageCode: track.languageCode,
        ),
      );
      if (activeSubtitleStreamIndex != null &&
          track.index == activeSubtitleStreamIndex) {
        matchedActiveTrackId = assignedTrackId;
      }
    }

    return LoadCastMediaRequest(
      mediaUrl: source.resolvedStreamUrl,
      contentType: _resolveContentType(source),
      title: formattedTitle,
      artworkUrl: artworkUrl,
      startPosition: startPosition.isNegative ? Duration.zero : startPosition,
      autoPlay: autoPlay,
      subtitleTracks: castSubtitleTracks,
      activeSubtitleTrackId: matchedActiveTrackId,
    );
  }

  static String _resolveContentType(JellyfinPlaybackSource source) {
    final String normalizedUrl = source.resolvedStreamUrl.toLowerCase();
    if (source.resolvedPlayMethod == JellyfinPlaybackMethod.transcode ||
        normalizedUrl.contains('.m3u8')) {
      return hlsContentType;
    }
    final String normalizedContainer = (source.container ?? '')
        .trim()
        .toLowerCase();
    if (normalizedContainer.contains('webm')) {
      return webmContentType;
    }
    return mp4ContentType;
  }
}
