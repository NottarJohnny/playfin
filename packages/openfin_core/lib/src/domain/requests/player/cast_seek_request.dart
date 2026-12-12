import 'package:meta/meta.dart';

import '../../results/result_action_type.dart';
import '../base/base_request.dart';

/// Request contract used to seek remote playback on an active Cast receiver to
/// a specific [position].
@immutable
final class CastSeekRequest extends BaseRequest {
  /// Creates a [CastSeekRequest].
  const CastSeekRequest({
    required this.position,
    super.correlationId,
    super.serverId,
  }) : super(actionType: ResultActionType.command);

  /// Target remote playback position (must be non-negative).
  final Duration position;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CastSeekRequest &&
        other.position == position &&
        other.correlationId == correlationId &&
        other.serverId == serverId;
  }

  @override
  int get hashCode => Object.hash(position, correlationId, serverId);

  @override
  String toString() => 'CastSeekRequest(position: $position)';
}
