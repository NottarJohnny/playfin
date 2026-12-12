import 'package:youtube_explode_dart/youtube_explode_dart.dart';

/// Thin injectable gateway interface wrapping `youtube_explode_dart` stream
/// manifest retrieval so [YoutubeExplodeTrailerStreamResolverService] can be
/// unit-tested deterministically without live YouTube network calls.
abstract interface class YoutubeStreamManifestGateway {
  /// Fetches the YouTube [StreamManifest] for [videoId].
  Future<StreamManifest> fetchManifest(String videoId);
}
