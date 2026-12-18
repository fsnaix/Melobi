import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// DEVELOPMENT MUTE.
///
/// On macOS the app opens the sound engine with no audio device at all, so
/// running it on a desktop never makes a noise. Everything else still runs
/// (instruments load, notes are scheduled); the audio is just not played.
///
/// Turn sound on for a macOS build with:
///   flutter run -d macos --dart-define=MELOBI_SOUND=true
///
/// Android and iOS always play sound.
const bool melobiSoundRequested =
    bool.fromEnvironment('MELOBI_SOUND', defaultValue: false);

/// True when the engine must open without an audio device.
bool get melobiSoundMuted => Platform.isMacOS && !melobiSoundRequested;

/// Logs, once at start-up, whether sound is live or muted.
void logSoundMode() {
  debugPrint(melobiSoundMuted
      ? '[melobi] SOUND MUTED (macOS dev default). '
          'Use --dart-define=MELOBI_SOUND=true to hear it.'
      : '[melobi] SOUND LIVE.');
}
