import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openfin_design_system/openfin_design_system.dart';

void main() {
  group('PlayerCastAmbientCanvasWidgetTest', () {
    Widget wrapWithTheme(Widget child, {bool reducedTransparency = false}) {
      final ThemeData darkTheme = OpenfinThemeBuilder.buildThemeData(
        configuration: OpenfinThemeConfiguration(
          reducedTransparency: reducedTransparency,
        ),
        brightness: Brightness.dark,
      );
      return MaterialApp(
        theme: darkTheme,
        home: Scaffold(body: SizedBox(width: 840, height: 390, child: child)),
      );
    }

    // Context: PlayerCastAmbientCanvasWidget is rendered in normal Glass mode and then in Reduced Transparency mode.
    // Expected result: Displays the casting status pill with the connected receiver name, mounts 1 BackdropFilter in normal mode, and mounts zero BackdropFilter layers under Reduced Transparency.
    testWidgets(
      'build_rendersStatusPillWithDeviceNameAndRespectsReducedTransparency',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          wrapWithTheme(
            const PlayerCastAmbientCanvasWidget(
              castingStatusLabel: 'Casting to Living Room TV',
            ),
          ),
        );

        expect(find.text('Casting to Living Room TV'), findsOneWidget);
        expect(find.byIcon(Icons.cast_connected_rounded), findsWidgets);
        expect(find.byType(BackdropFilter), findsOneWidget);

        await tester.pumpWidget(
          wrapWithTheme(
            const PlayerCastAmbientCanvasWidget(
              castingStatusLabel: 'Casting to Living Room TV',
            ),
            reducedTransparency: true,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Casting to Living Room TV'), findsOneWidget);
        expect(find.byType(BackdropFilter), findsNothing);
      },
    );
  });
}
