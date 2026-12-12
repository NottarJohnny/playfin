import 'package:material_ui/material_ui.dart';

import 'player_cast_device_protocol.dart';

/// Pure-UI data descriptor for a single discovered Cast receiver row rendered
/// inside `PlayerCastDevicePickerSheetWidget`.
@immutable
final class PlayerCastDeviceItemData {
  /// Creates a [PlayerCastDeviceItemData].
  const PlayerCastDeviceItemData({
    required this.id,
    required this.name,
    required this.protocol,
    this.subtitle,
    this.isConnected = false,
    this.isConnecting = false,
  });

  /// Stable receiver identifier passed back on selection.
  final String id;

  /// Human-readable receiver display name (for example `"Living Room TV"`).
  final String name;

  /// Transport protocol icon category (`googleCast` or `airPlay`).
  final PlayerCastDeviceProtocol protocol;

  /// Optional model name or secondary subtitle text.
  final String? subtitle;

  /// Whether this receiver is currently connected.
  final bool isConnected;

  /// Whether a connection to this receiver is currently in progress.
  final bool isConnecting;
}
