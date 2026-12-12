import 'package:meta/meta.dart';

import '../../results/result_action_type.dart';
import '../base/base_request.dart';

/// Request contract used on iOS to present the native AirPlay route picker
/// (`AVRoutePickerView`).
@immutable
final class OpenAirPlayRoutePickerRequest extends BaseRequest {
  /// Creates an [OpenAirPlayRoutePickerRequest].
  const OpenAirPlayRoutePickerRequest({super.correlationId, super.serverId})
    : super(actionType: ResultActionType.command);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is OpenAirPlayRoutePickerRequest &&
        other.correlationId == correlationId &&
        other.serverId == serverId;
  }

  @override
  int get hashCode => Object.hash(correlationId, serverId);

  @override
  String toString() =>
      'OpenAirPlayRoutePickerRequest(correlationId: $correlationId)';
}
