import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openfin_core/openfin_core.dart';

/// Overridable Riverpod provider supplying the active [PlayerCastService]
/// implementation (overridden in `apps/openfin_mobile` with
/// `MethodChannelPlayerCastService`).
///
/// Defaults to [UnsupportedPlayerCastService] on platforms without native
/// Chromecast/AirPlay bridges and in headless tests.
final playerCastServiceProvider = Provider<PlayerCastService>((Ref ref) {
  return const UnsupportedPlayerCastService();
});
