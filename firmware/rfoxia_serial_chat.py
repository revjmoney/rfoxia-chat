#!/usr/bin/env python3
"""RFOXiA UART chat bridge - minimal terminal (fallback for the web page).

  pip install pyserial
  python rfoxia_serial_chat.py COM5            (Windows)
  python3 rfoxia_serial_chat.py /dev/ttyUSB0   (Linux)
  options: --baud 115200 (bridge firmware default)  --debug  (show '# ' module log lines)

Type a line + Enter to chat. Lines starting with / are module commands:
  /status /scan /list /link N /drop /debug on|off /help   ( //text sends "/text" )
Long lines are split by the module into 50-byte chunks. Ctrl+C quits.
"""
import argparse, sys, threading, time

try:
    import serial
except ImportError:
    sys.exit("pyserial is missing: pip install pyserial")

C = {"rx": "\033[96m", "me": "\033[92m", "err": "\033[91m", "sys": "\033[90m", "end": "\033[0m"}
if sys.platform == "win32":
    import os
    os.system("")  # enables ANSI colours in Windows 10+ consoles


def paint(kind, text):
    sys.stdout.write("\r" + C[kind] + text + C["end"] + "\n> ")
    sys.stdout.flush()


def reader(port, show_debug, stop):
    buf = b""
    while not stop.is_set():
        try:
            data = port.read(256)
        except serial.SerialException as e:
            paint("err", "serial error: %s" % e)
            stop.set()
            return
        if not data:
            continue
        buf += data
        while b"\n" in buf:
            raw, buf = buf.split(b"\n", 1)
            line = raw.rstrip(b"\r").decode("utf-8", "replace")
            if not line:
                continue
            if line.startswith("RX> "):
                paint("rx", time.strftime("%H:%M:%S ") + "FAR > " + line[4:])
            elif line.startswith("TX> "):
                pass
            elif line.startswith("OK"):
                paint("sys", "  " + line)
            elif line.startswith("ERR"):
                paint("err", line)
            elif line.startswith("#"):
                if show_debug:
                    paint("sys", line)
            else:
                paint("sys", line)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("port")
    ap.add_argument("--baud", type=int, default=115200)
    ap.add_argument("--debug", action="store_true", help="show module debug lines and send /debug on")
    a = ap.parse_args()
    port = serial.Serial(a.port, a.baud, timeout=0.1)
    stop = threading.Event()
    threading.Thread(target=reader, args=(port, a.debug, stop), daemon=True).start()
    print("RFOXiA serial chat on %s @ %d. /help for commands, Ctrl+C to quit." % (a.port, a.baud))
    port.write(b"/debug on\n" if a.debug else b"/debug off\n")
    port.write(b"/status\n")
    try:
        while not stop.is_set():
            line = input("> ")
            if not line.strip():
                continue
            port.write(line.encode("utf-8") + b"\n")
    except (KeyboardInterrupt, EOFError):
        pass
    finally:
        stop.set()
        port.close()
        print()


if __name__ == "__main__":
    main()
