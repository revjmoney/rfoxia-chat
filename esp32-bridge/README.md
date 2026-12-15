# Simian MultiNav+ ESP32 USB bridge

**Tested:** classic ESP32 (ESP32-D0WD-V3, WROOM-32 on a screw-terminal board) flashed and booting with its banner. Not yet tested with a module attached. The S3 and C3 builds compile but have not been run on hardware.

By Rev. J. Money / JMSCNC.

Turns an ESP32 dev board into the PC link and power supply for a MultiNav Pro+ module running the Simian firmware. It does the same job as an FT232 USB-serial adapter, and its 3.3 V regulator powers the module.

```
PC <-- USB --> ESP32 <-- UART 115200 8N1 --> module CON4 (PB14 RX / PB15 TX)
               ESP32 3V3 --> module VDD,  GND --> GND
```

The bridge passes bytes through unchanged, so the Simian page's **Serial** mode and any terminal at 115200 baud work as they do with an FT232. Wi-Fi and Bluetooth on the ESP32 stay off, which leaves the regulator for the module's transmit peaks. The LED breathes while idle and blinks fast on traffic in either direction.

## Wiring

| ESP32 board | Module (CON4, front view) |
|---|---|
| MOD_TX | **RX** (outer column, row 3) |
| MOD_RX | **TX** (outer column, row 2) |
| 3V3 | **VDD** (outer column, row 1) |
| GND | **GND** (outer column, row 4) |

| Board | MOD_RX | MOD_TX | LED |
|---|---|---|---|
| ESP32 DevKit / WROOM-32 (`esp32dev`) | GPIO16 (G16) | GPIO17 (G17) | GPIO2 |
| ESP32-S3 DevKitC (`esp32-s3`) | GPIO18 | GPIO17 | RGB GPIO48 |
| ESP32-C3 SuperMini / DevKitM (`esp32-c3`) | GPIO20 | GPIO21 | GPIO8 |

If the `RFOXIA-BRIDGE` banner from the module never shows, swap the two data wires.

Check the module's VDD reads about 3.3 V before you rely on it. Voice still runs over Bluetooth: the serial link carries text only.

## Flash

With [esptool](https://github.com/espressif/esptool), using the files from the release:

```
esptool --chip esp32 --port COM5 --baud 460800 write_flash 0x0 simian-esp32-bridge-esp32dev.bin
```

Use `--chip esp32s3` or `--chip esp32c3` for the other boards. Get the `.bin` files from [Releases](https://github.com/revjmoney/rfoxia-chat/releases/latest). Each `.bin` is a merged image that includes the bootloader and partition table, written at address 0.

## Build

```
pio run                       # all three boards
pio run -e esp32dev -t upload --upload-port COM5
```

## License

PolyForm Noncommercial 1.0.0. Commercial use needs a written license from Rev. J. Money / JMSCNC.
