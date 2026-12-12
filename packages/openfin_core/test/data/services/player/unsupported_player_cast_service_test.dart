import 'package:openfin_core/openfin_core.dart';
import 'package:test/test.dart';

void main() {
  group('UnsupportedPlayerCastServiceTest', () {
    const UnsupportedPlayerCastService service = UnsupportedPlayerCastService();

    // Context: isCastSupported is called on the fallback UnsupportedPlayerCastService.
    // Expected result: Returns ObjectResult<bool>.success with data == false and keeps initial state disconnected.
    test('isCastSupported_returnsFalseSuccess', () async {
      final ObjectResult<bool> result = await service.isCastSupported(
        const CheckCastSupportRequest(),
      );

      expect(result.isSuccess, isTrue);
      expect(result.data, isFalse);
      expect(service.currentSessionState, CastSessionState.disconnected);
      expect(service.currentDiscoveredDevices, isEmpty);
    });

    // Context: connectDevice is called on UnsupportedPlayerCastService.
    // Expected result: Returns a failed ActionResult with OpenfinErrorCodes.playerCastUnsupported.
    test('connectDevice_returnsUnsupportedFailure', () async {
      final ActionResult result = await service.connectDevice(
        const ConnectCastDeviceRequest(deviceId: 'device-1'),
      );

      expect(result.isFailure, isTrue);
      expect(result.error?.code, OpenfinErrorCodes.playerCastUnsupported);
      expect(
        result.error?.localizationKey,
        OpenfinErrorLocalizationKeys.playerCastUnsupported,
      );
    });

    // Context: loadMedia is called on UnsupportedPlayerCastService.
    // Expected result: Returns a failed ActionResult with OpenfinErrorCodes.playerCastUnsupported.
    test('loadMedia_returnsUnsupportedFailure', () async {
      final ActionResult result = await service.loadMedia(
        const LoadCastMediaRequest(
          mediaUrl: 'https://media.example.com/videos/movie-1/stream.mp4',
          contentType: 'video/mp4',
          title: 'Dune',
        ),
      );

      expect(result.isFailure, isTrue);
      expect(result.error?.code, OpenfinErrorCodes.playerCastUnsupported);
      expect(
        result.error?.localizationKey,
        OpenfinErrorLocalizationKeys.playerCastUnsupported,
      );
    });
  });
}
