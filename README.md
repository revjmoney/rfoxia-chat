<p align="center"><img src="simian-logo.svg" alt="Simian MultiNav+ logo: two baby Yagis with laser beams, a talking face and a Wi-Fi robot" width="120"></p>

# Simian MultiNav+ by Rev. J. Money / JMSCNC

Made by Rev. J. Money / JMSCNC: [jmscnc.com](https://jmscnc.com) | [X @StunGod](https://x.com/StunGod) | [GitHub](https://github.com/revjmoney) | [Source repo](https://github.com/revjmoney/rfoxia-chat)

Chat, GPS tracking, push-to-talk voice and control for **RFOXiA MultiNav Pro+** long-range BLE modules. It runs in Chrome on PC and Android, and as an Android app. It talks to a module over Bluetooth, or over USB serial through a module running the UART bridge firmware.

- **Live page:** https://revjmoney.github.io/rfoxia-chat/
- **Android app and firmware downloads:** [Releases](https://github.com/revjmoney/rfoxia-chat/releases/latest) (current version **v1.69.003**: Android, Windows, macOS and Linux apps, firmware, ESP32 bridge, case)

## Links

| What | Where |
|---|---|
| Live web page (PC and Android Chrome). Install it as an app: Chrome or Edge → Install, or Settings → Install app | https://revjmoney.github.io/rfoxia-chat/ |
| Page, docs, case and ready-built downloads | https://github.com/revjmoney/rfoxia-chat |
| Android app and firmware downloads | https://github.com/revjmoney/rfoxia-chat/releases/latest |
| Full firmware source | https://github.com/revjmoney/simian-multinav-firmware |
| ESP32 USB bridge (power + PC link for a module) | [esp32-bridge/](esp32-bridge/) |
| Upstream RFOXiA firmware | https://github.com/RFOXiA/MultiNav-Pro-Long-Range-BLE-Module-Firmware-STM32WB07 |
| RFOXiA | https://rfoxia.com/ |

## Screenshots

| Chat | GPS telemetry | Compass and track map |
|---|---|---|
| ![Chat tab with channels, quick buttons, voice and a map pin](docs/screenshots/desktop-chat.jpg) | ![GPS tab with link RSSI, packet loss and distance](docs/screenshots/desktop-gps.jpg) | ![Compass arrow to the far module and the track map](docs/screenshots/desktop-compass-map.jpg) |

| Settings | Android app | Android icon |
|---|---|---|
| ![Settings tab with module name, code and voice options](docs/screenshots/desktop-settings.jpg) | ![The Android app on a Galaxy phone](docs/screenshots/android-app-chat.jpg) | ![The launcher icon](docs/screenshots/android-launcher-icon.jpg) |

The desktop screenshots use simulated demo messages and positions so every panel has something in it.

## Features

- **Chat** through the local module to the far module, with the 50-byte counter, splitting of longer messages and delivery receipts.
- **Channels** as tags (`#ops`, `#fun`, your own): filter the view and pick where to send. Both ends still receive everything, so channels are labels, not privacy.
- **Emoji** picker and `:shortcodes:`, **quick buttons** (OK, On my way, Come back, Wait, Need help), **share location** as a map pin, and **SOS** with your position (hold for 1 s).
- **Push-to-talk voice**: Opus recorded in the browser and sent as binary frames, over the module's voice channel on Simian firmware, or split into chat messages on stock firmware.
- **GPS telemetry**: your phone's position goes to the far module every 1 to 30 s. Both ends log position, link RSSI, distance, packet loss and the module's sensors, and download the log as CSV.
- **Compass** pointing at the far module with distance, an offline **track map** of both paths, and a **range-test** mode with round-trip times and an RSSI-vs-distance chart.
- **Alerts**: vibration, beep and system notifications when a message arrives in the background.
- **Link control**: scan for far modules, link to one, drop the link, and see the link state.
- **Module settings** (Simian firmware): change the module's name and access code, and switch the serial bridge on CON4 on or off.
- **Control**: joystick and motor pad for the module's motor service. **Console**: raw commands, GATT services and a hex log.

## Getting started

1. **PC:** open the [live page](https://revjmoney.github.io/rfoxia-chat/) in Chrome or Edge, pick Bluetooth, and click **Connect module**.
2. **Android:** either open the live page in Chrome, or install the app from [Releases](https://github.com/revjmoney/rfoxia-chat/releases/latest). The app keeps the link, GPS and voice running with the screen off.
3. Close the official phone app first: a module accepts one phone or PC at a time.
4. On the **Link** tab, scan and link to the far module. Then chat on the **Chat** tab, or start GPS on the **GPS & sensors** tab.

Web Bluetooth and Web Serial need a secure page, which the live HTTPS page is.

## Module access code (Simian firmware)

Modules running Simian firmware only accept a phone or PC that knows the module's access code. The default code is **696969**; change it on the **Settings** tab.

- The page and the app send the code right after connecting. There's no pairing in Windows or Android Bluetooth settings.
- A wrong code, or no code within 30 s, and the module drops the link. The page then asks for the code and saves it.
- The link between the two modules isn't protected by the code yet.

## Firmware

[firmware/](firmware/) holds builds and patches of the upstream RFOXiA firmware (V2.5):

- **Simian firmware v1.69.003:** one file with the voice relay channel (also over the USB serial bridge) (up to 244 bytes per packet), a changeable module name, the access code, the UART chat bridge, an optional 0.96" OLED status screen and an optional breathing status LED. It's attached to each [release](https://github.com/revjmoney/rfoxia-chat/releases/latest).
- **UART chat bridge:** 115200 baud on USART1, PB14 RX and PB15 TX on CON4, for a PC without Bluetooth through a USB-serial adapter. On by default; switch it off on the Settings tab to free CON4 (for example for a GPS receiver).

See [firmware/README.md](firmware/README.md) for how to build, how to flash with an ST-Link, and how to go back to stock.

No warranty. Flash at your own risk. Tested only on my own hardware.

## Desktop apps

Windows, macOS and Linux builds are on the [release page](https://github.com/revjmoney/rfoxia-chat/releases/latest). They are the same page in their own window, with Bluetooth and USB serial built in. They are not code-signed yet:

- **Windows:** unzip, run `Simian MultiNav+.exe`. If SmartScreen appears: **More info → Run anyway**.
- **macOS:** unzip, then right-click the app → **Open** the first time.
- **Linux:** `chmod +x` the AppImage and run it.

No download at all: open the live page in Chrome or Edge and choose **Install** (or Settings → Install app).

## Wiring

**ESP32 instead of an FT232:** the [ESP32 USB bridge](esp32-bridge/) powers the module from its 3.3 V regulator and links it to the PC over USB. Builds for the classic ESP32, S3 and C3 are in the release.


[WIRING.md](WIRING.md) shows how to wire a USB-serial adapter (an FT232RL set to 3.3 V works well) to the module, with a [diagram](wiring-diagram.svg). It includes the power warning: the 3.3 V pins of most USB-serial adapters are too weak for transmit peaks of about 100 mA or more, so use a proper 3.3 V supply.

## Case

[case/](case/) has a 3D-printable snap-together case: base, lid and a snap-in cover for the programming port. It prints in one color with no supports (base floor down, lid and cover face down). Only two holes: the SMA antenna and the ST-Link programming port. Inside: a bay for a 1S LiPo under the board and mounting pegs for the 0.96" OLED behind a window in the lid. Open it with a flathead or knife tip in the notch on either side. Edit [simian-case.scad](case/simian-case.scad) in OpenSCAD; the connector positions marked `CHECK` are from photos, so measure your board first. Outside: 48.8 x 56.8 x 32 mm.

![Case preview](docs/screenshots/case-preview.png)

## Support

If this tool is useful, you can support the work:

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-revjmoney-FFB638?logo=buymeacoffee&logoColor=black)](https://buymeacoffee.com/revjmoney)

- Buy Me a Coffee: https://buymeacoffee.com/revjmoney
- Patreon: https://www.patreon.com/cw/jmscnc
- Cash App: https://cash.app/$jms843

## Powered by RFOXiA

This tool works with RFOXiA MultiNav Pro+ modules and their firmware.

- RFOXiA: https://rfoxia.com
- RFOXiA Club: https://club.rfoxia.com
- DevHub: https://rfoxia.com/devhub/
- Firmware source: https://github.com/RFOXiA/MultiNav-Pro-Long-Range-BLE-Module-Firmware-STM32WB07

This is an independent community tool, not made or endorsed by RFOXiA.

## Credits

By Rev. J. Money / JMSCNC. Based on RFOXiA's MultiNav Pro+ firmware and hardware.

## License

Copyright (c) 2026 Rev. J. Money / JMSCNC. The page, app, firmware patches and docs are licensed under the **PolyForm Noncommercial License 1.0.0**, see [LICENSE](LICENSE). Noncommercial use is free. **Commercial use, including selling or bundling it, needs a separate license from Rev. J. Money / JMSCNC**: ask via [jmscnc.com](https://jmscnc.com). The upstream RFOXiA firmware the patches apply to stays Apache 2.0; see [NOTICE.md](NOTICE.md).
