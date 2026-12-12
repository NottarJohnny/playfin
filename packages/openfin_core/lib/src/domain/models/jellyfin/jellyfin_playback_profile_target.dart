/// Target playback client profile used when negotiating Jellyfin
/// `PlaybackInfo` streams.
///
/// Selecting the appropriate profile ensures Jellyfin delivers Direct Play,
/// Direct Stream, or HLS transcoding compatible with either the local
/// `libmpv` engine or remote Cast receivers (Chromecast / AirPlay).
enum JellyfinPlaybackProfileTarget {
  /// Local embedded `media_kit` (`libmpv`) player supporting broad MKV/HEVC/
  /// ASS/PGS Direct Play.
  libmpv,

  /// Google Cast Default Media Receiver (`CC1AD845`): MP4/H.264/AAC Direct
  /// Play/Stream, HLS transcoding fallback, and external WebVTT subtitles.
  googleCast,

  /// Apple AirPlay (`AVPlayer` external playback): H.264/HEVC/AAC MP4/HLS and
  /// WebVTT/HLS subtitles.
  airPlay,
}
