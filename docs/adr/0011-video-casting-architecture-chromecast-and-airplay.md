# ADR-0011: Video Casting Architecture (Chromecast & AirPlay)

## Status
Accepted

## Context
Openfin's fullscreen video player (`feature_player`) plays Jellyfin movies and TV series locally via `media_kit` (`libmpv`) wrapped behind `openfin_core`'s pure-Dart `OpenfinPlayerEngine` contract. Users need first-class video casting to **Chromecast / Google Cast** receivers (Android & iOS) and **Apple AirPlay** receivers (iOS) directly from a top-right Cast button in the player HUD, while preserving:

1. **Strict Monorepo Layering**: `openfin_core` remains 100% pure Dart, `openfin_design_system` remains domain-agnostic, `feature_player` never imports platform SDKs or connectors directly, and all platform SDK bindings live strictly inside `apps/openfin_mobile`.
2. **ADR-0005 HTTPS-Only Transport**: Cleartext `http://` streams must never be sent to Cast receivers; same-origin HTTPS `api_key` parameters must be appended to HLS transcoding URLs so stateless receivers can authenticate without custom HTTP headers.
3. **Profile-Aware Jellyfin Negotiation**: Remote receivers (Google Cast Default Media Receiver `CC1AD845` and Apple AirPlay `AVPlayer`) cannot decode MKV/DTS/TrueHD/ASS/PGS streams that local `libmpv` Direct Plays natively.
4. **Live Feature Flag Governance**: Casting must be controlled by a permanent dependent capability flag (`player.feature.cast`, depending on `capability.player.enabled`) that hot-toggles cleanly at runtime, including disconnecting active sessions and resuming locally at `T_remote` when toggled off.
5. **Continuous Zero-Blur Buffering Feedback**: Loading and buffering states (including local stream startup, quality/version switches, and Cast handoffs) must remain visible in the center of the player even when the HUD auto-hides or Control Lock is active, without violating the `<= 2` `BackdropFilter` GPU blur budget.

## Decision
1. **Pure-Dart Core Contract (`openfin_core`)**:
   - Introduce `PlayerCastService` and `UnsupportedPlayerCastService` backed by typed `BaseRequest` / `BaseResult` contracts (`CheckCastSupportRequest`, `StartCastDiscoveryRequest`, `StopCastDiscoveryRequest`, `ConnectCastDeviceRequest`, `DisconnectCastSessionRequest`, `LoadCastMediaRequest`, `CastPlaybackCommandRequest`, `CastSeekRequest`, `CastSetVolumeRequest`, `CastSelectTracksRequest`, `OpenAirPlayRoutePickerRequest`) and immutable domain models (`CastSessionState`, `CastDeviceDescriptor`, `CastSubtitleTrackDescriptor`, `CastProtocolType`, `CastConnectionState`, `CastPlaybackStatus`).
   - Add `JellyfinPlaybackProfileTarget` (`libmpv`, `googleCast`, `airPlay`) to `GetJellyfinPlaybackInfoRequest` (defaulting to `libmpv` for backward compatibility).
   - Register `FeatureFlagIds.playerFeatureCast = 'player.feature.cast'` and structured Cast error codes (`OpenfinErrorCodes.playerCast*`).

2. **Profile-Aware Connector Negotiation (`openfin_connector_jellyfin`)**:
   - Add `JellyfinCastDeviceProfileBuilder` producing conservative Direct Play + HLS transcoding + external WebVTT `DeviceProfile` JSON maps for `googleCast` and `airPlay` while honoring optional `maxStreamingBitrate` and `maxVideoHeight` caps (`#35`).
   - Append same-origin HTTPS `api_key` to `transcodingUrl` in `JellyfinPlaybackInfoMapper` when missing so Cast receivers authenticate HLS playlists cleanly.

3. **Zero-Blur Design System Primitives (`openfin_design_system`)**:
   - Extract `PlayerBufferingIndicatorWidget` (0 `BackdropFilter` layers) reused across `PlayerCenterControlsWidget`, hidden-HUD `LiquidGlassPlayerHudWidget`, `PlayerLockedOverlayWidget`, and `PlayerLoadingOverlayWidget`.
   - Add `PlayerHudCastData`, `PlayerCastDeviceProtocol`, `PlayerCastDeviceItemData`, `PlayerCastDeviceTileWidget`, `PlayerCastConnectedControlsWidget`, `PlayerCastDevicePickerSheetWidget`, and `PlayerCastAmbientCanvasWidget`.
   - Place the Cast round icon button at the far top-right corner of `PlayerTopBarWidget` and hide Picture-in-Picture while casting.

4. **Unified Session State Machine (`feature_player`)**:
   - Route `PlayerSessionNotifier` playback, seek, scrub, remote volume, audio/subtitle switching, quality/version switching (`#35`), Skip Segments, Previous/Next Episode, Up Next, and Jellyfin `Playing`/`Progress`/`Stopped` telemetry transparently across local and remote Cast sessions.
   - Track `isAwaitingVideoLoad` alongside `MediaKitPlayerEngine`'s startup-ready guard to eliminate dead-gap spinner flicker when the HUD auto-hides during stream initialization.
   - Suppress auto-PiP and local background pause while casting so remote playback continues uninterrupted when the mobile app is backgrounded.

5. **Native Platform Bridges (`apps/openfin_mobile`)**:
   - Wire `MethodChannelPlayerCastService` over `com.openfin.openfin_mobile/cast` (`MethodChannel`) and `com.openfin.openfin_mobile/cast_events` (`EventChannel`).
   - **Android**: Upgrade `MainActivity` to `FlutterFragmentActivity`, register `OpenfinCastOptionsProvider` (`CC1AD845`), and implement `OpenfinCastBridge.kt` using `play-services-cast-framework` and `androidx.mediarouter`.
   - **iOS**: Implement `OpenfinCastBridge.swift` supporting native AirPlay (`AVRoutePickerView`, `AVAudioSession`, `AVPlayer` external playback) and conditional `#if canImport(GoogleCast)` Google Cast SDK integration, with `NSLocalNetworkUsageDescription` and `NSBonjourServices` in `Info.plist`.

## Consequences
### Positive
- Zero third-party Cast SDK leakage into `openfin_core`, `openfin_design_system`, or `feature_player`; desktop/web/TV shells and headless tests automatically fall back to `UnsupportedPlayerCastService`.
- Seamless Local ↔ Cast handoff at exact playback timestamps with automatic rollback/local resume on connection errors, unexpected disconnects, or live feature-flag disablement.
- Continuous, accessible, zero-blur buffering feedback across visible, hidden, and locked HUD states.

### Trade-offs & Follow-Ups
- Google Cast on iOS requires linking the `GoogleCast` CocoaPods/SPM binary in Xcode release configurations; without it, iOS builds compile cleanly and deliver native AirPlay out of the box via `#if canImport(GoogleCast)`.
- Hardware volume button interception during background Cast sessions can be enhanced in a future platform shell iteration if desired.
