# GxRat (`gx_aclipper.lv2`) — Standalone Build + MODEP GUI

Standalone LV2 source package for Guitarix's **GxRat** asymmetric clipper distortion (`gx_aclipper.lv2`), bundled with `zita-resampler` and a custom ProCo RAT-inspired **MODEP / MODGUI** interface.

No full Guitarix checkout, Waf, X11, GTK, or Cairo dependencies are required.

## Build & Install on Raspberry Pi 400 (MODEP / Patchbox OS)

1. Install build tools and LV2 headers (if not already installed):

   ```bash
   sudo apt update
   sudo apt install -y build-essential lv2-dev
   ```

2. Unzip, build, and install into `/usr/modep/lv2/gx_aclipper.lv2`:

   ```bash
   unzip gx_aclipper-modep-src.zip
   cd gx_aclipper-modep
   make -j4
   sudo make install-restart
   ```

   *(If you prefer a different LV2 directory, run `sudo make install INSTALL_DIR=/usr/lib/lv2` and then `sudo systemctl restart modep-mod-ui`.)*

3. Hard-refresh the MODEP web UI (`Ctrl+Shift+R`) and search for **GxRat** under Distortion.

## Controls

| Knob / Switch | LV2 Port | Range | Default |
| --- | --- | --- | --- |
| **DISTORTION** | `DRIVE` (index 2) | `0.0` – `1.0` | `0.3` |
| **FILTER** | `TONE` (index 4) | `0.0` – `1.0` | `0.5` |
| **VOLUME** | `LEVEL` (index 3) | `-20.0` – `12.0` dB | `-7.0` |
| **Footswitch / LED** | `BYPASS` (`lv2:enabled`, index 5) | `0` / `1` | `1` (Enabled) |

## License

Original Guitarix DSP & LV2 plugin sources are copyright the Guitarix project / Hermann Meyer / Andreas Degert (GPL-2.0-or-later) and `zita-resampler` by Fons Adriaensen (GPL-3.0-or-later).
