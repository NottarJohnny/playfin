import 'package:meta/meta.dart';

import '../../results/result_action_type.dart';
import '../base/base_request.dart';

/// Request contract used to probe whether video casting is supported on the
/// active host platform.
@immutable
final class CheckCastSupportRequest extends BaseRequest {
  /// Creates a [CheckCastSupportRequest].
  const CheckCastSupportRequest({super.correlationId, super.serverId})
    : super(actionType: ResultActionType.fetch);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CheckCastSupportRequest &&
        other.correlationId == correlationId &&
        other.serverId == serverId;
  }

  @override
  int get hashCode => Object.hash(correlationId, serverId);

  @override
  String toString() => 'CheckCastSupportRequest(correlationId: $correlationId)';
}
