/// Connection lifecycle state of an active or pending Cast receiver session.
enum CastConnectionState {
  /// No remote Cast receiver is connected.
  disconnected,

  /// Establishing a connection to the chosen Cast receiver.
  connecting,

  /// Connected to a remote Cast receiver.
  connected,

  /// Tearing down the active Cast session.
  disconnecting,

  /// Connection attempt or active session terminated with an error.
  error,
}
