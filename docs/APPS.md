# Bundled Applications

## Core shell objects
- `Dendo My Computer`: wrapper around `pcmanfm computer:///`
- `Dendo Recycle Bin`: wrapper around `pcmanfm trash:///`
- `Dendo Run`: command-entry dialog backed by `zenity`
- `Dendo Control Panel`: folder of Dendo system utilities
- `Shut Down Dendows`: power, reboot, and logoff dialog backed by a restricted root helper

## Productivity and file tools
- `Dendo Explorer` -> `pcmanfm`
- `DendoPad` -> `mousepad`
- `DendoWrite` -> `abiword`, with fallback probing for `calligrawords` or `libreoffice --writer`
- `DendoPaint` -> `mtpaint`
- `DendoCalc` -> `galculator`
- `Dendo DOS Prompt` -> `xterm`

## Media and audio
- `Dendo Media Player` -> `mpv`
- `Dendo CD Player` -> `mpv` in audio-CD mode when `/dev/sr0` exists
- `Dendo Sound Recorder` -> thin `arecord` / `aplay` wrapper with a small dialog flow
- `Dendo Volume Control` -> `alsamixer` in a branded terminal launcher

## Games and accessories
- `Dendo Mines` -> `gnome-mines` or `gnomine`
- `Dendo Solitaire` -> `aisleriot` or `sol`
- `Dendo Clock` -> `xclock`

## Control panel utilities
- `Dendo System`: OS and storage information
- `Dendo Display`: `xrandr` inspection
- `Dendo Date and Time`: `timedatectl` inspection
- `Dendo Volume Control`: ALSA mixer

## Limitations
- `Dendo CD Player` is intentionally disabled when no virtual optical drive is attached.
- `Dendo Sound Recorder` requires an accessible recording input device.
- The appliance ships without a browser or internet-focused desktop apps in v1.
- Some wrapped applications keep their upstream window titles after launch; the shell-facing names remain Dendo-branded.
