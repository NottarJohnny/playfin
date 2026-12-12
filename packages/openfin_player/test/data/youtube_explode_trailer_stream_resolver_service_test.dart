import 'package:flutter_test/flutter_test.dart';
import 'package:openfin_core/openfin_core.dart';
import 'package:openfin_player/openfin_player.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

final class _FakeYoutubeStreamManifestGateway
    implements YoutubeStreamManifestGateway {
  _FakeYoutubeStreamManifestGateway(this._handler);

  final Future<StreamManifest> Function(String videoId) _handler;
  final List<String> fetchedVideoIds = <String>[];

  @override
  Future<StreamManifest> fetchManifest(String videoId) {
    fetchedVideoIds.add(videoId);
    return _handler(videoId);
  }
}

MuxedStreamInfo _buildMuxedStream({
  required String url,
  required int width,
  required int height,
  int bitrateBps = 2000000,
}) {
  return MuxedStreamInfo.fromJson(<String, dynamic>{
    'videoId': <String, dynamic>{'value': 'dQw4w9WgXcQ'},
    'tag': 22,
    'url': url,
    'container': <String, dynamic>{'name': 'mp4'},
    'size': <String, dynamic>{'totalBytes': 1024 * 1024},
    'bitrate': <String, dynamic>{'bitsPerSecond': bitrateBps},
    'audioCodec': 'mp4a.40.2',
    'videoCodec': 'avc1.64001F',
    'qualityLabel': '${height}p',
    'videoQuality': height >= 720 ? 'high720' : 'medium360',
    'videoResolution': <String, dynamic>{'width': width, 'height': height},
    'framerate': <String, dynamic>{'framesPerSecond': 30},
    'codec': 'video/mp4',
  });
}

VideoOnlyStreamInfo _buildVideoOnlyStream({
  required String url,
  required int width,
  required int height,
  String container = 'mp4',
  int bitrateBps = 4000000,
}) {
  return VideoOnlyStreamInfo.fromJson(<String, dynamic>{
    'videoId': <String, dynamic>{'value': 'dQw4w9WgXcQ'},
    'tag': 137,
    'url': url,
    'container': <String, dynamic>{'name': container},
    'size': <String, dynamic>{'totalBytes': 2 * 1024 * 1024},
    'bitrate': <String, dynamic>{'bitsPerSecond': bitrateBps},
    'videoCodec': 'avc1.640028',
    'qualityLabel': '${height}p',
    'videoQuality': height >= 1080 ? 'high1080' : 'high720',
    'videoResolution': <String, dynamic>{'width': width, 'height': height},
    'framerate': <String, dynamic>{'framesPerSecond': 30},
    'fragments': <dynamic>[],
    'codec': 'video/$container',
  });
}

AudioOnlyStreamInfo _buildAudioOnlyStream({
  required String url,
  String container = 'mp4',
  int bitrateBps = 128000,
}) {
  return AudioOnlyStreamInfo.fromJson(<String, dynamic>{
    'videoId': <String, dynamic>{'value': 'dQw4w9WgXcQ'},
    'tag': 140,
    'url': url,
    'container': <String, dynamic>{'name': container},
    'size': <String, dynamic>{'totalBytes': 512 * 1024},
    'bitrate': <String, dynamic>{'bitsPerSecond': bitrateBps},
    'audioCodec': 'mp4a.40.2',
    'qualityLabel': 'medium',
    'fragments': <dynamic>[],
    'codec': 'audio/$container',
    'audioTrack': null,
  });
}

void main() {
  group('YoutubeExplodeTrailerStreamResolverServiceTest', () {
    // Context: The trailer source is a server-hosted Jellyfin Local Trailer with HTTPS directStreamUrl and Authorization header.
    // Expected result: Passes through directly without calling the YouTube manifest gateway.
    test(
      'resolveTrailerStream_jellyfinLocal_passesThroughWithoutYoutubeCall',
      () async {
        final _FakeYoutubeStreamManifestGateway gateway =
            _FakeYoutubeStreamManifestGateway(
              (String videoId) => throw StateError('Should not call YouTube'),
            );
        final YoutubeExplodeTrailerStreamResolverService service =
            YoutubeExplodeTrailerStreamResolverService(
              manifestGateway: gateway,
            );

        final MediaTrailerSource localTrailer = MediaTrailerSource(
          id: 'local-1',
          origin: MediaTrailerOrigin.jellyfinLocal,
          kind: MediaTrailerKind.trailer,
          name: 'Local Trailer',
          directStreamUrl:
              'https://media.example.com/Videos/local-1/stream?Static=true',
          httpHeaders: const <String, String>{
            'Authorization': 'MediaBrowser Token="abc"',
          },
        );

        final ObjectResult<ResolvedTrailerStream> result = await service
            .resolveTrailerStream(
              ResolveTrailerStreamRequest(trailer: localTrailer),
            );

        expect(result.isSuccess, isTrue);
        expect(gateway.fetchedVideoIds, isEmpty);
        expect(
          result.data!.videoStreamUrl,
          equals('https://media.example.com/Videos/local-1/stream?Static=true'),
        );
        expect(result.data!.audioStreamUrl, isNull);
        expect(
          result.data!.httpHeaders['Authorization'],
          equals('MediaBrowser Token="abc"'),
        );
        expect(result.data!.origin, equals(MediaTrailerOrigin.jellyfinLocal));
      },
    );

    // Context: YouTube manifest contains a >= 720p muxed stream within maxVideoHeight.
    // Expected result: Selects the HD muxed stream directly with audioStreamUrl == null.
    test(
      'resolveTrailerStream_hdMuxedAvailable_selectsHdMuxedStream',
      () async {
        final _FakeYoutubeStreamManifestGateway gateway =
            _FakeYoutubeStreamManifestGateway(
              (String videoId) async => StreamManifest(<StreamInfo>[
                _buildMuxedStream(
                  url: 'https://yt.example.com/muxed-360p.mp4',
                  width: 640,
                  height: 360,
                ),
                _buildMuxedStream(
                  url: 'https://yt.example.com/muxed-720p.mp4',
                  width: 1280,
                  height: 720,
                ),
              ]),
            );
        final YoutubeExplodeTrailerStreamResolverService service =
            YoutubeExplodeTrailerStreamResolverService(
              manifestGateway: gateway,
            );

        final MediaTrailerSource youtubeTrailer = MediaTrailerSource(
          id: 'dQw4w9WgXcQ',
          origin: MediaTrailerOrigin.youtube,
          kind: MediaTrailerKind.trailer,
          name: 'Official Trailer',
          youtubeVideoKey: 'dQw4w9WgXcQ',
          externalLaunchUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        );

        final ObjectResult<ResolvedTrailerStream> result = await service
            .resolveTrailerStream(
              ResolveTrailerStreamRequest(trailer: youtubeTrailer),
            );

        expect(result.isSuccess, isTrue);
        expect(gateway.fetchedVideoIds, equals(<String>['dQw4w9WgXcQ']));
        expect(
          result.data!.videoStreamUrl,
          equals('https://yt.example.com/muxed-720p.mp4'),
        );
        expect(result.data!.audioStreamUrl, isNull);
        expect(
          result.data!.externalLaunchUrl,
          equals('https://www.youtube.com/watch?v=dQw4w9WgXcQ'),
        );
      },
    );

    // Context: YouTube manifest has only 360p muxed alongside 1080p videoOnly and MP4 audioOnly streams.
    // Expected result: Selects adaptive 1080p videoOnly paired with best MP4 audioOnly stream.
    test(
      'resolveTrailerStream_onlySdMuxedWithHdAdaptive_selectsAdaptiveVideoAndAudio',
      () async {
        final _FakeYoutubeStreamManifestGateway gateway =
            _FakeYoutubeStreamManifestGateway(
              (String videoId) async => StreamManifest(<StreamInfo>[
                _buildMuxedStream(
                  url: 'https://yt.example.com/muxed-360p.mp4',
                  width: 640,
                  height: 360,
                ),
                _buildVideoOnlyStream(
                  url: 'https://yt.example.com/video-1080p.mp4',
                  width: 1920,
                  height: 1080,
                ),
                _buildVideoOnlyStream(
                  url: 'https://yt.example.com/video-2160p.mp4',
                  width: 3840,
                  height: 2160,
                ),
                _buildAudioOnlyStream(
                  url: 'https://yt.example.com/audio-webm.webm',
                  container: 'webm',
                  bitrateBps: 160000,
                ),
                _buildAudioOnlyStream(
                  url: 'https://yt.example.com/audio-mp4.m4a',
                ),
              ]),
            );
        final YoutubeExplodeTrailerStreamResolverService service =
            YoutubeExplodeTrailerStreamResolverService(
              manifestGateway: gateway,
            );

        final MediaTrailerSource youtubeTrailer = MediaTrailerSource(
          id: 'dQw4w9WgXcQ',
          origin: MediaTrailerOrigin.youtube,
          kind: MediaTrailerKind.trailer,
          name: 'Official Trailer',
          youtubeVideoKey: 'dQw4w9WgXcQ',
          externalLaunchUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        );

        final ObjectResult<ResolvedTrailerStream> result = await service
            .resolveTrailerStream(
              ResolveTrailerStreamRequest(trailer: youtubeTrailer),
            );

        expect(result.isSuccess, isTrue);
        expect(
          result.data!.videoStreamUrl,
          equals('https://yt.example.com/video-1080p.mp4'),
        );
        expect(
          result.data!.audioStreamUrl,
          equals('https://yt.example.com/audio-mp4.m4a'),
        );
      },
    );

    // Context: YouTube rejects manifest extraction with VideoUnplayableException (age-restricted or geo-blocked).
    // Expected result: Returns a structured failure with OpenfinErrorCodes.trailerStreamRestricted.
    test(
      'resolveTrailerStream_restrictedVideo_returnsRestrictedError',
      () async {
        final _FakeYoutubeStreamManifestGateway gateway =
            _FakeYoutubeStreamManifestGateway(
              (String videoId) => throw VideoUnplayableException.unplayable(
                VideoId('dQw4w9WgXcQ'),
                reason: 'Age-restricted video',
              ),
            );
        final YoutubeExplodeTrailerStreamResolverService service =
            YoutubeExplodeTrailerStreamResolverService(
              manifestGateway: gateway,
            );

        final MediaTrailerSource youtubeTrailer = MediaTrailerSource(
          id: 'dQw4w9WgXcQ',
          origin: MediaTrailerOrigin.youtube,
          kind: MediaTrailerKind.trailer,
          name: 'Restricted Trailer',
          youtubeVideoKey: 'dQw4w9WgXcQ',
          externalLaunchUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        );

        final ObjectResult<ResolvedTrailerStream> result = await service
            .resolveTrailerStream(
              ResolveTrailerStreamRequest(trailer: youtubeTrailer),
            );

        expect(result.isFailure, isTrue);
        expect(
          result.error?.code,
          equals(OpenfinErrorCodes.trailerStreamRestricted),
        );
      },
    );
  });
}
