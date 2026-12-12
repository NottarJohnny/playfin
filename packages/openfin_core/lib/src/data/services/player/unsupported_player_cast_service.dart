import '../../../domain/constants/openfin_error_codes.dart';
import '../../../domain/constants/openfin_error_localization_keys.dart';
import '../../../domain/models/player/cast_device_descriptor.dart';
import '../../../domain/models/player/cast_session_state.dart';
import '../../../domain/requests/player/cast_playback_command_request.dart';
import '../../../domain/requests/player/cast_seek_request.dart';
import '../../../domain/requests/player/cast_select_tracks_request.dart';
import '../../../domain/requests/player/cast_set_volume_request.dart';
import '../../../domain/requests/player/check_cast_support_request.dart';
import '../../../domain/requests/player/connect_cast_device_request.dart';
import '../../../domain/requests/player/disconnect_cast_session_request.dart';
import '../../../domain/requests/player/load_cast_media_request.dart';
import '../../../domain/requests/player/open_airplay_route_picker_request.dart';
import '../../../domain/requests/player/start_cast_discovery_request.dart';
import '../../../domain/requests/player/stop_cast_discovery_request.dart';
import '../../../domain/results/action_result.dart';
import '../../../domain/results/object_result.dart';
import '../../../domain/results/openfin_error.dart';
import '../../../domain/services/player/player_cast_service.dart';

/// Safe fallback implementation of [PlayerCastService] used on platforms
/// without native Cast/AirPlay bindings and as the default in tests.
///
/// Reports casting as unsupported (`false`) and returns structured
/// [OpenfinErrorCodes.playerCastUnsupported] failures for all active commands.
final class UnsupportedPlayerCastService implements PlayerCastService {
  /// Creates an [UnsupportedPlayerCastService].
  const UnsupportedPlayerCastService();

  static const OpenfinError _unsupportedError = OpenfinError(
    code: OpenfinErrorCodes.playerCastUnsupported,
    localizationKey: OpenfinErrorLocalizationKeys.playerCastUnsupported,
    technicalMessage:
        'Video casting is not supported by UnsupportedPlayerCastService.',
  );

  @override
  Stream<CastSessionState> get sessionStateStream =>
      const Stream<CastSessionState>.empty();

  @override
  CastSessionState get currentSessionState => CastSessionState.disconnected;

  @override
  Stream<List<CastDeviceDescriptor>> get discoveredDevicesStream =>
      const Stream<List<CastDeviceDescriptor>>.empty();

  @override
  List<CastDeviceDescriptor> get currentDiscoveredDevices =>
      const <CastDeviceDescriptor>[];

  @override
  Future<ObjectResult<bool>> isCastSupported(
    CheckCastSupportRequest request,
  ) async {
    return ObjectResult<bool>.success(
      actionType: request.actionType,
      data: false,
    );
  }

  @override
  Future<ActionResult> startDiscovery(StartCastDiscoveryRequest request) async {
    return ActionResult.failure(
      actionType: request.actionType,
      error: _unsupportedError,
    );
  }

  @override
  Future<ActionResult> stopDiscovery(StopCastDiscoveryRequest request) async {
    return ActionResult.success(actionType: request.actionType);
  }

  @override
  Future<ActionResult> connectDevice(ConnectCastDeviceRequest request) async {
    return ActionResult.failure(
      actionType: request.actionType,
      error: _unsupportedError,
    );
  }

  @override
  Future<ActionResult> disconnect(DisconnectCastSessionRequest request) async {
    return ActionResult.success(actionType: request.actionType);
  }

  @override
  Future<ActionResult> loadMedia(LoadCastMediaRequest request) async {
    return ActionResult.failure(
      actionType: request.actionType,
      error: _unsupportedError,
    );
  }

  @override
  Future<ActionResult> play(CastPlaybackCommandRequest request) async {
    return ActionResult.failure(
      actionType: request.actionType,
      error: _unsupportedError,
    );
  }

  @override
  Future<ActionResult> pause(CastPlaybackCommandRequest request) async {
    return ActionResult.failure(
      actionType: request.actionType,
      error: _unsupportedError,
    );
  }

  @override
  Future<ActionResult> seek(CastSeekRequest request) async {
    return ActionResult.failure(
      actionType: request.actionType,
      error: _unsupportedError,
    );
  }

  @override
  Future<ActionResult> setVolume(CastSetVolumeRequest request) async {
    return ActionResult.failure(
      actionType: request.actionType,
      error: _unsupportedError,
    );
  }

  @override
  Future<ActionResult> selectTracks(CastSelectTracksRequest request) async {
    return ActionResult.failure(
      actionType: request.actionType,
      error: _unsupportedError,
    );
  }

  @override
  Future<ActionResult> openAirPlayRoutePicker(
    OpenAirPlayRoutePickerRequest request,
  ) async {
    return ActionResult.failure(
      actionType: request.actionType,
      error: _unsupportedError,
    );
  }

  @override
  Future<ActionResult> disposeService(
    CastPlaybackCommandRequest request,
  ) async {
    return ActionResult.success(actionType: request.actionType);
  }
}
