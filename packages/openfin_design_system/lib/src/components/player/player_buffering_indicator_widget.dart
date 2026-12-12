import 'package:material_ui/material_ui.dart';

import 'player_round_icon_button_widget.dart';

/// Reusable centered player loading and buffering spinner with a subtle dark
/// contrast halo and **zero** `BackdropFilter` layers.
///
/// Shared across the visible player HUD center controls, the auto-hidden HUD
/// buffering layer, the Control Lock overlay, and the initial player loading
/// state so buffering remains visibly continuous without breaking the GPU blur
/// budget.
final class PlayerBufferingIndicatorWidget extends StatelessWidget {
  /// Creates a [PlayerBufferingIndicatorWidget].
  const PlayerBufferingIndicatorWidget({
    this.diameter = PlayerRoundIconButtonWidget.primaryCenterDiameter,
    super.key,
  });

  /// Subtle dark halo alpha ensuring the primary spinner stays legible over
  /// bright video frames without introducing a `BackdropFilter` layer.
  static const double _haloBackgroundAlpha = 0.42;

  /// Ratio of the inner circular progress spinner diameter relative to the
  /// outer contrast halo.
  static const double _spinnerSizeRatio = 0.56;

  /// Stroke width of the circular loading arc.
  static const double _spinnerStrokeWidth = 3.2;

  /// Outer diameter of the circular contrast halo in logical pixels.
  final double diameter;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final double spinnerSize = diameter * _spinnerSizeRatio;

    return SizedBox(
      width: diameter,
      height: diameter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: _haloBackgroundAlpha),
        ),
        child: Center(
          child: SizedBox(
            width: spinnerSize,
            height: spinnerSize,
            child: CircularProgressIndicator(
              strokeWidth: _spinnerStrokeWidth,
              color: colorScheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}
