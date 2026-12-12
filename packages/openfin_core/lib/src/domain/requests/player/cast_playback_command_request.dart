import 'package:meta/meta.dart';

import '../../results/result_action_type.dart';
import '../base/base_request.dart';

/// Request contract used for parameterless Cast receiver playback commands
/// (`play`, `pause`, `disposeService`).
@immutable
final class CastPlaybackCommandRequest extends BaseRequest {
  /// Creates a [CastPlaybackCommandRequest].
  const CastPlaybackCommandRequest({
    super.actionType = ResultActionType.command,
    super.correlationId,
    super.serverId,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CastPlaybackCommandRequest &&
        other.actionType == actionType &&
        other.correlationId == correlationId &&
        other.serverId == serverId;
  }

  @override
  int get hashCode => Object.hash(actionType, correlationId, serverId);

  @override
  String toString() =>
      'CastPlaybackCommandRequest(actionType: $actionType, correlationId: $correlationId)';
}
