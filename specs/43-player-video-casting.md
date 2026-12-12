# Implementation Plan — Issue #43: Video Casting (Chromecast & AirPlay) & Persistent Buffering Indicator

- **Issue**: `#43` (`feat(player): add top-right Cast button with Chromecast and AirPlay video casting` + persistent centered player loading/buffering indicator when HUD is hidden or locked)
- **Branch**: `feat/43-player-video-casting`
- **Status**: Approved & Archived

---

## 1. Architectural Impact & Package Boundaries

| Package | Role in Feature #43 | Allowed Internal Openfin Dependencies |
| :--- | :--- | :--- |
| `openfin_core` | Pure-Dart `PlayerCastService` contract, `UnsupportedPlayerCastService`, 6 Cast domain models, 11 `BaseRequest` subclasses, `JellyfinPlaybackProfileTarget`, `FeatureFlagIds.playerFeatureCast`, Cast error codes & l10n keys | None (100% pure Dart, zero Flutter/`dart:ui` imports) |
| `openfin_connector_jellyfin` | `JellyfinCastDeviceProfileBuilder` (`googleCast` / `airPlay` DeviceProfiles honoring bitrate/height caps), `DioJellyfinPlaybackService` routing by `profileTarget`, same-origin HTTPS `api_key` appending on `transcodingUrl` | `openfin_core` |
| `openfin_player` | `MediaKitPlayerEngine` startup loading state stabilization (`_isAwaitingInitialMediaReady`) preventing premature `loading -> paused` flicker before initial stream settles | `openfin_core` |
| `openfin_design_system` | Domain-agnostic zero-blur `PlayerBufferingIndicatorWidget`, Cast HUD/picker/ambient canvas widgets (`PlayerHudCastData`, `PlayerCastDeviceProtocol`, `PlayerCastDeviceItemData`, `PlayerCastDeviceTileWidget`, `PlayerCastConnectedControlsWidget`, `PlayerCastDevicePickerSheetWidget`, `PlayerCastAmbientCanvasWidget`), updates to `PlayerHudContract`, `PlayerTopBarWidget`, `PlayerCenterControlsWidget`, `PlayerLockedOverlayWidget`, `LiquidGlassPlayerHudWidget` | None (pure Flutter/UI) |
| `feature_settings` | EN + FR ARB labels & `FeatureFlagLabelResolver` mappings for `player.feature.cast` | `openfin_core`, `openfin_design_system` |
| `feature_player` | `PlayerModuleManifest` flag registration, `PlayerFeatureFlagsState.isCastEnabled`, `PlayerCastArtworkUrlBuilder`, `PlayerCastLoadRequestBuilder`, `playerCastServiceProvider`, `PlayerSessionViewState` unified local/remote & `isAwaitingVideoLoad` state, `PlayerSessionNotifier` Cast orchestration + Local↔Cast handoff + live flag toggle + telemetry, `PlayerHudContractMapper`, `PlayerGestureOverlayWidget`, `PlayerLoadingOverlayWidget`, `PlayerPage`, EN+FR l10n | `openfin_core`, `openfin_design_system` |
| `apps/openfin_mobile` | `MethodChannelPlayerCastService` (`com.openfin.openfin_mobile/cast` + `cast_events`), `OpenfinMobileBootstrap` wiring, Android Google Cast SDK + MediaRouter (`OpenfinCastOptionsProvider.kt`, `OpenfinCastBridge.kt`, `FlutterFragmentActivity` in `MainActivity.kt`), iOS AirPlay + conditional Google Cast (`OpenfinCastBridge.swift`, `AppDelegate.swift`, `Info.plist`) | Composition root |

---

## 2. Core Contracts (`openfin_core`)

- **Feature Flag**: `FeatureFlagIds.playerFeatureCast = 'player.feature.cast'`
- **Error Codes & Localization Keys**:
  - `playerCastUnsupported` / `errorPlayerCastUnsupported`
  - `playerCastPermissionDenied` / `errorPlayerCastPermissionDenied`
  - `playerCastDeviceUnreachable` / `errorPlayerCastDeviceUnreachable`
  - `playerCastMediaLoadFailed` / `errorPlayerCastMediaLoadFailed`
  - `playerCastSessionLost` / `errorPlayerCastSessionLost`
  - `playerCastInvalidVolume` / `errorPlayerCastInvalidVolume`
- **Jellyfin Profile Target**: `JellyfinPlaybackProfileTarget { libmpv, googleCast, airPlay }` added as backward-compatible optional `profileTarget = JellyfinPlaybackProfileTarget.libmpv` on `GetJellyfinPlaybackInfoRequest`.
- **Cast Domain Models** (1 class per file, `@immutable`):
  - `CastProtocolType`, `CastConnectionState`, `CastPlaybackStatus`, `CastDeviceDescriptor`, `CastSubtitleTrackDescriptor`, `CastSessionState`.
- **Cast Requests** (`BaseRequest` subclasses, 1 class per file):
  - `CheckCastSupportRequest`, `StartCastDiscoveryRequest`, `StopCastDiscoveryRequest`, `ConnectCastDeviceRequest`, `DisconnectCastSessionRequest`, `LoadCastMediaRequest`, `CastPlaybackCommandRequest`, `CastSeekRequest`, `CastSetVolumeRequest`, `CastSelectTracksRequest`, `OpenAirPlayRoutePickerRequest`.
- **Service Contract**: `PlayerCastService` + `UnsupportedPlayerCastService` fallback.

---

## 3. File & Class Inventory (One Class Per File)

- `packages/openfin_core/lib/src/domain/models/jellyfin/jellyfin_playback_profile_target.dart` (`JellyfinPlaybackProfileTarget`)
- `packages/openfin_core/lib/src/domain/models/player/{cast_protocol_type,cast_connection_state,cast_playback_status,cast_device_descriptor,cast_subtitle_track_descriptor,cast_session_state}.dart`
- `packages/openfin_core/lib/src/domain/requests/player/{check_cast_support,start_cast_discovery,stop_cast_discovery,connect_cast_device,disconnect_cast_session,load_cast_media,cast_playback_command,cast_seek,cast_set_volume,cast_select_tracks,open_airplay_route_picker}_request.dart`
- `packages/openfin_core/lib/src/domain/services/player/player_cast_service.dart` (`PlayerCastService`)
- `packages/openfin_core/lib/src/data/services/player/unsupported_player_cast_service.dart` (`UnsupportedPlayerCastService`)
- `packages/openfin_connector_jellyfin/lib/src/data/mappers/jellyfin_cast_device_profile_builder.dart` (`JellyfinCastDeviceProfileBuilder`)
- `packages/openfin_design_system/lib/src/components/player/{player_buffering_indicator_widget,player_cast_device_protocol,player_cast_device_item_data,player_hud_cast_data,player_cast_device_tile_widget,player_cast_connected_controls_widget,player_cast_device_picker_sheet_widget,player_cast_ambient_canvas_widget}.dart`
- `packages/features/feature_player/lib/src/domain/{player_cast_artwork_url_builder,player_cast_load_request_builder}.dart`
- `packages/features/feature_player/lib/src/presentation/providers/player_cast_service_provider.dart`
- `apps/openfin_mobile/lib/src/data/method_channel_player_cast_service.dart` (`MethodChannelPlayerCastService`)
- `apps/openfin_mobile/android/app/src/main/kotlin/com/openfin/openfin_mobile/{OpenfinCastOptionsProvider,OpenfinCastBridge}.kt`
- `apps/openfin_mobile/ios/Runner/OpenfinCastBridge.swift`

---

## 4. Feature Flags & Runtime Hot-Toggling

- `player.feature.cast` (`FeatureFlagScope.capability`, `FeatureFlagLifecycle.permanent`, `defaultEnabled: true`, `dependsOnFlags: [capability.player.enabled]`).
- Live toggle `ON -> OFF` while idle closes the Cast picker and stops discovery immediately.
- Live toggle `ON -> OFF` while casting disconnects cleanly (`stopRemotePlayback: true`), resumes local playback at `T_remote`, and surfaces `castDisabledResumedLocally` transient notice.
- Live toggle `OFF -> ON` re-enables the top-right Cast button immediately.

---

## 5. Glass Design System, Blur Budget & EN/FR Localization

- `PlayerBufferingIndicatorWidget` uses **0 `BackdropFilter` layers** and is reused in `PlayerCenterControlsWidget`, hidden-HUD `LiquidGlassPlayerHudWidget`, `PlayerLockedOverlayWidget`, and `PlayerLoadingOverlayWidget`.
- `PlayerCastDevicePickerSheetWidget` uses a single elevated Liquid Glass modal surface (`GlassSurfaceLevel.elevated`) with zero-blur `PlayerCastDeviceTileWidget` rows and `PlayerCastConnectedControlsWidget`.
- `PlayerCastAmbientCanvasWidget` renders `MediaArtworkSurfaceWidget` + `GlassReadabilityScrimWidget` + `"Casting to {deviceName}"` pill positioned in upper-center (`Alignment(0.0, -0.45)`).
- All user-facing strings (tooltips, picker states, Local Network permission guidance, Rescan, AirPlay, ambient status, notices, Settings flag title/description) added to both `app_en.arb` and `app_fr.arb` with zero hardcoded text.

---

## 6. Documentation & Architecture Decision Record

- Updated `README.md` in `openfin_core`, `openfin_connector_jellyfin`, `openfin_player`, `openfin_design_system`, `feature_settings`, `feature_player`, and `apps/openfin_mobile`.
- Recorded ADR-0011 at `docs/adr/0011-video-casting-architecture-chromecast-and-airplay.md`.

---

## 7. Targeted Test Plan

- **`openfin_core`**: `CastSessionState`, `UnsupportedPlayerCastService`, `GetJellyfinPlaybackInfoRequest` `profileTarget` equality/redaction.
- **`openfin_connector_jellyfin`**: `JellyfinCastDeviceProfileBuilder` (`googleCast` & `airPlay` profiles, bitrate/height caps), `DioJellyfinPlaybackService` profile routing, `JellyfinPlaybackInfoMapper` same-origin `api_key` on `transcodingUrl`.
- **`openfin_player`**: `MediaKitPlayerEngine` startup loading stability (no premature `loading -> paused` downgrade).
- **`openfin_design_system`**: `PlayerTopBarWidget` (Cast placement, PiP hidden during Cast), `PlayerBufferingIndicatorWidget`, `PlayerLockedOverlayWidget` buffering, `LiquidGlassPlayerHudWidget` hidden-HUD buffering with pass-through tap, `PlayerCastDevicePickerSheetWidget` (devices, empty + rescan, AirPlay, connected controls, Reduced Transparency), `PlayerCastAmbientCanvasWidget`.
- **`feature_player`**: `PlayerCastLoadRequestBuilder`, `PlayerSessionNotifier` Cast discovery/connect/Local↔Cast handoff/remote controls/live flag toggle/unexpected disconnect/app backgrounding/persistent `isAwaitingVideoLoad` buffering, `PlayerHudContractMapper` Cast mapping.
- **`apps/openfin_mobile`**: `MethodChannelPlayerCastService` HTTPS enforcement, error mapping, and event stream parsing.

---

## 8. Execution Order

1. `openfin_core` contracts, models, requests, service interface & fallback.
2. `openfin_connector_jellyfin` Cast profiles + `api_key` + `openfin_player` startup loading fix.
3. `openfin_design_system` buffering indicator, Cast HUD/picker/ambient widgets & HUD updates.
4. `feature_settings` + `feature_player` l10n, flag registration, builders, notifier orchestration, mapper, gesture overlay & page.
5. `apps/openfin_mobile` MethodChannel service, bootstrap wiring, Android Kotlin & iOS Swift bridges.
6. ADR-0011, archived spec, formatting, boundary verification, static analysis, and unit/widget tests.
