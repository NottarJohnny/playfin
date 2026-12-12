import 'package:openfin_core/openfin_core.dart';

/// Builds Jellyfin `DeviceProfile` JSON payloads tailored for remote Cast
/// receivers (`googleCast` and `airPlay`).
///
/// ### WHY Dedicated Cast Device Profiles Are Required
/// Remote receivers (Chromecast's Default Media Receiver `CC1AD845` and Apple
/// AirPlay's `AVPlayer` external playback) cannot decode the broad MKV/DTS/
/// TrueHD/ASS/PGS formats that local `libmpv` handles natively. Advertising
/// conservative container, codec, and WebVTT subtitle capabilities guarantees
/// Jellyfin selects Direct Play only when strictly compatible and seamlessly
/// falls back to HLS transcoding with receiver-compatible audio/subtitles
/// otherwise.
abstract final class JellyfinCastDeviceProfileBuilder {
  /// Conservative default bitrate ceiling (`20 Mbps`) for Google Cast
  /// receivers when no explicit manual quality cap (`#35`) is active.
  static const int defaultGoogleCastMaxBitrate = 20000000;

  /// Default bitrate ceiling (`40 Mbps`) for Apple AirPlay receivers when no
  /// explicit manual quality cap (`#35`) is active.
  static const int defaultAirPlayMaxBitrate = 40000000;

  /// Builds the `DeviceProfile` map for [target] honoring optional
  /// [maxStreamingBitrate], [maxVideoHeight], and [forceTranscoding] settings.
  static Map<String, Object?> build({
    required JellyfinPlaybackProfileTarget target,
    int? maxStreamingBitrate,
    int? maxVideoHeight,
    bool forceTranscoding = false,
  }) {
    switch (target) {
      case JellyfinPlaybackProfileTarget.googleCast:
        return _buildGoogleCastProfile(
          maxStreamingBitrate: maxStreamingBitrate,
          maxVideoHeight: maxVideoHeight,
          forceTranscoding: forceTranscoding,
        );
      case JellyfinPlaybackProfileTarget.airPlay:
        return _buildAirPlayProfile(
          maxStreamingBitrate: maxStreamingBitrate,
          maxVideoHeight: maxVideoHeight,
          forceTranscoding: forceTranscoding,
        );
      case JellyfinPlaybackProfileTarget.libmpv:
        return _buildGoogleCastProfile(
          maxStreamingBitrate: maxStreamingBitrate,
          maxVideoHeight: maxVideoHeight,
          forceTranscoding: forceTranscoding,
        );
    }
  }

  static Map<String, Object?> _buildGoogleCastProfile({
    required int? maxStreamingBitrate,
    required int? maxVideoHeight,
    required bool forceTranscoding,
  }) {
    final int effectiveMaxBitrate =
        maxStreamingBitrate ?? defaultGoogleCastMaxBitrate;
    // WHY: Disabling Direct Play when an explicit manual quality cap or forced
    // transcode is active guarantees Jellyfin enforces the requested bitrate
    // and resolution ceiling via HLS transcoding instead of serving an
    // unscaled MP4 file.
    final bool shouldDisableDirectPlay =
        forceTranscoding || maxStreamingBitrate != null;

    return <String, Object?>{
      'Name': 'Openfin Google Cast',
      'MaxStreamingBitrate': effectiveMaxBitrate,
      'MaxStaticBitrate': effectiveMaxBitrate,
      'MusicStreamingTranscodingBitrate': 192000,
      'DirectPlayProfiles': shouldDisableDirectPlay
          ? const <Map<String, Object?>>[]
          : const <Map<String, Object?>>[
              // WHY: Google Default Media Receiver (`CC1AD845`) reliably
              // direct-plays MP4/M4V with H.264/VP8/VP9 video and AAC/MP3/
              // Opus audio across all Chromecast generations.
              <String, Object?>{
                'Container': 'mp4,m4v',
                'Type': 'Video',
                'VideoCodec': 'h264',
                'AudioCodec': 'aac,mp3,opus',
              },
              <String, Object?>{
                'Container': 'webm',
                'Type': 'Video',
                'VideoCodec': 'vp8,vp9',
                'AudioCodec': 'vorbis,opus',
              },
            ],
      if (maxVideoHeight != null && maxVideoHeight > 0)
        'CodecProfiles': <Map<String, Object?>>[
          <String, Object?>{
            'Type': 'Video',
            'Conditions': <Map<String, Object?>>[
              <String, Object?>{
                'Condition': 'LessThanEqual',
                'Property': 'Height',
                'Value': '$maxVideoHeight',
                'IsRequired': false,
              },
            ],
          },
        ],
      'TranscodingProfiles': const <Map<String, Object?>>[
        <String, Object?>{
          'Container': 'ts',
          'Type': 'Video',
          'VideoCodec': 'h264',
          'AudioCodec': 'aac,mp3',
          'Protocol': 'hls',
          'Context': 'Streaming',
          'MaxAudioChannels': '2',
          'MinSegments': 2,
          'BreakOnNonKeyFrames': true,
          'EnableSubtitlesInManifest': true,
        },
      ],
      // WHY: Chromecast Default Media Receiver natively renders external
      // WebVTT (`text/vtt`) tracks and HLS-delivered VTT tracks; advertising
      // `vtt` as `External` prompts Jellyfin to serve/convert text subtitles
      // to `.vtt` delivery URLs.
      'SubtitleProfiles': const <Map<String, Object?>>[
        <String, Object?>{'Format': 'vtt', 'Method': 'External'},
        <String, Object?>{'Format': 'webvtt', 'Method': 'External'},
        <String, Object?>{'Format': 'vtt', 'Method': 'Hls'},
      ],
    };
  }

  static Map<String, Object?> _buildAirPlayProfile({
    required int? maxStreamingBitrate,
    required int? maxVideoHeight,
    required bool forceTranscoding,
  }) {
    final int effectiveMaxBitrate =
        maxStreamingBitrate ?? defaultAirPlayMaxBitrate;
    final bool shouldDisableDirectPlay =
        forceTranscoding || maxStreamingBitrate != null;

    return <String, Object?>{
      'Name': 'Openfin AirPlay',
      'MaxStreamingBitrate': effectiveMaxBitrate,
      'MaxStaticBitrate': effectiveMaxBitrate,
      'MusicStreamingTranscodingBitrate': 384000,
      'DirectPlayProfiles': shouldDisableDirectPlay
          ? const <Map<String, Object?>>[]
          : const <Map<String, Object?>>[
              // WHY: Apple AirPlay (`AVPlayer` external playback) natively
              // supports MP4/MOV/M4V with H.264 or HEVC video and AAC/AC3/
              // EAC3 audio.
              <String, Object?>{
                'Container': 'mp4,m4v,mov',
                'Type': 'Video',
                'VideoCodec': 'h264,hevc,h265',
                'AudioCodec': 'aac,ac3,eac3,mp3',
              },
            ],
      if (maxVideoHeight != null && maxVideoHeight > 0)
        'CodecProfiles': <Map<String, Object?>>[
          <String, Object?>{
            'Type': 'Video',
            'Conditions': <Map<String, Object?>>[
              <String, Object?>{
                'Condition': 'LessThanEqual',
                'Property': 'Height',
                'Value': '$maxVideoHeight',
                'IsRequired': false,
              },
            ],
          },
        ],
      'TranscodingProfiles': const <Map<String, Object?>>[
        <String, Object?>{
          'Container': 'mp4',
          'Type': 'Video',
          'VideoCodec': 'h264,hevc',
          'AudioCodec': 'aac,ac3,eac3',
          'Protocol': 'hls',
          'Context': 'Streaming',
          'MaxAudioChannels': '6',
          'MinSegments': 2,
          'BreakOnNonKeyFrames': true,
          'EnableSubtitlesInManifest': true,
        },
      ],
      'SubtitleProfiles': const <Map<String, Object?>>[
        <String, Object?>{'Format': 'vtt', 'Method': 'Hls'},
        <String, Object?>{'Format': 'vtt', 'Method': 'External'},
        <String, Object?>{'Format': 'webvtt', 'Method': 'External'},
      ],
    };
  }
}
