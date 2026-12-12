import 'package:feature_player/feature_player.dart';
import 'package:feature_player/src/presentation/widgets/player_gesture_overlay_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openfin_core/openfin_core.dart';
import 'package:openfin_design_system/openfin_design_system.dart';

import '../../support/fake_jellyfin_playback_service.dart';
import '../../support/fake_openfin_player_engine.dart';
import '../../support/fake_openfin_player_engine_factory.dart';
import '../../support/fake_player_cast_service.dart';
import '../../support/fake_player_device_control_service.dart';

void main() {
  group('PlayerPageCastTest', () {
    const PlayerJellyfinSessionState validSession = PlayerJellyfinSessionState(
      isConfigured: true,
      serverUrl: 'https://media.example.com/jellyfin',
      userId: 'user-1',
      deviceId: 'device-1',
      accessToken: 'token-123',
    );

    const MediaPlaybackIntent defaultIntent = MediaPlaybackIntent(
      itemId: 'movie-cast-page',
      title: 'Blade Runner 2049',
      isSeries: false,
    );

    const CastDeviceDescriptor livingRoomTv = CastDeviceDescriptor(
      id: 'chromecast-1',
      name: 'Living Room TV',
      protocol: CastProtocolType.googleCast,
      modelName: 'Chromecast',
    );

    Widget buildTestApp({
      required FakeOpenfinPlayerEngine engine,
      required FakeJellyfinPlaybackService playbackService,
      required FakePlayerDeviceControlService deviceControls,
      required FakePlayerCastService castService,
      required PlayerFeatureFlagsState Function() flagsReader,
      Key? scopeKey,
    }) {
      final ThemeData darkTheme = OpenfinThemeBuilder.buildThemeData(
        configuration: const OpenfinThemeConfiguration(),
        brightness: Brightness.dark,
      );

      return ProviderScope(
        key: scopeKey,
        overrides: [
          playerEngineFactoryProvider.overrideWithValue(
            FakeOpenfinPlayerEngineFactory(engine),
          ),
          jellyfinPlaybackServiceProvider.overrideWithValue(playbackService),
          playerDeviceControlServiceProvider.overrideWithValue(deviceControls),
          playerCastServiceProvider.overrideWithValue(castService),
          playerJellyfinSessionProvider.overrideWithValue(validSession),
          playerFeatureFlagsProvider.overrideWith((Ref ref) => flagsReader()),
          playerVideoSurfaceBuilderProvider.overrideWithValue(
            (_, _, _, _) => const ColoredBox(
              key: Key('fake_video_surface'),
              color: Colors.black,
            ),
          ),
        ],
        child: MaterialApp(
          theme: darkTheme,
          locale: const Locale('en'),
          localizationsDelegates:
              FeaturePlayerLocalizations.localizationsDelegates,
          supportedLocales: FeaturePlayerLocalizations.supportedLocales,
          home: SizedBox(
            width: 840,
            height: 390,
            child: PlayerPage(
              intent: defaultIntent,
              onClose: () {},
              manageSystemOrientation: false,
            ),
          ),
        ),
      );
    }

    // Context: PlayerPage is mounted while actively casting and the player.feature.cast flag is toggled OFF live.
    // Expected result: Immediately hides the Cast button, disconnects the Cast receiver, unmounts the ambient canvas, and resumes local playback.
    testWidgets(
      'build_togglingCastFlagLiveOff_hidesCastButtonAndResumesLocal',
      (WidgetTester tester) async {
        PlayerFeatureFlagsState currentFlags = const PlayerFeatureFlagsState();
        final FakeOpenfinPlayerEngine engine = FakeOpenfinPlayerEngine();
        final FakeJellyfinPlaybackService playbackService =
            FakeJellyfinPlaybackService();
        final FakePlayerDeviceControlService deviceControls =
            FakePlayerDeviceControlService();
        final FakePlayerCastService castService = FakePlayerCastService(
          initialDevices: const <CastDeviceDescriptor>[livingRoomTv],
        );
        addTearDown(() async {
          await deviceControls.dispose();
          await castService.dispose();
        });

        await tester.pumpWidget(
          buildTestApp(
            engine: engine,
            playbackService: playbackService,
            deviceControls: deviceControls,
            castService: castService,
            flagsReader: () => currentFlags,
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(find.byTooltip('Cast to device'), findsOneWidget);

        final ProviderContainer container = ProviderScope.containerOf(
          tester.element(find.byType(PlayerPage)),
        );
        await container
            .read(playerSessionProvider(defaultIntent).notifier)
            .connectCastDevice(livingRoomTv.id);
        await tester.pump();
        await tester.pump();

        expect(find.byType(PlayerCastAmbientCanvasWidget), findsOneWidget);

        // Toggle feature flag OFF live.
        currentFlags = const PlayerFeatureFlagsState(isCastEnabled: false);
        container.invalidate(playerFeatureFlagsProvider);
        await tester.pump();
        await tester.pump();

        expect(castService.disconnectCount, 1);
        expect(find.byTooltip('Cast to device'), findsNothing);
        expect(find.byType(PlayerCastAmbientCanvasWidget), findsNothing);
        expect(find.byKey(const Key('fake_video_surface')), findsOneWidget);
      },
    );

    // Context: PlayerPage is actively casting to a receiver.
    // Expected result: Mounts PlayerCastAmbientCanvasWidget in place of the local video surface and configures PlayerGestureOverlayWidget with isRemoteCastMode == true (disabling pinch and left-side brightness gestures).
    testWidgets(
      'build_whileCasting_mountsAmbientCanvasAndDisablesPinchAndBrightnessGestures',
      (WidgetTester tester) async {
        final FakeOpenfinPlayerEngine engine = FakeOpenfinPlayerEngine();
        final FakeJellyfinPlaybackService playbackService =
            FakeJellyfinPlaybackService();
        final FakePlayerDeviceControlService deviceControls =
            FakePlayerDeviceControlService();
        final FakePlayerCastService castService = FakePlayerCastService(
          initialDevices: const <CastDeviceDescriptor>[livingRoomTv],
        );
        addTearDown(() async {
          await deviceControls.dispose();
          await castService.dispose();
        });

        await tester.pumpWidget(
          buildTestApp(
            engine: engine,
            playbackService: playbackService,
            deviceControls: deviceControls,
            castService: castService,
            flagsReader: () => const PlayerFeatureFlagsState(),
          ),
        );
        await tester.pump();
        await tester.pump();

        final ProviderContainer container = ProviderScope.containerOf(
          tester.element(find.byType(PlayerPage)),
        );
        await container
            .read(playerSessionProvider(defaultIntent).notifier)
            .connectCastDevice(livingRoomTv.id);
        await tester.pump();
        await tester.pump();

        expect(find.byType(PlayerCastAmbientCanvasWidget), findsOneWidget);
        expect(find.text('Casting to Living Room TV'), findsOneWidget);
        expect(find.byKey(const Key('fake_video_surface')), findsNothing);

        final PlayerGestureOverlayWidget gestureOverlay = tester.widget(
          find.byType(PlayerGestureOverlayWidget),
        );
        expect(gestureOverlay.isRemoteCastMode, isTrue);

        // Vertical drag on the left half (brightness zone) must not change local brightness.
        final double initialBrightness = deviceControls.currentBrightness;
        await tester.dragFrom(const Offset(120, 260), const Offset(0, -120));
        await tester.pump(const Duration(milliseconds: 500));
        expect(deviceControls.currentBrightness, initialBrightness);
      },
    );

    // Context: PlayerPage is mounted with Cast enabled and the user taps the top-right Cast button.
    // Expected result: Starts Cast discovery and opens PlayerCastDevicePickerSheetWidget displaying discovered devices.
    testWidgets('build_tappingCastButton_opensDevicePickerSheet', (
      WidgetTester tester,
    ) async {
      final FakeOpenfinPlayerEngine engine = FakeOpenfinPlayerEngine();
      final FakeJellyfinPlaybackService playbackService =
          FakeJellyfinPlaybackService();
      final FakePlayerDeviceControlService deviceControls =
          FakePlayerDeviceControlService();
      final FakePlayerCastService castService = FakePlayerCastService(
        initialDevices: const <CastDeviceDescriptor>[livingRoomTv],
      );
      addTearDown(() async {
        await deviceControls.dispose();
        await castService.dispose();
      });

      await tester.pumpWidget(
        buildTestApp(
          engine: engine,
          playbackService: playbackService,
          deviceControls: deviceControls,
          castService: castService,
          flagsReader: () => const PlayerFeatureFlagsState(),
        ),
      );
      await tester.pump();
      await tester.pump();

      await tester.tap(find.byTooltip('Cast to device'));
      await tester.pump();
      await tester.pump();

      expect(castService.startDiscoveryCount, 1);
      expect(find.byType(PlayerCastDevicePickerSheetWidget), findsOneWidget);
      expect(find.text('Living Room TV'), findsOneWidget);
    });
  });
}
