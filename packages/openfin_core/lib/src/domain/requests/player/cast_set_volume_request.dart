import 'package:meta/meta.dart';

import '../../results/result_action_type.dart';
import '../base/base_request.dart';

/// Request contract used to adjust remote Cast receiver volume (`0.0`–`1.0`).
@immutable
final class CastSetVolumeRequest extends BaseRequest {
  /// Creates a [CastSetVolumeRequest].
  const CastSetVolumeRequest({
    required this.volume,
    super.correlationId,
    super.serverId,
  }) : super(actionType: ResultActionType.command);

  /// Normalized target receiver volume (`0.0` muted to `1.0` full volume).
  final double volume;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CastSetVolumeRequest &&
        other.volume == volume &&
        other.correlationId == correlationId &&
        other.serverId == serverId;
  }

  @override
  int get hashCode => Object.hash(volume, correlationId, serverId);

  @override
  String toString() => 'CastSetVolumeRequest(volume: $volume)';
}
