// ============================================================================
//  config.h  -  wiring + settings. Change pins here once you know your board.
// ============================================================================
#pragma once

// ---- Display: AITRIP 2.0" ST7789V 240x320 SPI module -----------------------
#if defined(ARDUINO_XIAO_ESP32S3)
// Seeed XIAO ESP32S3 (the name-tag build). Pads are labelled D0..D10.
//   Module pin   ->  XIAO pad (GPIO)
//   GND        ->  GND
//   VCC        ->  3V3
//   SCL (SCK)  ->  D8  (GPIO 7)
//   SDA (MOSI) ->  D10 (GPIO 9)
//   RES (RST)  ->  D1  (GPIO 2)
//   DC         ->  D2  (GPIO 3)
//   CS         ->  D3  (GPIO 4)
//   BL (BLK)   ->  D0  (GPIO 1)
//   Button     ->  D5  (GPIO 6) and GND
#define TFT_SCK    7
#define TFT_MOSI   9
#define TFT_RST    2
#define TFT_DC     3
#define TFT_CS     4
#define TFT_BL     1
#define BUTTON_PIN 6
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

// ---- Button -----------------------------------------------------------------
// Wire a small push button between BUTTON_PIN (set above) and GND (internal pull-up used).
#define LONG_PRESS_MS  700        // hold the button this long to toggle slideshow

//  short press  -> next picture
//  long press   -> slideshow on/off (auto-advance every SLIDESHOW_MS)
#define SLIDESHOW_MS   20000
#define START_IN_SLIDESHOW 0

// ---- Animation --------------------------------------------------------------
#define FRAME_MS       80         // ~12 fps

// Button events (here, not in the .ino, so Arduino's auto-prototypes can see it)
enum BtnEvent { NONE, SHORT_PRESS, LONG_PRESS };
