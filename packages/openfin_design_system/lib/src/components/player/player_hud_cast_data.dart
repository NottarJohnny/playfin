import 'package:material_ui/material_ui.dart';

/// Pure-UI state payload driving the top-right Cast round button inside
/// `PlayerTopBarWidget`.
@immutable
final class PlayerHudCastData {
  /// Creates a [PlayerHudCastData].
  const PlayerHudCastData({
    required this.isCastEnabled,
    required this.isCasting,
    required this.isConnecting,
    required this.tooltip,
    required this.onPressed,
    this.connectedDeviceName,
  });

  /// Whether the Cast button should be displayed in the top-right HUD corner.
  final bool isCastEnabled;

  /// Whether an active remote Cast session is connected.
  final bool isCasting;

  /// Whether a Cast receiver connection is currently establishing.
  final bool isConnecting;

  /// Optional connected receiver display name (for example `"Living Room TV"`).
  final String? connectedDeviceName;

  /// Localized tooltip and accessibility label for the Cast button.
  final String tooltip;

  /// Callback invoked when the user taps the Cast button.
  final VoidCallback onPressed;
}
