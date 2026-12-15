# RFOXiA Chat

A browser chat and control page for RFOXiA MultiNav Pro+ long-range BLE modules. It talks to a module over Web Bluetooth, or over Web Serial to a module running the UART chat bridge firmware. Use Chrome or Edge on desktop.

Live page: https://revjmoney.github.io/rfoxia-chat/

## What it does

- Chat with the far module through the local module, with the 50-byte message counter, splitting of longer messages, and delivery receipts.
- Scan for far modules, show them as a list with name, address and RSSI, link to one, and drop the far link.
- Show the module's link state by name.
- Bluetooth mode also reads the local module's sensor service and can send sensor view and motor/SPI commands.
- Serial mode maps the same buttons to the bridge commands and keeps module debug lines in a separate pane.

## Use

Open the live page, pick Bluetooth or Serial at the top, and connect. Web Bluetooth and Web Serial need a secure page, which the live HTTPS page is. Close the official phone app before connecting from the PC, because the module accepts one phone or PC at a time.
