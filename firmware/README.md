# Serial bridge firmware (modified RFOXiA MultiNav Pro+ firmware)

**This is a modified build of the upstream RFOXiA firmware.** It is not an official RFOXiA release.

> **No warranty. Flash at your own risk.** These files are provided as is, without warranty of any kind. Flashing modified firmware can leave a module unusable until stock firmware is restored.

## Simian firmware (recommended)

Full source: https://github.com/revjmoney/simian-multinav-firmware

Simian MultiNav+ firmware adds these on top of upstream V2.5:

- **Voice relay channel:** a voice service (`0000ABD0`, write `ABD1`, notify `ABD2`) carrying up to 244 bytes per packet, relayed to the far module.
- **Module name:** 1 to 16 characters, advertised over Bluetooth. Default "RFOXiA BLE".
- **Access code:** default **696969**. The page or app sends it right after connecting (`0xC5` + 6 digits on the BConnection state characteristic). A wrong code, or none within 30 s, drops the link. No OS Bluetooth pairing is needed.
- **Serial bridge switch:** the UART chat bridge below is **on by default**. Turn it off (Settings tab, or `/bridge off`) to give CON4 back to stock 9600-baud debug output, for example to free it for a GPS receiver.
- **OLED status screen (optional):** a 0.96" SSD1306 (128x64, I2C 0x3C/0x3D) on CON3 is found at boot. It shows the module name, phone/PC state, the far module with signal bars, message counts and the last message. No screen, no change.
- **Breathing status LED (optional):** LED + 330 ohm to GND on CON3 EXTI8 (PB8). Breathes all the time, fading fully out to off, and blinks fast while chat or voice goes in or out. Saved on/off, default on, no restart needed. PB8 is the air-quality sensor's interrupt on RFOXiA's sensor board: switch the LED off if you fit that board.
- **Settings commands** on the same characteristic: `0xC1` + name, `0xC2` + code, `0xC3` + `0`/`1` (code on/off), `0xC4` (read settings), `0xC6` + `0`/`1` (serial bridge off/on), `0xC7` + `0`/`1` (LED off/on). Over serial: `/name`, `/pin`, `/security on|off`, `/bridge on|off`, and voice over the bridge: `/v <base64>` lines in, `VO> <base64>` lines out (the page does this in Serial mode)`, `/led on|off`, `/info`. Saving restarts the module, except the LED setting.

One firmware file covers both uses:

| File | What |
|---|---|
| [simian-multinav-v1.69.003.hex](simian-multinav-v1.69.003.hex) | Simian MultiNav+ firmware v1.69.003 (based on RFOXiA V2.5): adds voice over the serial bridge |
| [simian-multinav.patch](simian-multinav.patch) | The Simian changes as git patches on top of the bridge patch |

```
1431e5d972fe0c884750014b70c3d16994c71b5dd8b97382960597d807f2fcae  simian-multinav-v1.69.003.hex
```

**Status:** runs on a module, with the access code and Bluetooth chat confirmed from a PC. The LED pin and OLED code run on a module (checked over the ST-Link), but no screen or LED has been wired up yet. Not yet tested on hardware: voice over the voice channel, the module-to-module relay with this firmware, the serial side of the bridge, switching the bridge off, and a real OLED and LED.

Flash it the same way as below (`STM32_Programmer_CLI -c port=SWD -w simian-multinav-v1.69.003.hex -v -rst`). Flash both modules: the far link and voice relay expect the same firmware on both ends.

Licensing: the Simian additions are PolyForm Noncommercial 1.0.0 (see [../LICENSE](../LICENSE) and [../NOTICE.md](../NOTICE.md)); the upstream code stays Apache 2.0.

## Upstream

- Upstream source: https://github.com/RFOXiA/MultiNav-Pro-Long-Range-BLE-Module-Firmware-STM32WB07
- Base: commit `8d0b4729cf0123ba8fc6d761d6e939ad00c852ef` (`8d0b472`), tag **v2.5.0**.
- Upstream license: Apache License 2.0. Upstream has no NOTICE file. Trademarks are excluded from the license and the hardware design is proprietary. ST and ARM components keep their own terms.

## Files

| File | What |
|---|---|
| [rfoxia-uart-bridge-v2.5.hex](rfoxia-uart-bridge-v2.5.hex) | Bridge firmware, Intel HEX (the address is inside the file) |
| [rfoxia-uart-bridge-v2.5.bin](rfoxia-uart-bridge-v2.5.bin) | Bridge firmware, raw binary, load at **0x10040000** |
| [rfoxia-uart-bridge-v2.5.elf](rfoxia-uart-bridge-v2.5.elf) | Bridge firmware with debug symbols |
| [stock-v2.5-rebuilt.hex](stock-v2.5-rebuilt.hex) | Unmodified upstream V2.5, built with the same toolchain, for going back to stock |
| [uart-chat-bridge.patch](uart-chat-bridge.patch) | The source changes as a git patch against `8d0b472` (two commits, 10 files) |
| [build.sh](build.sh) | Command line build with Arm GNU Toolchain 13.3 |
| [rfoxia_serial_chat.py](rfoxia_serial_chat.py) | Small terminal chat client (Python 3 + pyserial) as a fallback for the web page |
| [../WIRING.md](../WIRING.md) | USB-serial adapter wiring, power warning and flashing |

SHA-256:

```
c1102daee902a19f79110b3266037ca1fcd0c8e45b5d589c981be0d2a0cabe87  rfoxia-uart-bridge-v2.5.hex
eea828c43ad0dbeacd001f2d3d904df707ed7ee5bea2186eb849b5a7efbcf8ea  rfoxia-uart-bridge-v2.5.bin
9dffdd5dc5d3e25fd96b5edf32d467c751a71f7ab4a16c60114c32692142e955  rfoxia-uart-bridge-v2.5.elf
a023d83d4190afc636f570ea74fa30913ef2bea7ccba43acea49272308b5084f  stock-v2.5-rebuilt.hex
```

## What changed

- **UART chat bridge** on **USART1**: **PB14 RX** and **PB15 TX**, on **CON4** (the GNSS connector). **115200 baud, 8N1**, no flow control. Stock firmware used the UART at 9600 baud for debug output only.
- Switched on by `CFG_UART_CHAT_BRIDGE` in `Core/Inc/app_conf.h` (1 = bridge, 0 = stock behaviour).
- New files `STM32_BLE/App/uart_chat_bridge.c` and `uart_chat_bridge.h`, plus small hooks in `main.c`, `usart.c`, `stm32wb0x_it.c`, `debug_log.c`, `chat_server_app.c`, `gatt_client_app.c` and `dual_role_manager.c`.
- Lines typed on the serial port are sent as chat to the linked far module, split into 50-byte chunks. Chat from the far module is printed as `RX> text`.
- **Commands:** `/status`, `/scan`, `/list`, `/link N`, `/drop`, `/debug on|off`, `/help`. A line starting with `//` sends a literal `/`.
- **Debug output is muted by default.** `/debug on` turns it on, and every debug or info line starts with `# `.
- **Boot banner:** `RFOXIA-BRIDGE v1 ready baud=115200 chunk=50 debug=off`.
- Bluetooth behaviour, GATT handles and advertising are unchanged, so a stock module can talk to a bridge module over the long-range link.
- **Modification notice:** the changed source files are provided as [uart-chat-bridge.patch](uart-chat-bridge.patch). Modified files in the patch carry the change; no full modified source files are included here.

**Status:** the bridge firmware runs on a module; the serial chat over CON4 itself is not yet tested on hardware.

## Build

1. Clone upstream and apply the patch:
   ```
   git clone https://github.com/RFOXiA/MultiNav-Pro-Long-Range-BLE-Module-Firmware-STM32WB07 fw
   cd fw
   git checkout 8d0b472
   git apply ../firmware/uart-chat-bridge.patch
   ```
2. Install **Arm GNU Toolchain 13.3.rel1** (arm-none-eabi) and put its `bin` folder on PATH, or set `TC` to that folder. GCC 14.2 fails on an ST cryptolib header.
3. Build:
   ```
   ./build.sh fw out-bridge
   ```
   This writes `fw.hex`, `fw.bin`, `fw.elf` and `fw.map` into `out-bridge`.
4. For a stock build from the patched tree: `./build.sh fw out-stock -DCFG_UART_CHAT_BRIDGE=0`.

You can also open the tree in STM32CubeIDE.

## Flash with an ST-Link

1. Screw the antenna on first.
2. Wire the ST-Link to CON1: SWDIO (PA2), SWCLK (PA3), GND and 3.3V, by the board labels.
3. Open STM32CubeProgrammer, choose **ST-LINK**, mode **Normal** (try "Under reset" if connect fails), and click **Connect**.
4. Open `rfoxia-uart-bridge-v2.5.hex` and click **Download**. If you use `rfoxia-uart-bridge-v2.5.bin` instead, set the start address to **0x10040000**.
5. Disconnect and power-cycle.

Command line:

```
STM32_Programmer_CLI -c port=SWD -w rfoxia-uart-bridge-v2.5.hex -v -rst
STM32_Programmer_CLI -c port=SWD -w rfoxia-uart-bridge-v2.5.bin 0x10040000 -v -rst
```

## Restore stock

Flash [stock-v2.5-rebuilt.hex](stock-v2.5-rebuilt.hex) the same way, or RFOXiA's official stock hex:
https://rfoxia.com/media/resources/multinav-pro/premium-ble-module/software-tools/BLE-firmware-hex-2-0.hex

After going back to stock, the UART is debug output at 9600 baud again.

## Terminal chat

```
pip install pyserial
python rfoxia_serial_chat.py COM5          (Windows)
python3 rfoxia_serial_chat.py /dev/ttyUSB0 (Linux)
```

Or use Serial mode on the [web page](https://revjmoney.github.io/rfoxia-chat/) in desktop Chrome or Edge.
