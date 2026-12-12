import 'package:meta/meta.dart';

import '../../results/result_action_type.dart';
import '../base/base_request.dart';

/// Request contract used to start scanning the local network for available
/// Cast receiver devices.
@immutable
final class StartCastDiscoveryRequest extends BaseRequest {
  /// Creates a [StartCastDiscoveryRequest].
  const StartCastDiscoveryRequest({super.correlationId, super.serverId})
    : super(actionType: ResultActionType.command);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is StartCastDiscoveryRequest &&
        other.correlationId == correlationId &&
        other.serverId == serverId;
  }

  @override
  int get hashCode => Object.hash(correlationId, serverId);

  @override
  String toString() =>
      'StartCastDiscoveryRequest(correlationId: $correlationId)';
}
