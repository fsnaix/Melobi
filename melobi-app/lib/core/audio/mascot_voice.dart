import 'dart:io';

import 'package:flutter/services.dart';

/// Spoken lines: Melobi the mascot (and the players' offer of help), read by
/// a soft northern (Hà Nội) female voice in Vietnamese, and the same voice in
/// English. Recorded once with `art/voice.py` and shipped as FLAC in
/// `assets/voice/<lang>/<key>.flac`; the keys are the l10n keys of the lines.
abstract interface class MascotVoice {
  /// Speaks line [key] in [lang] ('vi' or 'en'), cutting off any line still
  /// being spoken. Unknown lines are silent.
  void say(String lang, String key);

  /// The voice the app uses, if sound is up (set in `main`).
  static MascotVoice? instance;
}

/// The recorded lines and the sampler file that plays them: one key per line.
class VoiceLines {
  static const keys = [
    'mascotHello',
    'mascotDrag',
    'mascotPlay',
    'mascotTouch',
    'playerNeedHelp',
    'playerShowWhere',
    'factBau',
    'factTranh',
    'factSao',
    'factTrung',
    'factTrong',
    'factGong',
  ];
  static const langs = ['vi', 'en'];

  /// The MIDI note that plays a line.
  static int? note(String lang, String key) {
    final l = langs.indexOf(lang), k = keys.indexOf(key);
    if (l < 0 || k < 0) return null;
    return 36 + l * 24 + k;
  }

  /// Copies the lines out of the app into [dir] and writes `voice.sfz`.
  /// Returns its path, or null when no line is bundled.
  static Future<String?> write(Directory dir, {AssetBundle? bundle}) async {
    final b = bundle ?? rootBundle;
    await dir.create(recursive: true);
    final regions = StringBuffer();
    for (final lang in langs) {
      for (final key in keys) {
        final name = '${lang}_$key.flac';
        try {
          final data = await b.load('assets/voice/$lang/$key.flac');
          await File('${dir.path}/$name').writeAsBytes(
              data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
        } catch (_) {
          continue; // not recorded (yet): that line stays silent
        }
        regions.writeln('<region> sample=$name key=${note(lang, key)}');
      }
    }
    if (regions.isEmpty) return null;
    final sfz = File('${dir.path}/voice.sfz');
    // One line at a time; a new line cuts the old one off quickly.
    await sfz.writeAsString('<global> loop_mode=one_shot polyphony=1 '
        'ampeg_release=0.08\n$regions');
    return sfz.path;
  }
}
