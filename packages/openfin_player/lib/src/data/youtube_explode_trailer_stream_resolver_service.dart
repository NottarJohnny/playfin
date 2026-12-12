import 'dart:async';

import 'package:openfin_core/openfin_core.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

import 'youtube_explode_manifest_gateway.dart';
import 'youtube_stream_manifest_gateway.dart';

/// Concrete [TrailerStreamResolverService] resolving both server-hosted
/// Jellyfin Local Trailers (direct pass-through) and remote YouTube trailers
/// via `youtube_explode_dart`.
final class YoutubeExplodeTrailerStreamResolverService
    implements TrailerStreamResolverService {
  /// Creates a [YoutubeExplodeTrailerStreamResolverService].
  ///
  /// Inject a custom [manifestGateway] in unit tests to exercise stream
  /// selection and error mapping without network access.
  const YoutubeExplodeTrailerStreamResolverService({
    YoutubeStreamManifestGateway manifestGateway =
        const YoutubeExplodeManifestGateway(),
    Duration resolutionTimeout = defaultResolutionTimeout,
  }) : _manifestGateway = manifestGateway,
       _resolutionTimeout = resolutionTimeout;

  /// Default timeout guarding YouTube manifest extraction so slow or blocked
  /// networks fail cleanly without stalling detail headers or fullscreen HUDs.
  static const Duration defaultResolutionTimeout = Duration(seconds: 12);

  /// Minimum vertical resolution (720p) preferred before splitting into adaptive
  /// `videoOnly` + `audioOnly` streams.
  static const int preferredMuxedMinHeight = 720;

  final YoutubeStreamManifestGateway _manifestGateway;
  final Duration _resolutionTimeout;

  @override
  Future<ObjectResult<ResolvedTrailerStream>> resolveTrailerStream(
    ResolveTrailerStreamRequest request,
  ) async {
    final MediaTrailerSource trailer = request.trailer;

    // Step 1: Server-hosted Jellyfin Local Trailers already carry a validated
    // HTTPS Direct Play stream URL and Authorization header, so pass them
    // through without touching YouTube.
    if (trailer.isJellyfinLocal) {
      final String? directUrl = trailer.directStreamUrl?.trim();
      final Uri? parsedUri = directUrl != null ? Uri.tryParse(directUrl) : null;
      if (directUrl == null ||
          directUrl.isEmpty ||
          parsedUri == null ||
          parsedUri.scheme.toLowerCase() != 'https') {
        return ObjectResult<ResolvedTrailerStream>.failure(
          actionType: request.actionType,
          status: ResultStatus.validationError,
          error: const OpenfinError(
            code: OpenfinErrorCodes.trailerStreamResolutionFailed,
            localizationKey:
                OpenfinErrorLocalizationKeys.trailerStreamResolutionFailed,
            technicalMessage:
                'Jellyfin local trailer is missing a valid HTTPS stream URL.',
          ),
        );
      }

      return ObjectResult<ResolvedTrailerStream>.success(
        actionType: request.actionType,
        data: ResolvedTrailerStream(
          videoStreamUrl: directUrl,
          httpHeaders: trailer.httpHeaders,
          origin: MediaTrailerOrigin.jellyfinLocal,
        ),
      );
    }

    // Step 2: Validate the YouTube video key before invoking the manifest
    // gateway.
    final String? videoKey = trailer.youtubeVideoKey?.trim();
    if (videoKey == null || videoKey.isEmpty) {
      return ObjectResult<ResolvedTrailerStream>.failure(
        actionType: request.actionType,
        status: ResultStatus.validationError,
        error: const OpenfinError(
          code: OpenfinErrorCodes.trailerStreamResolutionFailed,
          localizationKey:
              OpenfinErrorLocalizationKeys.trailerStreamResolutionFailed,
          technicalMessage: 'YouTube trailer is missing a valid video key.',
        ),
      );
    }

    try {
      // Step 3: Fetch the YouTube StreamManifest within the configured timeout.
      final StreamManifest manifest = await _manifestGateway
          .fetchManifest(videoKey)
          .timeout(_resolutionTimeout);

      // Step 4: Select the optimal playable stream pair:
      // 4a) Prefer a single muxed stream >= 720p (lowest complexity & startup
      //     latency in libmpv, with audio already synchronized).
      // 4b) Otherwise prefer adaptive HD `videoOnly` <= maxVideoHeight paired
      //     with the highest-bitrate `audioOnly` stream (wired to libmpv's
      //     `audio-files` property) so 720p/1080p trailers look crisp instead
      //     of falling back to 360p muxed.
      // 4c) Finally fall back to the highest-quality muxed stream available.
      final ResolvedTrailerStream? selectedStream = _selectBestStream(
        manifest: manifest,
        preferAudioStream: request.preferAudioStream,
        maxVideoHeight: request.maxVideoHeight,
        externalLaunchUrl: trailer.externalLaunchUrl,
      );

      if (selectedStream == null) {
        return ObjectResult<ResolvedTrailerStream>.failure(
          actionType: request.actionType,
          error: const OpenfinError(
            code: OpenfinErrorCodes.trailerStreamResolutionFailed,
            localizationKey:
                OpenfinErrorLocalizationKeys.trailerStreamResolutionFailed,
            technicalMessage:
                'YouTube manifest contained no playable video streams.',
          ),
        );
      }

      return ObjectResult<ResolvedTrailerStream>.success(
        actionType: request.actionType,
        data: selectedStream,
      );
    } on VideoUnavailableException catch (unavailableException, stackTrace) {
      return ObjectResult<ResolvedTrailerStream>.failure(
        actionType: request.actionType,
        error: OpenfinError(
          code: OpenfinErrorCodes.trailerStreamRestricted,
          localizationKey: OpenfinErrorLocalizationKeys.trailerStreamRestricted,
          technicalMessage:
              'YouTube trailer is unavailable or restricted: '
              '${unavailableException.message}',
          cause: unavailableException,
          stackTrace: stackTrace,
        ),
      );
    } on VideoRequiresPurchaseException catch (purchaseException, stackTrace) {
      return ObjectResult<ResolvedTrailerStream>.failure(
        actionType: request.actionType,
        error: OpenfinError(
          code: OpenfinErrorCodes.trailerStreamRestricted,
          localizationKey: OpenfinErrorLocalizationKeys.trailerStreamRestricted,
          technicalMessage:
              'YouTube trailer requires purchase: ${purchaseException.message}',
          cause: purchaseException,
          stackTrace: stackTrace,
        ),
      );
    } on VideoUnplayableException catch (unplayableException, stackTrace) {
      return ObjectResult<ResolvedTrailerStream>.failure(
        actionType: request.actionType,
        error: OpenfinError(
          code: OpenfinErrorCodes.trailerStreamRestricted,
          localizationKey: OpenfinErrorLocalizationKeys.trailerStreamRestricted,
          technicalMessage:
              'YouTube trailer is restricted or unplayable: '
              '${unplayableException.message}',
          cause: unplayableException,
          stackTrace: stackTrace,
        ),
      );
    } on TimeoutException catch (timeoutException, stackTrace) {
      return ObjectResult<ResolvedTrailerStream>.failure(
        actionType: request.actionType,
        status: ResultStatus.offline,
        error: OpenfinError(
          code: OpenfinErrorCodes.trailerStreamResolutionFailed,
          localizationKey:
              OpenfinErrorLocalizationKeys.trailerStreamResolutionFailed,
          technicalMessage:
              'Timed out while resolving YouTube trailer stream manifest.',
          cause: timeoutException,
          stackTrace: stackTrace,
        ),
      );
    } on Object catch (caughtError, stackTrace) {
      return ObjectResult<ResolvedTrailerStream>.failure(
        actionType: request.actionType,
        error: OpenfinError(
          code: OpenfinErrorCodes.trailerStreamResolutionFailed,
          localizationKey:
              OpenfinErrorLocalizationKeys.trailerStreamResolutionFailed,
          technicalMessage:
              'Failed to resolve YouTube trailer stream: $caughtError',
          cause: caughtError,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  ResolvedTrailerStream? _selectBestStream({
    required StreamManifest manifest,
    required bool preferAudioStream,
    required int maxVideoHeight,
    required String? externalLaunchUrl,
  }) {
    final List<MuxedStreamInfo> muxedStreams = manifest.muxed.toList();
    final MuxedStreamInfo? hdMuxed = _pickBestMuxedStream(
      muxedStreams: muxedStreams,
      minHeight: preferredMuxedMinHeight,
      maxHeight: maxVideoHeight,
    );
    if (hdMuxed != null) {
      return ResolvedTrailerStream(
        videoStreamUrl: hdMuxed.url.toString(),
        externalLaunchUrl: externalLaunchUrl,
        origin: MediaTrailerOrigin.youtube,
      );
    }

    final VideoOnlyStreamInfo? adaptiveVideo = _pickBestVideoOnlyStream(
      videoOnlyStreams: manifest.videoOnly.toList(),
      maxHeight: maxVideoHeight,
    );
    final AudioOnlyStreamInfo? adaptiveAudio = preferAudioStream
        ? _pickBestAudioOnlyStream(manifest.audioOnly.toList())
        : null;

    if (adaptiveVideo != null &&
        (!preferAudioStream || adaptiveAudio != null)) {
      return ResolvedTrailerStream(
        videoStreamUrl: adaptiveVideo.url.toString(),
        audioStreamUrl: adaptiveAudio?.url.toString(),
        externalLaunchUrl: externalLaunchUrl,
        origin: MediaTrailerOrigin.youtube,
      );
    }

    final MuxedStreamInfo? fallbackMuxed = _pickBestMuxedStream(
      muxedStreams: muxedStreams,
      minHeight: 0,
      maxHeight: maxVideoHeight,
    );
    if (fallbackMuxed != null) {
      return ResolvedTrailerStream(
        videoStreamUrl: fallbackMuxed.url.toString(),
        externalLaunchUrl: externalLaunchUrl,
        origin: MediaTrailerOrigin.youtube,
      );
    }

    if (muxedStreams.isNotEmpty) {
      muxedStreams.sort(
        (MuxedStreamInfo first, MuxedStreamInfo second) => second
            .videoResolution
            .height
            .compareTo(first.videoResolution.height),
      );
      return ResolvedTrailerStream(
        videoStreamUrl: muxedStreams.first.url.toString(),
        externalLaunchUrl: externalLaunchUrl,
        origin: MediaTrailerOrigin.youtube,
      );
    }

    return null;
  }

  MuxedStreamInfo? _pickBestMuxedStream({
    required List<MuxedStreamInfo> muxedStreams,
    required int minHeight,
    required int maxHeight,
  }) {
    final List<MuxedStreamInfo> eligible = muxedStreams
        .where(
          (MuxedStreamInfo stream) =>
              stream.videoResolution.height >= minHeight &&
              stream.videoResolution.height <= maxHeight,
        )
        .toList();
    if (eligible.isEmpty) {
      return null;
    }
    eligible.sort((MuxedStreamInfo first, MuxedStreamInfo second) {
      final int heightCompare = second.videoResolution.height.compareTo(
        first.videoResolution.height,
      );
      if (heightCompare != 0) {
        return heightCompare;
      }
      return second.bitrate.bitsPerSecond.compareTo(
        first.bitrate.bitsPerSecond,
      );
    });
    return eligible.first;
  }

  VideoOnlyStreamInfo? _pickBestVideoOnlyStream({
    required List<VideoOnlyStreamInfo> videoOnlyStreams,
    required int maxHeight,
  }) {
    final List<VideoOnlyStreamInfo> eligible = videoOnlyStreams
        .where(
          (VideoOnlyStreamInfo stream) =>
              stream.videoResolution.height <= maxHeight,
        )
        .toList();
    if (eligible.isEmpty) {
      return null;
    }
    eligible.sort((VideoOnlyStreamInfo first, VideoOnlyStreamInfo second) {
      // Prefer MP4/H.264/HEVC containers for widest mobile hardware decoding
      // support before falling back to WebM/VP9.
      final int heightCompare = second.videoResolution.height.compareTo(
        first.videoResolution.height,
      );
      if (heightCompare != 0) {
        return heightCompare;
      }
      final int firstMp4Score = first.container == StreamContainer.mp4 ? 1 : 0;
      final int secondMp4Score = second.container == StreamContainer.mp4
          ? 1
          : 0;
      if (firstMp4Score != secondMp4Score) {
        return secondMp4Score.compareTo(firstMp4Score);
      }
      return second.bitrate.bitsPerSecond.compareTo(
        first.bitrate.bitsPerSecond,
      );
    });
    return eligible.first;
  }

  AudioOnlyStreamInfo? _pickBestAudioOnlyStream(
    List<AudioOnlyStreamInfo> audioOnlyStreams,
  ) {
    if (audioOnlyStreams.isEmpty) {
      return null;
    }
    final List<AudioOnlyStreamInfo> sorted = List<AudioOnlyStreamInfo>.from(
      audioOnlyStreams,
    );
    sorted.sort((AudioOnlyStreamInfo first, AudioOnlyStreamInfo second) {
      final int firstMp4Score = first.container == StreamContainer.mp4 ? 1 : 0;
      final int secondMp4Score = second.container == StreamContainer.mp4
          ? 1
          : 0;
      if (firstMp4Score != secondMp4Score) {
        return secondMp4Score.compareTo(firstMp4Score);
      }
      return second.bitrate.bitsPerSecond.compareTo(
        first.bitrate.bitsPerSecond,
      );
    });
    return sorted.first;
  }
}
