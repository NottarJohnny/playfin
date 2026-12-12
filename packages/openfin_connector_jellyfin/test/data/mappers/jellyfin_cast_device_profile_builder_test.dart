import 'package:openfin_connector_jellyfin/src/data/mappers/jellyfin_cast_device_profile_builder.dart';
import 'package:openfin_core/openfin_core.dart';
import 'package:test/test.dart';

void main() {
  group('JellyfinCastDeviceProfileBuilderTest', () {
    // Context: Building a Google Cast DeviceProfile in Auto quality mode with no bitrate cap or height cap.
    // Expected result: Advertises MP4/WebM DirectPlayProfiles, HLS TS transcoding, external and HLS WebVTT SubtitleProfiles, and omits CodecProfiles.
    test(
      'buildForGoogleCast_autoMode_includesMp4DirectPlayAndHlsAndWebVtt',
      () {
        final Map<String, Object?> profile =
            JellyfinCastDeviceProfileBuilder.build(
              target: JellyfinPlaybackProfileTarget.googleCast,
            );

        expect(profile['Name'], 'Openfin Google Cast');
        expect(
          profile['MaxStreamingBitrate'],
          JellyfinCastDeviceProfileBuilder.defaultGoogleCastMaxBitrate,
        );
        expect(profile.containsKey('CodecProfiles'), isFalse);

        final List<Map<String, Object?>> directPlayProfiles =
            (profile['DirectPlayProfiles']! as List<Object?>)
                .cast<Map<String, Object?>>();
        expect(directPlayProfiles, hasLength(2));
        expect(directPlayProfiles.first['Container'], 'mp4,m4v');
        expect(directPlayProfiles.first['VideoCodec'], 'h264');
        expect(directPlayProfiles.first['AudioCodec'], 'aac,mp3,opus');

        final List<Map<String, Object?>> transcodingProfiles =
            (profile['TranscodingProfiles']! as List<Object?>)
                .cast<Map<String, Object?>>();
        expect(transcodingProfiles, hasLength(1));
        expect(transcodingProfiles.first['Protocol'], 'hls');
        expect(transcodingProfiles.first['Container'], 'ts');
        expect(transcodingProfiles.first['EnableSubtitlesInManifest'], isTrue);

        final List<Map<String, Object?>> subtitleProfiles =
            (profile['SubtitleProfiles']! as List<Object?>)
                .cast<Map<String, Object?>>();
        expect(
          subtitleProfiles.any(
            (Map<String, Object?> entry) =>
                entry['Format'] == 'vtt' && entry['Method'] == 'External',
          ),
          isTrue,
        );
        expect(
          subtitleProfiles.any(
            (Map<String, Object?> entry) =>
                entry['Format'] == 'webvtt' && entry['Method'] == 'External',
          ),
          isTrue,
        );
        expect(
          subtitleProfiles.any(
            (Map<String, Object?> entry) =>
                entry['Format'] == 'vtt' && entry['Method'] == 'Hls',
          ),
          isTrue,
        );
      },
    );

    // Context: Building a Google Cast DeviceProfile with an explicit bitrate cap (4 Mbps) and max video height (720p).
    // Expected result: Clears DirectPlayProfiles to force transcoding, applies the requested bitrate ceiling, and appends a LessThanEqual Height CodecProfile condition.
    test(
      'buildForGoogleCast_withBitrateCap_clearsDirectPlayAndAddsHeightCondition',
      () {
        final Map<String, Object?> profile =
            JellyfinCastDeviceProfileBuilder.build(
              target: JellyfinPlaybackProfileTarget.googleCast,
              maxStreamingBitrate: 4000000,
              maxVideoHeight: 720,
            );

        expect(profile['MaxStreamingBitrate'], 4000000);
        expect(profile['MaxStaticBitrate'], 4000000);
        expect(profile['DirectPlayProfiles'], isEmpty);

        final List<Map<String, Object?>> codecProfiles =
            (profile['CodecProfiles']! as List<Object?>)
                .cast<Map<String, Object?>>();
        expect(codecProfiles, hasLength(1));
        final List<Map<String, Object?>> conditions =
            (codecProfiles.first['Conditions']! as List<Object?>)
                .cast<Map<String, Object?>>();
        expect(conditions.first['Condition'], 'LessThanEqual');
        expect(conditions.first['Property'], 'Height');
        expect(conditions.first['Value'], '720');
      },
    );

    // Context: Building an AirPlay DeviceProfile in Auto quality mode.
    // Expected result: Advertises Apple MP4/MOV/M4V HEVC+H.264/AAC+AC3+EAC3 DirectPlayProfiles, fMP4 HLS transcoding, and HLS/External WebVTT SubtitleProfiles.
    test('buildForAirPlay_autoMode_includesAppleCodecsAndHlsSubtitles', () {
      final Map<String, Object?> profile =
          JellyfinCastDeviceProfileBuilder.build(
            target: JellyfinPlaybackProfileTarget.airPlay,
          );

      expect(profile['Name'], 'Openfin AirPlay');
      expect(
        profile['MaxStreamingBitrate'],
        JellyfinCastDeviceProfileBuilder.defaultAirPlayMaxBitrate,
      );

      final List<Map<String, Object?>> directPlayProfiles =
          (profile['DirectPlayProfiles']! as List<Object?>)
              .cast<Map<String, Object?>>();
      expect(directPlayProfiles, hasLength(1));
      expect(directPlayProfiles.first['Container'], 'mp4,m4v,mov');
      expect(directPlayProfiles.first['VideoCodec'], contains('hevc'));
      expect(directPlayProfiles.first['AudioCodec'], contains('eac3'));

      final List<Map<String, Object?>> transcodingProfiles =
          (profile['TranscodingProfiles']! as List<Object?>)
              .cast<Map<String, Object?>>();
      expect(transcodingProfiles.first['Container'], 'mp4');
      expect(transcodingProfiles.first['Protocol'], 'hls');

      final List<Map<String, Object?>> subtitleProfiles =
          (profile['SubtitleProfiles']! as List<Object?>)
              .cast<Map<String, Object?>>();
      expect(subtitleProfiles.first['Format'], 'vtt');
      expect(subtitleProfiles.first['Method'], 'Hls');
    });
  });
}
