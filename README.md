<p align="center"><img src="jmscnc-logo.png" alt="JMSCNC monkey logo" width="72"></p>

# Simian MultiNav+ by Rev. J. Money / JMSCNC

Made by Rev. J. Money / JMSCNC: [jmscnc.com](https://jmscnc.com) | [X @StunGod](https://x.com/StunGod) | [GitHub](https://github.com/revjmoney) | [Source repo](https://github.com/revjmoney/rfoxia-chat)


Browser chat and control tools for RFOXiA MultiNav Pro+ long-range BLE modules, plus a serial bridge firmware mod that lets a desktop without Bluetooth chat through a module over a USB-serial adapter.

Live page: https://revjmoney.github.io/rfoxia-chat/

## Web page

The [live page](https://revjmoney.github.io/rfoxia-chat/) is [index.html](index.html). It is a browser chat and control page that talks to a module over Web Bluetooth, or over Web Serial to a module running the UART chat bridge firmware. Use Chrome or Edge on desktop.

- Chat with the far module through the local module, with the 50-byte message counter, splitting of longer messages, and delivery receipts.
- Scan for far modules, show them as a list with name, address and RSSI, link to one, and drop the far link.
- Show the module's link state by name.
- Bluetooth mode also reads the local module's sensor service, can send sensor view commands, and has a joystick and motor control pad (arrows, shapes, modes, toggles and a draggable knob) that sends codes to the motor characteristic.
- Serial mode maps the same buttons to the bridge commands and keeps module debug lines in a separate pane.

Open the live page, pick Bluetooth or Serial at the top, and connect. Web Bluetooth and Web Serial need a secure page, which the live HTTPS page is. Close the official phone app before connecting from the PC, because the module accepts one phone or PC at a time.

## Serial bridge firmware

[firmware/](firmware/) holds a modified build of the upstream RFOXiA firmware (V2.5, Apache 2.0; our changes are PolyForm Noncommercial) that turns the module's UART into a chat link: 115200 baud on USART1, PB14 RX and PB15 TX on CON4. It includes the bridge images, a stock image for going back, the source patch, a build script and a terminal chat client. See [firmware/README.md](firmware/README.md) for what changed, how to build, how to flash with an ST-Link, and how to restore stock.

No warranty. Flash at your own risk. Tested only on my own hardware.

## Wiring

[WIRING.md](WIRING.md) shows how to wire a USB-serial adapter to the module, with a [diagram](wiring-diagram.svg). It includes the power warning: the 3.3V pins of most USB-serial adapters are too weak for transmit peaks of about 100 mA or more, so use a proper 3.3V supply.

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

## License

Copyright (c) 2026 Rev. J. Money / JMSCNC. The page, app, firmware patches and docs are licensed under the **PolyForm Noncommercial License 1.0.0**, see [LICENSE](LICENSE). Noncommercial use is free. **Commercial use, including selling or bundling it, needs a separate license from Rev. J. Money / JMSCNC**: ask via [jmscnc.com](https://jmscnc.com). The upstream RFOXiA firmware the patches apply to stays Apache 2.0; see [NOTICE.md](NOTICE.md).
