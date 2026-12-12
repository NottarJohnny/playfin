import '../../models/player/cast_device_descriptor.dart';
import '../../models/player/cast_session_state.dart';
import '../../requests/player/cast_playback_command_request.dart';
import '../../requests/player/cast_seek_request.dart';
import '../../requests/player/cast_select_tracks_request.dart';
import '../../requests/player/cast_set_volume_request.dart';
import '../../requests/player/check_cast_support_request.dart';
import '../../requests/player/connect_cast_device_request.dart';
import '../../requests/player/disconnect_cast_session_request.dart';
import '../../requests/player/load_cast_media_request.dart';
import '../../requests/player/open_airplay_route_picker_request.dart';
import '../../requests/player/start_cast_discovery_request.dart';
import '../../requests/player/stop_cast_discovery_request.dart';
import '../../results/action_result.dart';
import '../../results/object_result.dart';

/// Pure-Dart video casting contract isolating platform Chromecast and AirPlay
/// SDKs from `feature_player`.
///
/// Implemented inside platform app shells (for example
/// `MethodChannelPlayerCastService` in `apps/openfin_mobile`).
abstract interface class PlayerCastService {
  /// Broadcast stream emitting updated remote Cast session snapshots.
  Stream<CastSessionState> get sessionStateStream;

  /// Latest synchronous [CastSessionState] snapshot.
  CastSessionState get currentSessionState;

  /// Broadcast stream emitting the current list of discovered Cast receivers.
  Stream<List<CastDeviceDescriptor>> get discoveredDevicesStream;

  /// Latest synchronous snapshot of discovered Cast receivers.
  List<CastDeviceDescriptor> get currentDiscoveredDevices;

  /// Checks whether casting (Chromecast and/or AirPlay) is supported on the
  /// current host platform.
  Future<ObjectResult<bool>> isCastSupported(CheckCastSupportRequest request);

  /// Starts scanning the local network for Cast receiver devices.
  Future<ActionResult> startDiscovery(StartCastDiscoveryRequest request);

  /// Stops scanning the local network for Cast receiver devices.
  Future<ActionResult> stopDiscovery(StopCastDiscoveryRequest request);

  /// Connects to the discovered Cast receiver identified in [request].
  Future<ActionResult> connectDevice(ConnectCastDeviceRequest request);

  /// Disconnects from the active Cast receiver and optionally stops remote
  /// playback.
  Future<ActionResult> disconnect(DisconnectCastSessionRequest request);

  /// Loads a remote HTTPS media stream and optional external WebVTT subtitle
  /// tracks onto the active Cast receiver.
  Future<ActionResult> loadMedia(LoadCastMediaRequest request);

  /// Resumes remote media playback on the active Cast receiver.
  Future<ActionResult> play(CastPlaybackCommandRequest request);

  /// Pauses remote media playback on the active Cast receiver.
  Future<ActionResult> pause(CastPlaybackCommandRequest request);

  /// Seeks remote media playback to the requested position.
  Future<ActionResult> seek(CastSeekRequest request);

  /// Updates the remote receiver volume (`0.0`–`1.0`).
  Future<ActionResult> setVolume(CastSetVolumeRequest request);

  /// Updates active audio and/or subtitle tracks on the remote receiver.
  Future<ActionResult> selectTracks(CastSelectTracksRequest request);

  /// Presents the native iOS AirPlay route picker (`AVRoutePickerView`).
  Future<ActionResult> openAirPlayRoutePicker(
    OpenAirPlayRoutePickerRequest request,
  );

  /// Releases native listeners and subscriptions owned by this service.
  Future<ActionResult> disposeService(CastPlaybackCommandRequest request);
}
