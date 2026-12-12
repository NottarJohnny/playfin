import 'package:meta/meta.dart';

import '../../results/result_action_type.dart';
import '../base/base_request.dart';

/// Request contract used to connect to a discovered Cast receiver device by
/// its platform identifier.
@immutable
final class ConnectCastDeviceRequest extends BaseRequest {
  /// Creates a [ConnectCastDeviceRequest].
  const ConnectCastDeviceRequest({
    required this.deviceId,
    super.correlationId,
    super.serverId,
  }) : super(actionType: ResultActionType.command);

  /// Stable platform route or receiver identifier from `CastDeviceDescriptor`.
  final String deviceId;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is ConnectCastDeviceRequest &&
        other.deviceId == deviceId &&
        other.correlationId == correlationId &&
        other.serverId == serverId;
  }

  @override
  int get hashCode => Object.hash(deviceId, correlationId, serverId);

  @override
  String toString() => 'ConnectCastDeviceRequest(deviceId: $deviceId)';
}
