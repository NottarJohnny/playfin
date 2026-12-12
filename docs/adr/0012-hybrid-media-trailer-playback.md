# ADR-0012 — Hybrid Media Detail Trailer Playback & Jellyfin Watch-Status Invariance

- **Status:** Accepted
- **Date:** 2026-12-12
- **Issue:** [#39 — Media Detail Trailers: Ambient Background Preview & Fullscreen Watch Trailer](https://github.com/NottarJohnny/Openfin/issues/39)

---

## Context

Movie and TV Series detail views across **Catalogue** (Seerr) and **Library** (Jellyfin) previously displayed only static `16:9` backdrops. Adding cinematic in-app trailer previews and a fullscreen **Watch Trailer** experience introduces three architectural tensions:

1. **YouTube Chrome & Immersion:** Embedding a WebView / YouTube iframe player introduces third-party overlays, branding, ads, tap-stealing controls, and broken Glassmorphism blur composition.
2. **Adaptive HD YouTube Streams & Provider Restrictions:** Modern YouTube streams frequently serve high-definition (`720p` / `1080p`) video and audio as separate adaptive elementary streams (`videoOnly` + `audioOnly`), while some videos are age-restricted, geo-blocked, private, or rate-limited.
3. **Jellyfin Watch-Status Invariance:** Playing a server-hosted Jellyfin Local Trailer must never mutate the parent Movie or Series watched/unwatched status, resume position, or *Continue Watching* presence.

---

## Decision

1. **Hybrid Native Stream Extraction (`youtube_explode_dart` + `media_kit`):**
   - `packages/openfin_player` implements `YoutubeExplodeTrailerStreamResolverService` behind `openfin_core`'s pure-Dart `TrailerStreamResolverService` contract, keeping all feature packages 100% decoupled from `youtube_explode_dart` and `media_kit`.
   - For Jellyfin server-hosted Local Trailers (`MediaTrailerOrigin.jellyfinLocal`), `DioJellyfinMediaDetailService.getLocalTrailers` resolves direct HTTPS stream URLs (`Videos/{trailerId}/stream?Static=true`) and `YoutubeExplodeTrailerStreamResolverService` passes them straight through.
   - For remote YouTube trailers (`MediaTrailerOrigin.youtube`), the resolver prefers a `>= 720p` muxed stream first, then adaptive `videoOnly` (`<= maxVideoHeight`) paired with the best `audioOnly` stream (wired to `libmpv`'s `audio-files` property in `MediaKitPlayerEngine.openMedia`, and cleared to `''` on regular movie/episode opens), and finally the best available muxed fallback.
2. **Tiered Failure Fallbacks:**
   - **Ambient Detail Header (`AmbientTrailerPlaybackController`):** Any resolution, restriction, network, or decoder failure aborts silently, disposes the engine, hides the circular Mute/Unmute toggle, and preserves the static `16:9` backdrop with zero error banners, toasts, or layout shifts.
   - **Fullscreen Watch Trailer (`TrailerPlayerPage` + `TrailerPlayerSessionNotifier`):** Resolution or restriction failures present a localized Liquid Glass error recovery card offering **Retry**, conditional **Open Externally** (via `ExternalUrlLauncherService` / `url_launcher` for remote YouTube trailers), conditional **Open Settings** (for Jellyfin `401`/`403` errors), and **Close**.
3. **Structural Jellyfin Watch-Status Invariance:**
   - Neither `AmbientTrailerPlaybackController` nor `TrailerPlayerSessionNotifier` imports, injects, or invokes `JellyfinPlaybackService`.
   - `POST Sessions/Playing`, `POST Sessions/Playing/Progress`, and `POST Sessions/Playing/Stopped` are compile-time unreachable from all trailer playback paths.
4. **Glass GPU Blur Budget (`<= 2` Stacked `BackdropFilter` Layers):**
   - `MediaDetailAmbientHeaderWidget` adds **0** extra `BackdropFilter` layers over the live video surface (`GlassReadabilityScrimWidget` is a `LinearGradient`; `MediaDetailMuteToggleWidget` sets `enableBlur: false`).

---

## Consequences

- **Positive:** Seamless Dark Cinema + Liquid Glass trailer experience across mobile, tablet, and Master-Detail layouts with zero YouTube iframe chrome, zero Jellyfin watch-status corruption, deterministic unit testing via `YoutubeStreamManifestGateway`, and full runtime hot-toggling via `capability.detail.trailers` and `detail.feature.background_trailer_autoplay`.
- **Trade-offs:** Third-party YouTube stream extraction depends on upstream YouTube page/manifest structure and may fail on restricted videos; tiered silent ambient fallback + fullscreen **Open Externally** fallback mitigates this gracefully without degrading detail screens.
