import 'package:openfin_core/openfin_core.dart';
import 'package:test/test.dart';

void main() {
  group('CastSessionStateTest', () {
    const CastDeviceDescriptor livingRoomTv = CastDeviceDescriptor(
      id: 'device-chromecast-1',
      name: 'Living Room TV',
      protocol: CastProtocolType.googleCast,
      modelName: 'Chromecast with Google TV',
    );

    // Context: CastSessionState.copyWith is called to update connection, playback status, position, duration, volume, mute, tracks, and error fields, and then to clear nullable fields.
    // Expected result: Returns updated immutable snapshots reflecting every modified and cleared field without mutating the original instance.
    test('copyWith_updatesConnectionAndPlaybackFields', () {
      const OpenfinError castError = OpenfinError(
        code: OpenfinErrorCodes.playerCastDeviceUnreachable,
        localizationKey:
            OpenfinErrorLocalizationKeys.playerCastDeviceUnreachable,
        technicalMessage: 'Connection timed out.',
      );

      final CastSessionState connectedState = CastSessionState.disconnected
          .copyWith(
            connectionState: CastConnectionState.connected,
            playbackStatus: CastPlaybackStatus.playing,
            connectedDevice: livingRoomTv,
            position: const Duration(minutes: 12, seconds: 30),
            duration: const Duration(hours: 1, minutes: 45),
            volume: 0.65,
            isMuted: true,
            activeAudioTrackId: 2,
            activeSubtitleTrackId: 5,
            error: castError,
          );

      expect(connectedState.connectionState, CastConnectionState.connected);
      expect(connectedState.playbackStatus, CastPlaybackStatus.playing);
      expect(connectedState.connectedDevice, livingRoomTv);
      expect(connectedState.position, const Duration(minutes: 12, seconds: 30));
      expect(connectedState.duration, const Duration(hours: 1, minutes: 45));
      expect(connectedState.volume, 0.65);
      expect(connectedState.isMuted, isTrue);
      expect(connectedState.activeAudioTrackId, 2);
      expect(connectedState.activeSubtitleTrackId, 5);
      expect(connectedState.error, castError);
      expect(connectedState.isConnected, isTrue);
      expect(connectedState.isPlaying, isTrue);
      expect(connectedState.isBuffering, isFalse);

      // Original sentinel remains unchanged.
      expect(
        CastSessionState.disconnected.connectionState,
        CastConnectionState.disconnected,
      );
      expect(CastSessionState.disconnected.connectedDevice, isNull);

      final CastSessionState clearedState = connectedState.copyWith(
        playbackStatus: CastPlaybackStatus.buffering,
        clearConnectedDevice: true,
        clearActiveAudioTrackId: true,
        clearActiveSubtitleTrackId: true,
        clearError: true,
      );

      expect(clearedState.connectedDevice, isNull);
      expect(clearedState.activeAudioTrackId, isNull);
      expect(clearedState.activeSubtitleTrackId, isNull);
      expect(clearedState.error, isNull);
      expect(clearedState.isBuffering, isTrue);
      expect(clearedState.position, const Duration(minutes: 12, seconds: 30));
    });

    // Context: CastSessionState.isActive is evaluated across all CastConnectionState values.
    // Expected result: Returns true for connecting and connected, and false for disconnected, disconnecting, and failed.
    test('isActive_whenConnectedOrConnecting_returnsTrue', () {
      const CastSessionState disconnectedState = CastSessionState();
      const CastSessionState connectingState = CastSessionState(
        connectionState: CastConnectionState.connecting,
        connectedDevice: livingRoomTv,
      );
      const CastSessionState connectedState = CastSessionState(
        connectionState: CastConnectionState.connected,
        connectedDevice: livingRoomTv,
      );
      const CastSessionState disconnectingState = CastSessionState(
        connectionState: CastConnectionState.disconnecting,
        connectedDevice: livingRoomTv,
      );
      const CastSessionState errorState = CastSessionState(
        connectionState: CastConnectionState.error,
      );

      expect(disconnectedState.isActive, isFalse);
      expect(connectingState.isActive, isTrue);
      expect(connectingState.isConnecting, isTrue);
      expect(connectedState.isActive, isTrue);
      expect(connectedState.isConnected, isTrue);
      expect(disconnectingState.isActive, isFalse);
      expect(errorState.isActive, isFalse);
    });
  });
}
