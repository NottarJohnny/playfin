import 'package:youtube_explode_dart/youtube_explode_dart.dart';

import 'youtube_stream_manifest_gateway.dart';

/// Concrete [YoutubeStreamManifestGateway] powered by `youtube_explode_dart`.
///
/// Allocates an isolated [YoutubeExplode] HTTP client per lookup and closes it
/// in a `finally` block so background connections are never leaked across
/// rapid detail-view switches.
final class YoutubeExplodeManifestGateway
    implements YoutubeStreamManifestGateway {
  /// Creates a [YoutubeExplodeManifestGateway].
  const YoutubeExplodeManifestGateway();

  @override
  Future<StreamManifest> fetchManifest(String videoId) async {
    final YoutubeExplode youtubeClient = YoutubeExplode();
    try {
      return await youtubeClient.videos.streamsClient.getManifest(videoId);
    } finally {
      youtubeClient.close();
    }
  }
}
