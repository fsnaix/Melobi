import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/backend.dart';

/// All persisted app settings. A plain [ChangeNotifier]: no extra dependency,
/// and screens rebuild through [SettingsScope].
class SettingsStore extends ChangeNotifier {
  SettingsStore._(this._prefs);

  static Future<SettingsStore> load() async =>
      SettingsStore._(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  // Ranges follow the matching Max controls where known.
  static const tempoMin = 40, tempoMax = 200;
  static const levelMax = 127;
  static const supportedLanguages = ['vi', 'en'];

  String get language {
    final v = _prefs.getString('language');
    return supportedLanguages.contains(v) ? v! : 'vi';
  }

  int get tempo => _prefs.getInt('tempo') ?? 100;
  int get key => _prefs.getInt('key') ?? 0;
  ScaleId get scale {
    final i = _prefs.getInt('scale') ?? 0;
    return ScaleId.values[i.clamp(0, ScaleId.values.length - 1)];
  }

  int get reverb => _prefs.getInt('reverb') ?? 30;
  int get master => _prefs.getInt('master') ?? 100;
  String get maxHost => _prefs.getString('maxHost') ?? '';

  bool freeScale(InstrumentId id) =>
      _prefs.getBool('freeScale.${id.name}') ?? false;
  bool hintSeen(InstrumentId id) =>
      _prefs.getBool('hintSeen.${id.name}') ?? false;

  Future<void> setLanguage(String v) => _set('language', v);
  Future<void> setTempo(int v) => _set('tempo', v.clamp(tempoMin, tempoMax));
  Future<void> setKey(int v) => _set('key', v.clamp(0, 11));
  Future<void> setScale(ScaleId v) => _set('scale', v.index);
  Future<void> setReverb(int v) => _set('reverb', v.clamp(0, levelMax));
  Future<void> setMaster(int v) => _set('master', v.clamp(0, levelMax));
  Future<void> setMaxHost(String v) => _set('maxHost', v.trim());
  Future<void> setFreeScale(InstrumentId id, bool v) =>
      _set('freeScale.${id.name}', v);
  Future<void> markHintSeen(InstrumentId id) =>
      _set('hintSeen.${id.name}', true);

  // --- PIN (stored as salted SHA-256, never in clear) ---

  bool get hasPin => _prefs.getString('pinHash') != null;

  static String _hash(String salt, String pin) =>
      sha256.convert('$salt:$pin'.codeUnits).toString();

  Future<void> setPin(String pin) async {
    final rnd = Random.secure();
    final salt = List.generate(
      16,
      (_) => rnd.nextInt(256),
    ).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await _prefs.setString('pinSalt', salt);
    await _prefs.setString('pinHash', _hash(salt, pin));
    notifyListeners();
  }

  bool verifyPin(String pin) {
    final salt = _prefs.getString('pinSalt');
    final hash = _prefs.getString('pinHash');
    return salt != null && hash != null && _hash(salt, pin) == hash;
  }

  Future<void> _set(String k, Object v) async {
    switch (v) {
      case bool b:
        await _prefs.setBool(k, b);
      case int i:
        await _prefs.setInt(k, i);
      case String s:
        await _prefs.setString(k, s);
    }
    notifyListeners();
  }
}
