import 'package:meta/meta.dart';

import '../../results/result_action_type.dart';
import '../base/base_request.dart';

/// Request contract used to disconnect the active Cast session and optionally
/// stop remote playback on the receiver.
@immutable
final class DisconnectCastSessionRequest extends BaseRequest {
  /// Creates a [DisconnectCastSessionRequest].
  const DisconnectCastSessionRequest({
    this.stopRemotePlayback = true,
    super.correlationId,
    super.serverId,
  }) : super(actionType: ResultActionType.command);

  /// When `true`, instructs the Cast receiver to stop media playback before
  /// ending the session.
  final bool stopRemotePlayback;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is DisconnectCastSessionRequest &&
        other.stopRemotePlayback == stopRemotePlayback &&
        other.correlationId == correlationId &&
        other.serverId == serverId;
  }

  @override
  int get hashCode => Object.hash(stopRemotePlayback, correlationId, serverId);

  @override
  String toString() =>
      'DisconnectCastSessionRequest(stopRemotePlayback: $stopRemotePlayback)';
}
