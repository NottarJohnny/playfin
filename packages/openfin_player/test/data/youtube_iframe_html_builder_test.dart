import 'package:flutter_test/flutter_test.dart';
import 'package:openfin_player/openfin_player.dart';

void main() {
  group('YoutubeIframeHtmlBuilderTest', () {
    test('extractVideoIdFromEmbedUrl_validEmbedUrl_returnsVideoId', () {
      // Context: Canonical YouTube embed URL produced by DirectTrailerStreamResolverService.
      final String? videoId =
          YoutubeIframeHtmlBuilder.extractVideoIdFromEmbedUrl(
            'https://www.youtube.com/embed/Way9Dexny3w',
          );

      // Expected result: Extracts the validated 11-char YouTube ID.
      expect(videoId, 'Way9Dexny3w');
    });

    test('extractVideoIdFromEmbedUrl_jellyfinStreamUrl_returnsNull', () {
      // Context: Non-YouTube Jellyfin HTTPS direct stream URL.
      final String? videoId =
          YoutubeIframeHtmlBuilder.extractVideoIdFromEmbedUrl(
            'https://jellyfin.example.com/Videos/abc/stream?Static=true',
          );

      // Expected result: Returns null so HybridTrailerPlayerEngine routes to libmpv.
      expect(videoId, isNull);
    });

    test('buildHtml_ambientLoopMode_includesReferrerOriginAndLoopParams', () {
      // Context: Ambient detail header requesting muted looping cover video.
      final String html = YoutubeIframeHtmlBuilder.buildHtml(
        videoId: 'Way9Dexny3w',
        autoPlay: true,
        initialMuted: true,
        loop: true,
        coverMode: true,
      );

      // Expected result: Includes anti-Error-153 referrer meta tag, HTTPS origin,
      // controls: 0, mute: 1, loop: 1, playlist, and JS bridge channel name.
      expect(
        html,
        contains(
          '<meta name="referrer" content="strict-origin-when-cross-origin">',
        ),
      );
      expect(html, contains(YoutubeIframeHtmlBuilder.embedOrigin));
      expect(html, contains(YoutubeIframeHtmlBuilder.bridgeChannelName));
      expect(html, contains('controls: 0'));
      expect(html, contains('mute: 1'));
      expect(html, contains('loop: 1'));
      expect(html, contains("playlist: 'Way9Dexny3w'"));
    });
  });
}
