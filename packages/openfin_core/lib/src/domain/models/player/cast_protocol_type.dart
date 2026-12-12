/// Supported remote video casting transport protocols.
enum CastProtocolType {
  /// Google Cast / Chromecast receiver discovered over mDNS/MediaRouter.
  googleCast,

  /// Apple AirPlay external playback route (`AVRoutePickerView` / `AVPlayer`).
  airPlay,
}
