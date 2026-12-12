import 'dart:async';

import 'package:openfin_core/openfin_core.dart';

/// Deterministic in-memory [PlayerCastService] double for unit and widget tests
/// simulating Chromecast and AirPlay discovery, connection handoff, remote
/// transport controls, volume, and unexpected disconnections.
final class FakePlayerCastService implements PlayerCastService {
  /// Creates a [FakePlayerCastService].
  FakePlayerCastService({
    this.castSupported = true,
    this.connectDeviceHandler,
    this.loadMediaHandler,
    this.startDiscoveryHandler,
    List<CastDeviceDescriptor> initialDevices = const <CastDeviceDescriptor>[],
    CastSessionState initialSessionState = CastSessionState.disconnected,
  }) : _discoveredDevices = List<CastDeviceDescriptor>.of(initialDevices),
       _sessionState = initialSessionState;

  final StreamController<CastSessionState> _sessionController =
      StreamController<CastSessionState>.broadcast();
  final StreamController<List<CastDeviceDescriptor>> _devicesController =
      StreamController<List<CastDeviceDescriptor>>.broadcast();

  /// Whether [isCastSupported] returns `true`.
  bool castSupported;

  /// Optional custom handler for [connectDevice].
  final Future<ActionResult> Function(ConnectCastDeviceRequest request)?
  connectDeviceHandler;

  /// Optional custom handler for [loadMedia].
  final Future<ActionResult> Function(LoadCastMediaRequest request)?
  loadMediaHandler;

  /// Optional custom handler for [startDiscovery].
  final Future<ActionResult> Function(StartCastDiscoveryRequest request)?
  startDiscoveryHandler;

  /// Recorded [ConnectCastDeviceRequest] calls.
  final List<ConnectCastDeviceRequest> connectRequests =
      <ConnectCastDeviceRequest>[];

  /// Recorded [LoadCastMediaRequest] calls.
  final List<LoadCastMediaRequest> loadMediaRequests = <LoadCastMediaRequest>[];

  /// Recorded [CastSeekRequest] calls.
  final List<CastSeekRequest> seekRequests = <CastSeekRequest>[];

  /// Recorded [CastSetVolumeRequest] calls.
  final List<CastSetVolumeRequest> setVolumeRequests = <CastSetVolumeRequest>[];

  /// Recorded [CastSelectTracksRequest] calls.
  final List<CastSelectTracksRequest> selectTracksRequests =
      <CastSelectTracksRequest>[];

  /// Number of [startDiscovery] calls recorded.
  int startDiscoveryCount = 0;

  /// Number of [stopDiscovery] calls recorded.
  int stopDiscoveryCount = 0;

  /// Number of [disconnect] calls recorded.
  int disconnectCount = 0;

  /// Number of [play] calls recorded.
  int playCount = 0;

  /// Number of [pause] calls recorded.
  int pauseCount = 0;

  /// Number of [openAirPlayRoutePicker] calls recorded.
  int openAirPlayPickerCount = 0;

  /// Number of [disposeService] calls recorded.
  int disposeCount = 0;

  CastSessionState _sessionState;
  List<CastDeviceDescriptor> _discoveredDevices;

  /// Pushes a synthetic [CastSessionState] snapshot into [sessionStateStream].
  void emitSessionState(CastSessionState nextState) {
    _sessionState = nextState;
    if (!_sessionController.isClosed) {
      _sessionController.add(nextState);
    }
  }

  /// Pushes a synthetic receiver list into [discoveredDevicesStream].
  void emitDiscoveredDevices(List<CastDeviceDescriptor> devices) {
    _discoveredDevices = List<CastDeviceDescriptor>.of(devices);
    if (!_devicesController.isClosed) {
      _devicesController.add(_discoveredDevices);
    }
  }

  /// Closes internal stream controllers.
  Future<void> dispose() async {
    if (!_sessionController.isClosed) {
      await _sessionController.close();
    }
    if (!_devicesController.isClosed) {
      await _devicesController.close();
    }
  }

  @override
  Stream<CastSessionState> get sessionStateStream => _sessionController.stream;

  @override
  CastSessionState get currentSessionState => _sessionState;

  @override
  Stream<List<CastDeviceDescriptor>> get discoveredDevicesStream =>
      _devicesController.stream;

  @override
  List<CastDeviceDescriptor> get currentDiscoveredDevices => _discoveredDevices;

  @override
  Future<ObjectResult<bool>> isCastSupported(
    CheckCastSupportRequest request,
  ) async {
    return ObjectResult<bool>.success(
      actionType: request.actionType,
      data: castSupported,
    );
  }

  @override
  Future<ActionResult> startDiscovery(StartCastDiscoveryRequest request) async {
    startDiscoveryCount += 1;
    if (startDiscoveryHandler != null) {
      return startDiscoveryHandler!(request);
    }
    emitDiscoveredDevices(_discoveredDevices);
    return ActionResult.success(actionType: request.actionType);
  }

  @override
  Future<ActionResult> stopDiscovery(StopCastDiscoveryRequest request) async {
    stopDiscoveryCount += 1;
    return ActionResult.success(actionType: request.actionType);
  }

  @override
  Future<ActionResult> connectDevice(ConnectCastDeviceRequest request) async {
    connectRequests.add(request);
    if (connectDeviceHandler != null) {
      return connectDeviceHandler!(request);
    }
    final CastDeviceDescriptor matchedDevice = _discoveredDevices.firstWhere(
      (CastDeviceDescriptor device) => device.id == request.deviceId,
      orElse: () => CastDeviceDescriptor(
        id: request.deviceId,
        name: 'Living Room TV',
        protocol: CastProtocolType.googleCast,
      ),
    );
    emitSessionState(
      _sessionState.copyWith(
        connectionState: CastConnectionState.connected,
        connectedDevice: matchedDevice,
        playbackStatus: CastPlaybackStatus.buffering,
      ),
    );
    return ActionResult.success(actionType: request.actionType);
  }

  @override
  Future<ActionResult> disconnect(DisconnectCastSessionRequest request) async {
    disconnectCount += 1;
    emitSessionState(CastSessionState.disconnected);
    return ActionResult.success(actionType: request.actionType);
  }

  @override
  Future<ActionResult> loadMedia(LoadCastMediaRequest request) async {
    loadMediaRequests.add(request);
    if (loadMediaHandler != null) {
      return loadMediaHandler!(request);
    }
    emitSessionState(
      _sessionState.copyWith(
        playbackStatus: request.autoPlay
            ? CastPlaybackStatus.playing
            : CastPlaybackStatus.paused,
        position: request.startPosition,
        duration: _sessionState.duration > Duration.zero
            ? _sessionState.duration
            : const Duration(minutes: 45),
      ),
    );
    return ActionResult.success(actionType: request.actionType);
  }

  @override
  Future<ActionResult> play(CastPlaybackCommandRequest request) async {
    playCount += 1;
    emitSessionState(
      _sessionState.copyWith(playbackStatus: CastPlaybackStatus.playing),
    );
    return ActionResult.success(actionType: request.actionType);
  }

  @override
  Future<ActionResult> pause(CastPlaybackCommandRequest request) async {
    pauseCount += 1;
    emitSessionState(
      _sessionState.copyWith(playbackStatus: CastPlaybackStatus.paused),
    );
    return ActionResult.success(actionType: request.actionType);
  }

  @override
  Future<ActionResult> seek(CastSeekRequest request) async {
    seekRequests.add(request);
    emitSessionState(_sessionState.copyWith(position: request.position));
    return ActionResult.success(actionType: request.actionType);
  }

  @override
  Future<ActionResult> setVolume(CastSetVolumeRequest request) async {
    setVolumeRequests.add(request);
    emitSessionState(_sessionState.copyWith(volume: request.volume));
    return ActionResult.success(actionType: request.actionType);
  }

  @override
  Future<ActionResult> selectTracks(CastSelectTracksRequest request) async {
    selectTracksRequests.add(request);
    return ActionResult.success(actionType: request.actionType);
  }

  @override
  Future<ActionResult> openAirPlayRoutePicker(
    OpenAirPlayRoutePickerRequest request,
  ) async {
    openAirPlayPickerCount += 1;
    return ActionResult.success(actionType: request.actionType);
  }

  @override
  Future<ActionResult> disposeService(
    CastPlaybackCommandRequest request,
  ) async {
    disposeCount += 1;
    await dispose();
    return ActionResult.success(actionType: request.actionType);
  }
}
