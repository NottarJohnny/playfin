import 'package:meta/meta.dart';

import 'cast_protocol_type.dart';

/// Pure-Dart descriptor representing a discovered remote Cast receiver device.
@immutable
final class CastDeviceDescriptor {
  /// Creates a [CastDeviceDescriptor].
  const CastDeviceDescriptor({
    required this.id,
    required this.name,
    required this.protocol,
    this.modelName,
  });

  /// Stable platform-specific route or receiver identifier.
  final String id;

  /// Human-readable receiver display name (for example `"Living Room TV"`).
  final String name;

  /// Casting protocol supported by this receiver.
  final CastProtocolType protocol;

  /// Optional manufacturer/hardware model label (for example `"Chromecast"`).
  final String? modelName;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CastDeviceDescriptor &&
        other.id == id &&
        other.name == name &&
        other.protocol == protocol &&
        other.modelName == modelName;
  }

  @override
  int get hashCode => Object.hash(id, name, protocol, modelName);

  @override
  String toString() {
    return 'CastDeviceDescriptor('
        'id: $id, '
        'name: $name, '
        'protocol: $protocol, '
        'modelName: $modelName'
        ')';
  }
}
