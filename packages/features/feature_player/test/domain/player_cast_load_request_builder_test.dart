import 'package:feature_player/src/domain/player_cast_load_request_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openfin_core/openfin_core.dart';

void main() {
  group('PlayerCastLoadRequestBuilderTest', () {
    const MediaPlaybackIntent movieIntent = MediaPlaybackIntent(
      itemId: 'movie-1',
      title: 'Interstellar',
      isSeries: false,
    );

    // Context: A Direct Play MP4 JellyfinPlaybackSource contains an external WebVTT subtitle, an external image-based PGS subtitle, and an embedded subtitle without an externalDeliveryUrl.
    // Expected result: Filters to only external WebVTT/text-compatible subtitles, assigns sequential trackIds, matches activeSubtitleTrackId, and resolves contentType to video/mp4.
    test('build_filtersExternalWebVttSubtitlesAndResolvesContentType', () {
      final JellyfinPlaybackSource mp4Source = JellyfinPlaybackSource(
        mediaSourceId: 'src-mp4',
        name: '1080p MP4',
        container: 'mp4',
        resolvedPlayMethod: JellyfinPlaybackMethod.directPlay,
        resolvedStreamUrl:
            'https://media.example.com/Videos/movie-1/stream.mp4?static=true',
        directPlayUrl:
            'https://media.example.com/Videos/movie-1/stream.mp4?static=true',
        supportsDirectPlay: true,
        supportsDirectStream: true,
        supportsTranscoding: true,
        subtitleTracks: const <JellyfinMediaStreamTrack>[
          JellyfinMediaStreamTrack(
            index: 2,
            isAudio: false,
            isSubtitle: true,
            displayTitle: 'Embedded SRT',
            languageCode: 'en',
            codec: 'subrip',
            isTextSubtitle: true,
          ),
          JellyfinMediaStreamTrack(
            index: 3,
            isAudio: false,
            isSubtitle: true,
            displayTitle: 'English VTT',
            languageCode: 'en',
            codec: 'vtt',
            isTextSubtitle: true,
            isExternal: true,
            externalDeliveryUrl:
                'https://media.example.com/Videos/movie-1/src-mp4/Subtitles/3/0/Stream.vtt',
          ),
          JellyfinMediaStreamTrack(
            index: 4,
            isAudio: false,
            isSubtitle: true,
            displayTitle: 'French PGS',
            languageCode: 'fr',
            codec: 'pgssub',
            isExternal: true,
            externalDeliveryUrl:
                'https://media.example.com/Videos/movie-1/src-mp4/Subtitles/4/0/Stream.sup',
          ),
          JellyfinMediaStreamTrack(
            index: 5,
            isAudio: false,
            isSubtitle: true,
            displayTitle: 'French VTT',
            languageCode: 'fr',
            codec: 'webvtt',
            isTextSubtitle: true,
            isExternal: true,
            externalDeliveryUrl:
                'https://media.example.com/Videos/movie-1/src-mp4/Subtitles/5/0/Stream.vtt',
          ),
        ],
      );

      final LoadCastMediaRequest request = PlayerCastLoadRequestBuilder.build(
        intent: movieIntent,
        source: mp4Source,
        startPosition: const Duration(minutes: 4, seconds: 15),
        autoPlay: true,
        artworkUrl: 'https://media.example.com/Items/movie-1/Images/Backdrop',
        activeSubtitleStreamIndex: 5,
      );

      expect(request.mediaUrl, mp4Source.resolvedStreamUrl);
      expect(request.contentType, PlayerCastLoadRequestBuilder.mp4ContentType);
      expect(request.title, 'Interstellar');
      expect(
        request.artworkUrl,
        'https://media.example.com/Items/movie-1/Images/Backdrop',
      );
      expect(request.startPosition, const Duration(minutes: 4, seconds: 15));
      expect(request.autoPlay, isTrue);
      expect(request.subtitleTracks, hasLength(2));
      expect(request.subtitleTracks[0].trackId, 1);
      expect(request.subtitleTracks[0].streamIndex, 3);
      expect(request.subtitleTracks[0].title, 'English VTT');
      expect(request.subtitleTracks[1].trackId, 2);
      expect(request.subtitleTracks[1].streamIndex, 5);
      expect(request.subtitleTracks[1].title, 'French VTT');
      expect(request.activeSubtitleTrackId, 2);
    });

    // Context: A transcoded HLS JellyfinPlaybackSource (.m3u8) is passed to PlayerCastLoadRequestBuilder.build.
    // Expected result: Resolves contentType to application/x-mpegURL and clamps negative start positions to Duration.zero.
    test('build_hlsTranscodeSource_setsMpegUrlContentType', () {
      final JellyfinPlaybackSource hlsSource = JellyfinPlaybackSource(
        mediaSourceId: 'src-hls',
        name: 'HLS Transcode',
        container: 'ts',
        resolvedPlayMethod: JellyfinPlaybackMethod.transcode,
        resolvedStreamUrl:
            'https://media.example.com/videos/movie-1/master.m3u8?api_key=token',
        transcodingUrl:
            'https://media.example.com/videos/movie-1/master.m3u8?api_key=token',
        supportsTranscoding: true,
      );

      final LoadCastMediaRequest request = PlayerCastLoadRequestBuilder.build(
        intent: movieIntent,
        source: hlsSource,
        startPosition: const Duration(seconds: -5),
        autoPlay: false,
      );

      expect(request.contentType, PlayerCastLoadRequestBuilder.hlsContentType);
      expect(request.startPosition, Duration.zero);
      expect(request.autoPlay, isFalse);
      expect(request.subtitleTracks, isEmpty);
      expect(request.activeSubtitleTrackId, isNull);
    });
  });
}
