# Tools

`tool/prepare_instruments.py` converts the instruments in `../Melobi/` (the `.sfz` files and their WAV samples) to FLAC and writes them to `assets/instruments/`. Run it once after cloning, and again if the Max samples change. It needs `ffmpeg`.

```bash
tool/prepare_instruments.py        # 16-bit (default)
tool/prepare_instruments.py 24     # 24-bit, larger
```

The output is not committed (`assets/instruments/` is gitignored), and the app will not build its asset bundle without it.
