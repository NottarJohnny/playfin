/// Remote media playback status reported by a connected Cast receiver.
enum CastPlaybackStatus {
  /// No media is loaded on the receiver.
  idle,

  /// Receiver is loading or buffering the remote media stream.
  buffering,

  /// Remote media stream is actively playing on the receiver.
  playing,

  /// Remote media stream is paused on the receiver.
  paused,

  /// Remote media stream reached natural completion on the receiver.
  completed,

  /// Receiver reported a media playback error.
  error,
}
