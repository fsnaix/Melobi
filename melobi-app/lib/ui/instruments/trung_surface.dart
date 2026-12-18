import 'package:flutter/painting.dart';

import '../../core/backend.dart';
import 'instrument_surface.dart';

/// Placeholder geometry: the whole picture maps to the canonical surface.
/// To be replaced with zones measured on the picture.
class TrungSurface extends SimpleSurface {
  const TrungSurface();

  @override
  InstrumentId get id => InstrumentId.trung;

  @override
  Size get imageSize => const Size(1280, 1280);
}
