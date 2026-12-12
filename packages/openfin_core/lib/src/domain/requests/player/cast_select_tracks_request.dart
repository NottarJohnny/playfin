import 'package:meta/meta.dart';

import '../../results/result_action_type.dart';
import '../base/base_request.dart';

/// Request contract used to select or disable active audio and subtitle tracks
/// on a connected Cast receiver.
@immutable
final class CastSelectTracksRequest extends BaseRequest {
  /// Creates a [CastSelectTracksRequest].
  const CastSelectTracksRequest({
    this.audioTrackId,
    this.subtitleTrackId,
    this.disableSubtitles = false,
    super.correlationId,
    super.serverId,
  }) : super(actionType: ResultActionType.command);

  /// Optional numeric audio track identifier to activate on the receiver.
  final int? audioTrackId;

  /// Optional numeric subtitle track identifier to activate on the receiver.
  final int? subtitleTrackId;

  /// When `true`, explicitly disables all subtitle tracks on the receiver.
  final bool disableSubtitles;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CastSelectTracksRequest &&
        other.audioTrackId == audioTrackId &&
        other.subtitleTrackId == subtitleTrackId &&
        other.disableSubtitles == disableSubtitles &&
        other.correlationId == correlationId &&
        other.serverId == serverId;
  }

  @override
  int get hashCode => Object.hash(
    audioTrackId,
    subtitleTrackId,
    disableSubtitles,
    correlationId,
    serverId,
  );

  @override
  String toString() {
    return 'CastSelectTracksRequest('
        'audioTrackId: $audioTrackId, '
        'subtitleTrackId: $subtitleTrackId, '
        'disableSubtitles: $disableSubtitles'
        ')';
  }
}
