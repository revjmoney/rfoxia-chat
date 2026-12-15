/* Simian MultiNav+ ESP32 USB bridge.
 * Copyright (c) 2026 Rev. J. Money / JMSCNC. Licensed under the PolyForm Noncommercial License 1.0.0.
 *
 * Turns an ESP32 dev board into the PC link for a MultiNav Pro+ module running the Simian firmware:
 *   PC  <-- USB -->  ESP32  <-- UART 115200 8N1 -->  module CON4 (PB14 RX / PB15 TX)
 * and powers the module from the board's 3V3 pin.
 *
 * Wiring (crossed, like any UART):
 *   ESP32 MOD_TX  -> module RX (CON4 "RX", PB14)
 *   ESP32 MOD_RX  <- module TX (CON4 "TX", PB15)
 *   ESP32 3V3     -> module VDD
 *   ESP32 GND     -> module GND
 * Pins per board are set in platformio.ini. If the bridge banner never shows, swap TX and RX.
 *
 * The bridge is byte-transparent: the Simian page's Serial mode, or any terminal at 115200, works
 * exactly as with an FT232. Wi-Fi and Bluetooth on the ESP32 stay off, so the 3V3 regulator is
 * left for the module's transmit peaks.
 *
 * LED: breathes while idle, blinks on traffic in either direction.
 */
#include <Arduino.h>
#include <WiFi.h>

#ifndef MOD_BAUD
#define MOD_BAUD 115200
#endif
#ifndef SIMIAN_BRIDGE_VERSION
#define SIMIAN_BRIDGE_VERSION "dev"
#endif

static HardwareSerial &Mod = Serial1;
static uint32_t lastAct;

static void ledLevel(uint8_t v)          /* 0..255 */
{
#if defined(LED_RGB)
  neopixelWrite(LED_PIN, 0, v / 4, v / 6); /* dim teal (rgbLedWrite on core 3.x) */
#elif defined(LED_ACTIVE_LOW)
  analogWrite(LED_PIN, 255 - v);
#else
  analogWrite(LED_PIN, v);
#endif
}

static void ledTask(uint32_t now)
{
  if (now - lastAct < 150) { ledLevel(((now / 50) & 1) ? 0 : 255); return; }   /* traffic: fast blink */
  uint32_t ph = now % 4000, half = 1600, lin;                                     /* idle: 4 s breath */
  if (ph < half) lin = ph * 255 / half;
  else if (ph < 2 * half) lin = (2 * half - ph) * 255 / half;
  else lin = 0;
  ledLevel((uint8_t)(lin * lin / 255 / 3));                                       /* keep it soft */
}

void setup()
{
  WiFi.mode(WIFI_OFF);
  btStop();
  setCpuFrequencyMhz(80);                 /* plenty for 115200 baud, less heat and current */

  Serial.setRxBufferSize(2048);
  Serial.begin(MOD_BAUD);
  Mod.setRxBufferSize(4096);
  Mod.begin(MOD_BAUD, SERIAL_8N1, MOD_RX, MOD_TX);
#if !defined(LED_RGB)
  pinMode(LED_PIN, OUTPUT);
#endif
  delay(300);
  Serial.print("# Simian ESP32 bridge " SIMIAN_BRIDGE_VERSION " ready, module UART at ");
  Serial.print(MOD_BAUD);
  Serial.println(" baud\r");
}

void loop()
{
  uint8_t buf[256];
  size_t n;
  uint32_t now = millis();

  while ((n = Serial.available()) > 0) {               /* PC -> module */
    n = Serial.readBytes(buf, n > sizeof buf ? sizeof buf : n);
    Mod.write(buf, n);
    lastAct = now;
  }
  while ((n = Mod.available()) > 0) {                  /* module -> PC */
    n = Mod.readBytes(buf, n > sizeof buf ? sizeof buf : n);
    Serial.write(buf, n);
    lastAct = now;
  }
  ledTask(now);
}
