import 'package:material_ui/material_ui.dart';

import '../../tokens/openfin_radius.dart';
import '../../tokens/openfin_spacing.dart';
import '../media/media_artwork_surface_widget.dart';
import '../surfaces/glass_readability_scrim_widget.dart';
import '../surfaces/glass_surface_widget.dart';

/// Fullscreen ambient artwork canvas displayed in place of the local video
/// surface while casting to a Chromecast or AirPlay receiver.
///
/// Renders [MediaArtworkSurfaceWidget] beneath a calibrated
/// [GlassReadabilityScrimWidget] and places the `"Casting to {deviceName}"`
/// Liquid Glass status pill in the upper-center region so it never collides
/// with centered Play/Pause or buffering controls.
final class PlayerCastAmbientCanvasWidget extends StatelessWidget {
  /// Creates a [PlayerCastAmbientCanvasWidget].
  const PlayerCastAmbientCanvasWidget({
    required this.castingStatusLabel,
    this.artworkUrl,
    super.key,
  });

  /// Upper-center alignment keeping the casting status pill comfortably above
  /// the centered transport controls and below the top HUD bar.
  static const Alignment _statusPillAlignment = Alignment(0.0, -0.45);

  /// Localized status text (for example `"Casting to Living Room TV"`).
  final String castingStatusLabel;

  /// Optional HTTPS backdrop or poster artwork URL for the active media item.
  final String? artworkUrl;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        MediaArtworkSurfaceWidget(
          imageUrl: artworkUrl,
          fallbackIcon: Icons.cast_connected_rounded,
        ),
        const GlassReadabilityScrimWidget(child: SizedBox.expand()),
        SafeArea(
          child: Align(
            alignment: _statusPillAlignment,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: OpenfinSpacing.large,
              ),
              child: GlassSurfaceWidget(
                borderRadius: OpenfinRadius.pill,
                padding: const EdgeInsets.symmetric(
                  horizontal: OpenfinSpacing.medium,
                  vertical: OpenfinSpacing.small,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.cast_connected_rounded,
                      size: OpenfinSpacing.compactIconSize,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: OpenfinSpacing.small),
                    Flexible(
                      child: Text(
                        castingStatusLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
