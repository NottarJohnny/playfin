import 'package:material_ui/material_ui.dart';

import '../../theme/openfin_glass_theme_extension.dart';
import '../../theme/openfin_theme_context_extension.dart';
import '../../tokens/glass_button_variant.dart';
import '../../tokens/openfin_radius.dart';
import '../../tokens/openfin_spacing.dart';
import '../controls/glass_action_button_widget.dart';

/// Connected Cast receiver control panel rendered inside
/// `PlayerCastDevicePickerSheetWidget` when a remote session is active.
///
/// Displays the active receiver badge, a normalized remote volume slider
/// (`0.0`–`1.0`), and the **Stop Casting** disconnect button with zero extra
/// `BackdropFilter` layers.
final class PlayerCastConnectedControlsWidget extends StatelessWidget {
  /// Creates a [PlayerCastConnectedControlsWidget].
  const PlayerCastConnectedControlsWidget({
    required this.connectedDeviceName,
    required this.connectedHeaderLabel,
    required this.volumeLabel,
    required this.disconnectButtonLabel,
    required this.volume,
    required this.onVolumeChanged,
    required this.onDisconnect,
    super.key,
  });

  /// Subtle accent background alpha highlighting the active connection card.
  static const double _connectedCardAccentAlpha = 0.14;

  /// Human-readable display name of the currently connected Cast receiver.
  final String connectedDeviceName;

  /// Localized connected status label (for example `"Connected"`).
  final String connectedHeaderLabel;

  /// Localized remote volume slider label (for example `"Cast Volume"`).
  final String volumeLabel;

  /// Localized disconnect button label (for example `"Stop Casting"`).
  final String disconnectButtonLabel;

  /// Current normalized remote receiver volume (`0.0`–`1.0`).
  final double volume;

  /// Invoked when the user adjusts the remote receiver volume slider.
  final ValueChanged<double> onVolumeChanged;

  /// Invoked when the user taps the **Stop Casting** button.
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final OpenfinGlassThemeExtension glassTheme = context.openfinGlassTheme;
    final bool isReducedTransparencyActive =
        context.isReducedTransparencyActive;

    final Color cardFillColor = isReducedTransparencyActive
        ? glassTheme.subtleSurface.resolveFillColor(
            isReducedTransparencyActive: true,
          )
        : colorScheme.primary.withValues(alpha: _connectedCardAccentAlpha);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cardFillColor,
        borderRadius: OpenfinRadius.medium,
        border: Border.all(color: colorScheme.primary),
      ),
      child: Padding(
        padding: const EdgeInsets.all(OpenfinSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.cast_connected_rounded,
                  size: OpenfinSpacing.standardIconSize,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: OpenfinSpacing.small),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        connectedHeaderLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        connectedDeviceName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: OpenfinSpacing.small),
            Row(
              children: <Widget>[
                Icon(
                  volume <= 0.01
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                  size: OpenfinSpacing.compactIconSize,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: OpenfinSpacing.extraSmall),
                Text(
                  volumeLabel,
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: volume.clamp(0.0, 1.0),
                    onChanged: onVolumeChanged,
                    activeColor: colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: OpenfinSpacing.extraSmall),
            GlassActionButtonWidget(
              label: disconnectButtonLabel,
              icon: Icons.cast_rounded,
              variant: GlassButtonVariant.secondary,
              isExpanded: true,
              onPressed: onDisconnect,
            ),
          ],
        ),
      ),
    );
  }
}
