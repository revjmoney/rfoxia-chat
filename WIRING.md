# Wiring: module on a USB-serial adapter

For the [serial bridge firmware](firmware/README.md). Nothing here has been tested on hardware. Flash at your own risk.

![Wiring diagram](wiring-diagram.svg)

## Diagram

```
                          +----------------------------+
                          |   RFOXiA MultiNav Pro+     |
                          |                            |
   ST-Link V2             |  CON1 (ST-Link header)     |
   SWDIO  ----------------+-- SWDIO (PA2)              |
   SWCLK  ----------------+-- SWCLK (PA3)              |
   GND    ---------+------+-- GND                      |
   3.3V   ------+  |  +---+-- 3.3V                     |
                |  |  |   |                            |
   3.3V supply  |  |  |   |  CON4 (GNSS connector)     |
   3.3V --------+  |  |   |                            |
   GND ------------+  |   +-- PB14 USART1_RX <---+     |
                      |   +-- PB15 USART1_TX --+ |     |
                      |   |                    | |     |
                      |   +--------------------|-|-----+
                      |                        | |
   USB-serial adapter |                        | |
   RX  ---------------------------------------+ |
   TX  -----------------------------------------+
   GND ---------------+
   3V3   (leave unconnected, see power warning)
```

Data lines cross: adapter TX goes to module RX (PB14), adapter RX goes to module TX (PB15). Tie all grounds together. Use only one 3.3V supply at a time.

## 1. Where the UART is

| MCU pin | Function | Connector |
|---|---|---|
| PB14 | USART1_RX (module receives) | **CON4**, the GNSS module connector |
| PB15 | USART1_TX (module sends) | **CON4** |
| GND | ground | any GND pad, for example on CON1 (the ST-Link header) or CON4 |

The physical pin order of CON4 is not documented. Go by the board's silkscreen.

Labels may be written from the GNSS module's point of view. If a CON4 pad is marked "TX", it probably carries the GNSS module's TX, which is the STM32's **RX (PB14)**. In that case the adapter's TX goes to the pad marked "TX".

### Telling the two pads apart with a meter
1. Flash the bridge firmware and power the module, with no adapter connected yet.
2. Measure each candidate pad to GND. **PB15 (module TX) sits at a steady 3.3 V**, because an idle UART line is high. PB14 (module RX) floats.
3. Connect only **adapter RX and GND** first, open a terminal at 115200, and reset the module. If you see `RFOXIA-BRIDGE v1 ready`, you found PB15. Then add adapter TX to the other pad.

### Header pinouts (printed on the back of the board)

Front view, antenna up. The back of the board is a mirror image, so left and right swap when you turn it over.

**CON3 (Sensors), bottom edge.** Pin 1 is at the left end, by the "CON3" label.

| | 1 (left) | 2 | 3 | 4 | 5 (right) |
|---|---|---|---|---|---|
| Upper row (toward the shield) | **GND** | EXTI5 | EXTI4 | EXTI0 | EXTI12 |
| Lower row (toward the edge) | **VDD** | **EXTI8 (PB8)** | **SCL** | **SDA** | EXTI11 |

OLED: GND, VDD, SCL, SDA. Status LED: EXTI8 through 330 ohm to the LED, LED to GND.

**CON4 (GNSS), right side.** Row 1 is nearest the "GNSS" label.

| Row | Outer column (board edge) | Inner column (toward the shield) |
|---|---|---|
| 1 | VDD | SCL |
| 2 | TX | SDA |
| 3 | RX | PB6 |
| 4 | GND | PB7 |
| 5 | PA9 | PB9 |

TX/RX are most likely named from the GPS receiver's side. Try adapter TXD to "TX" and RXD to "RX" first; if the bridge banner doesn't appear, swap them.

**Measure before you connect:** with the module powered, the VDD pin should read about 3.3 V to GND. If it doesn't, stop.

## 2. Connections

| USB-serial adapter | Module |
|---|---|
| TX (TXD) | **PB14** = USART1_RX (CON4) |
| RX (RXD) | **PB15** = USART1_TX (CON4) |
| GND | GND |
| 3V3 / VCC | leave unconnected, see section 3 |

- Serial settings: **115200 baud, 8N1, no flow control.**
- **Logic level must be 3.3 V.** Never put 5 V TTL into PB14.
- Unplug a GNSS module from CON4 if one is fitted. Its TX drives PB14 and would fight the adapter.
- Screw the antenna on before powering. The board has an external power amplifier.

## ESP32 as the USB link and power

An ESP32 dev board can replace the FT232 and power the module at the same time. Flash it with the [ESP32 USB bridge](esp32-bridge/), then wire (classic ESP32):

| ESP32 | Module CON4 (outer column) |
|---|---|
| G17 (TX2) | RX, row 3 |
| G16 (RX2) | TX, row 2 |
| 3V3 | VDD, row 1 |
| GND | GND, row 4 |

Open the page in Serial mode on the ESP32's COM port at 115200. If the module's banner never shows, swap G16 and G17.

## 3. Power warning

**The 3.3V pins of most USB-serial adapters are too weak for the module's transmit peaks of about 100 mA or more. Use a proper 3.3V supply.**

| Adapter chip | 3.3 V pin | Verdict |
|---|---|---|
| CH340 | Usually the chip's own V3 pin, meant for a decoupling capacitor | Too weak |
| FT232RL | 3V3OUT, about 50 mA max | Too weak |
| CP2102 / CP2104 | About 100 mA total including the chip | Marginal, expect resets when transmitting |

- Feed **3.3 V into the pin labelled 3V3 / 3.3V**. Only use 5 V if the silkscreen clearly marks a 5V or VIN pin, and then do not also feed 3.3 V.
- Never connect two supplies at once, for example the ST-Link 3.3V and an adapter 3V3.
- For bench chat, the ST-Link's 3.3 V can power the module while the adapter carries TX, RX and GND only.
- Signs of a weak supply: the module resets when the far link comes up or when you send, the boot banner reappears on its own, or the link drops at short range.

## 4. Flashing

See [firmware/README.md](firmware/README.md) for flashing the bridge and restoring stock with an ST-Link and STM32CubeProgrammer.
