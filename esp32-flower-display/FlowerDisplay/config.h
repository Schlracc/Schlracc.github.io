// ============================================================================
//  config.h  -  wiring + settings. Change pins here once you know your board.
// ============================================================================
#pragma once

// ---- Display: AITRIP 2.0" ST7789V 240x320 SPI module -----------------------
#if defined(ARDUINO_XIAO_ESP32S3)
// Seeed XIAO ESP32S3 name tag. All signals use the LEFT column of the XIAO
// (USB-C at the top, chip side up), in the same order as the display's
// header, so the six signal wires run straight across without crossing.
//   Display pin -> XIAO pad (GPIO)
//   GND  -> GND  (right column, 2nd from top)
//   VCC  -> 3V3  (right column, 3rd from top)
//   SCL  -> D0  (GPIO 1)   left column, 1st
//   SDA  -> D1  (GPIO 2)   left column, 2nd
//   RES  -> D2  (GPIO 3)   left column, 3rd
//   DC   -> D3  (GPIO 4)   left column, 4th
//   CS   -> D4  (GPIO 5)   left column, 5th
//   BL   -> D5  (GPIO 6)   left column, 6th
//   Button: one leg -> D6 (GPIO 43, left column, 7th), diagonal leg -> GND
//   Battery: red -> BAT+ pad, black -> BAT- pad (underside of the XIAO)
#define TFT_SCK    1
#define TFT_MOSI   2
#define TFT_RST    3
#define TFT_DC     4
#define TFT_CS     5
#define TFT_BL     6
#define BUTTON_PIN 43
#else
// Classic ESP32 DevKit / WROOM-32 defaults
//   SCL->18  SDA->23  RES->4  DC->2  CS->5  BL->32 (or tie to 3V3, TFT_BL -1)
#define TFT_SCK   18
#define TFT_MOSI  23
#define TFT_RST    4
#define TFT_DC     2
#define TFT_CS     5
#define TFT_BL    32
// GPIO 0 is the on-board "BOOT" button, so it works with no wiring at all.
#define BUTTON_PIN 0
#endif

#define TFT_ROTATION   1          // 1 = landscape, 3 = landscape upside-down
#define TFT_SPI_HZ     40000000   // drop to 27000000 if you see glitches
#define TFT_INVERT     1          // most of these modules need inversion; set 0 if colours look like a negative
#define TFT_SWAP_RB    0          // set 1 if red and blue are swapped
#define TFT_BRIGHTNESS 100        // backlight 0-255 (PWM); lower = longer battery life

// ---- Power ------------------------------------------------------------------
#define CPU_MHZ        80         // 80, 160 or 240; 80 is enough and uses the least power
#define OFF_PRESS_MS   3000       // hold the button this long to turn the tag off; press to turn it on
#define FRAME_STATS    0          // 1 = print drawing time per frame on the serial port

// ---- Button -----------------------------------------------------------------
// Wire a small push button between BUTTON_PIN (set above) and GND (internal pull-up used).
#define LONG_PRESS_MS  700        // hold the button this long to toggle slideshow

//  short press  -> next picture
//  long press   -> slideshow on/off (auto-advance every SLIDESHOW_MS), on release
//  3 s press    -> off (sleep); the next press turns it back on
#define SLIDESHOW_MS   20000
#define START_IN_SLIDESHOW 0

// ---- Animation --------------------------------------------------------------
#define FRAME_MS       80         // ~12 fps

// Button events (here, not in the .ino, so Arduino's auto-prototypes can see it)
enum BtnEvent { NONE, SHORT_PRESS, LONG_PRESS, OFF_PRESS };
