import 'package:material_ui/material_ui.dart';

import '../../theme/openfin_glass_theme_extension.dart';
import '../../theme/openfin_theme_context_extension.dart';
import '../../tokens/openfin_radius.dart';
import '../../tokens/openfin_spacing.dart';
import 'player_cast_device_item_data.dart';
import 'player_cast_device_protocol.dart';

/// Zero-blur selectable receiver row rendered inside
/// `PlayerCastDevicePickerSheetWidget`.
///
/// Displays the protocol icon (`Icons.cast_rounded` or `Icons.airplay_rounded`),
/// receiver display name, optional hardware model subtitle, and a live
/// connecting spinner or connected accent check mark.
final class PlayerCastDeviceTileWidget extends StatelessWidget {
  /// Creates a [PlayerCastDeviceTileWidget].
  const PlayerCastDeviceTileWidget({
    required this.device,
    required this.connectedBadgeLabel,
    required this.connectingBadgeLabel,
    required this.onTap,
    super.key,
  });

  /// Subtle selected row accent fill alpha (zero `BackdropFilter`).
  static const double _selectedFillAlpha = 0.16;

  /// Compact trailing progress indicator diameter for connecting devices.
  static const double _connectingSpinnerSize = 18.0;

  /// Compact trailing progress indicator stroke width.
  static const double _connectingSpinnerStrokeWidth = 2.0;

  /// Receiver data displayed by this tile.
  final PlayerCastDeviceItemData device;

  /// Localized status label shown when [device.isConnected] is `true`.
  final String connectedBadgeLabel;

  /// Localized status label shown when [device.isConnecting] is `true`.
  final String connectingBadgeLabel;

  /// Callback invoked when the user taps this receiver row.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final OpenfinGlassThemeExtension glassTheme = context.openfinGlassTheme;
    final bool isReducedTransparencyActive =
        context.isReducedTransparencyActive;

    final bool isHighlighted = device.isConnected || device.isConnecting;
    final Color fillColor = isHighlighted
        ? colorScheme.primary.withValues(alpha: _selectedFillAlpha)
        : glassTheme.subtleSurface.resolveFillColor(
            isReducedTransparencyActive: isReducedTransparencyActive,
          );
    final Color borderColor = isHighlighted
        ? colorScheme.primary
        : glassTheme.subtleSurface.resolveBorderColor(
            isReducedTransparencyActive: isReducedTransparencyActive,
          );
    final IconData leadingIcon =
        device.protocol == PlayerCastDeviceProtocol.airPlay
        ? Icons.airplay_rounded
        : (device.isConnected
              ? Icons.cast_connected_rounded
              : Icons.cast_rounded);

    return Material(
      color: fillColor,
      shape: RoundedRectangleBorder(
        borderRadius: OpenfinRadius.medium,
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: OpenfinSpacing.minimumTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: OpenfinSpacing.medium,
              vertical: OpenfinSpacing.small,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  leadingIcon,
                  size: OpenfinSpacing.standardIconSize,
                  color: isHighlighted
                      ? colorScheme.primary
                      : colorScheme.onSurface,
                ),
                const SizedBox(width: OpenfinSpacing.small),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        device.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: isHighlighted
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                      if (device.subtitle != null &&
                          device.subtitle!.trim().isNotEmpty)
                        Text(
                          device.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: OpenfinSpacing.small),
                if (device.isConnecting) ...<Widget>[
                  Text(
                    connectingBadgeLabel,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: OpenfinSpacing.extraSmall),
                  SizedBox(
                    width: _connectingSpinnerSize,
                    height: _connectingSpinnerSize,
                    child: CircularProgressIndicator(
                      strokeWidth: _connectingSpinnerStrokeWidth,
                      color: colorScheme.primary,
                    ),
                  ),
                ] else if (device.isConnected) ...<Widget>[
                  Text(
                    connectedBadgeLabel,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: OpenfinSpacing.extraSmall),
                  Icon(
                    Icons.check_circle_rounded,
                    size: OpenfinSpacing.compactIconSize,
                    color: colorScheme.primary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
