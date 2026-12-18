# Tools

`tool/prepare_instruments.py` converts the instruments in `../Melobi/` (the `.sfz` files and their WAV samples) to FLAC and writes them to `assets/instruments/`. Run it once after cloning, and again if the Max samples change. It needs `ffmpeg`.

```bash
tool/prepare_instruments.py        # 16-bit (default)
tool/prepare_instruments.py 24     # 24-bit, larger
```

The output is not committed (`assets/instruments/` is gitignored), and the app will not build its asset bundle without it.

## Running on a Mac (sound is muted)

```bash
flutter run -d macos
```

`flutter run -d macos` needs no emulator. **Sound is muted by default on macOS**: the engine is opened with no audio device (`SfizzEngine.openOffline()`), so nothing is ever played while you work on the UI. The start-up log says `[melobi] SOUND MUTED` or `[melobi] SOUND LIVE`. The switch lives in `lib/core/audio/dev_mute.dart`. To hear sound on a Mac:

```bash
flutter run -d macos --dart-define=MELOBI_SOUND=true
```

Android and iOS always play sound. The macOS build bundles `packages/sfizz_engine/macos/libsfizz_engine.dylib` (arm64, from `tool/build_native.sh host`).
