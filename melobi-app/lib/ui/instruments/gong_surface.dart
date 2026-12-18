import 'package:flutter/painting.dart';

import '../../core/backend.dart';
import 'instrument_surface.dart';

/// Placeholder geometry: the whole picture maps to the canonical surface.
/// To be replaced with zones measured on the picture.
class GongSurface extends SimpleSurface {
  const GongSurface();

  @override
  InstrumentId get id => InstrumentId.gong;

  @override
  Size get imageSize => const Size(1280, 720);
}
