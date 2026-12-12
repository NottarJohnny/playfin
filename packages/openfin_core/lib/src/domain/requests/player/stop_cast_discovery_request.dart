import 'package:meta/meta.dart';

import '../../results/result_action_type.dart';
import '../base/base_request.dart';

/// Request contract used to stop scanning the local network for Cast receiver
/// devices.
@immutable
final class StopCastDiscoveryRequest extends BaseRequest {
  /// Creates a [StopCastDiscoveryRequest].
  const StopCastDiscoveryRequest({super.correlationId, super.serverId})
    : super(actionType: ResultActionType.command);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is StopCastDiscoveryRequest &&
        other.correlationId == correlationId &&
        other.serverId == serverId;
  }

  @override
  int get hashCode => Object.hash(correlationId, serverId);

  @override
  String toString() =>
      'StopCastDiscoveryRequest(correlationId: $correlationId)';
}
