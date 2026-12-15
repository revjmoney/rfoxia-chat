#!/usr/bin/env bash
# Rebuild RFOXiA MultiNav Pro+ firmware with Arm GNU Toolchain 13.3 (GCC 14.2 trips on an ST header).
# usage: build.sh <repo_dir> <out_dir> [extra CFLAGS...]
set -euo pipefail
SRC=$(cd "$1" && pwd); OUT=$(mkdir -p "$2" && cd "$2" && pwd); shift 2
# Folder holding arm-none-eabi-gcc. Override with: TC=/path/to/bin ./build.sh ...
# Defaults to the toolchain on PATH.
if [ -z "${TC:-}" ]; then TC=$(dirname "$(command -v arm-none-eabi-gcc || echo ./arm-none-eabi-gcc)"); fi
CC=$TC/arm-none-eabi-gcc
cd "$SRC"
INC=""
for d in Core/Inc STM32_BLE/App STM32_BLE/Target System/Config/Debug_GPIO System/Interfaces \
  Drivers/STM32WB0x_HAL_Driver/Inc Drivers/STM32WB0x_HAL_Driver/Inc/Legacy Utilities/trace/adv_trace \
  Projects/Common/BLE/Interfaces Projects/Common/BLE/Modules Projects/Common/BLE/Modules/RTDebug \
  Projects/Common/BLE/Modules/RADIO_utils/Inc Projects/Common/BLE/Modules/Profiles/Inc \
  Projects/Common/BLE/Modules/PKAMGR/Inc Projects/Common/BLE/Modules/NVMDB/Inc Projects/Common/BLE/Modules/Flash \
  Projects/Common/BLE/Startup Utilities/misc Utilities/sequencer Utilities/lpm/tiny_lpm Middlewares/ST/STM32_BLE \
  Middlewares/ST/STM32_BLE/cryptolib/Inc Middlewares/ST/STM32_BLE/cryptolib/Inc/Common \
  Middlewares/ST/STM32_BLE/cryptolib/Inc/AES Middlewares/ST/STM32_BLE/cryptolib/Inc/AES/CBC \
  Middlewares/ST/STM32_BLE/cryptolib/Inc/AES/CMAC Middlewares/ST/STM32_BLE/cryptolib/Inc/AES/Common \
  Middlewares/ST/STM32_BLE/cryptolib/Inc/AES/ECB Drivers/CMSIS/Device/ST/STM32WB0X/Include \
  Middlewares/ST/STM32_BLE/evt_handler/inc Middlewares/ST/STM32_BLE/queued_writes/inc \
  Middlewares/ST/STM32_BLE/stack/include Drivers/CMSIS/Include; do INC="$INC -I$d"; done
ARCH="-mcpu=cortex-m0plus -mthumb -mfloat-abi=soft"
CFLAGS="$ARCH -std=gnu11 -Os -g3 -DDEBUG -DUSE_FULL_LL_DRIVER -DUSE_HAL_DRIVER -DSTM32WB07 -DSTM32WB07CCVx -DCFG_NUM_RADIO_TASKS=5 -ffunction-sections -fdata-sections -Wall --specs=nano.specs $*"
SRCS=$(ls Core/Src/*.c STM32_BLE/App/*.c STM32_BLE/Target/*.c System/Config/Debug_GPIO/*.c System/Interfaces/*.c \
  Drivers/STM32WB0x_HAL_Driver/Src/*.c Middlewares/ST/STM32_BLE/evt_handler/src/*.c Middlewares/ST/STM32_BLE/queued_writes/src/*.c \
  Middlewares/ST/STM32_BLE/stack/config/*.c Projects/Common/BLE/Interfaces/*.c Projects/Common/BLE/Modules/*.c \
  Projects/Common/BLE/Modules/*/*.c Projects/Common/BLE/Modules/*/Src/*.c Projects/Common/BLE/Startup/*.c \
  Utilities/lpm/tiny_lpm/*.c Utilities/misc/*.c Utilities/sequencer/*.c Utilities/trace/adv_trace/*.c 2>/dev/null | sort -u)
OBJS=""
: > "$OUT/cc.log"
for f in $SRCS; do o="$OUT/obj/$(echo "$f" | tr '/' '_').o"; mkdir -p "$OUT/obj"
  $CC $CFLAGS $INC -c "$f" -o "$o" 2>>"$OUT/cc.log" || { echo "FAILED: $f"; tail -30 "$OUT/cc.log"; exit 1; }
  OBJS="$OBJS $o"; done
for f in Core/Startup/startup_stm32wb07ccvx.s Projects/Common/BLE/Modules/blue_unit_conversion.s \
         Projects/Common/BLE/Modules/osal_memcpy.s Projects/Common/BLE/Startup/cpu_context_switch.s; do
  o="$OUT/obj/$(basename "$f").o"; $CC $ARCH -g3 -x assembler-with-cpp $INC -c "$f" -o "$o"; OBJS="$OBJS $o"; done
$CC $ARCH -T STM32WB07CCVX_FLASH.ld --specs=nosys.specs --specs=nano.specs -u _printf_float \
  -Wl,-Map="$OUT/fw.map" -Wl,--gc-sections -static -Wl,-z,noexecstack \
  -o "$OUT/fw.elf" $OBJS -Wl,--start-group -lc -lm \
  Middlewares/ST/STM32_BLE/cryptolib/libcrypto.a Middlewares/ST/STM32_BLE/stack/lib/stm32wb0x_ble_stack.a -Wl,--end-group
$TC/arm-none-eabi-objcopy -O ihex "$OUT/fw.elf" "$OUT/fw.hex"
$TC/arm-none-eabi-objcopy -O binary "$OUT/fw.elf" "$OUT/fw.bin"
$TC/arm-none-eabi-size "$OUT/fw.elf"
