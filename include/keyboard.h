#pragma once

#include <stdint.h>

#define KEYBOARD_DATA_PORT   0x60
#define KEYBOARD_STATUS_PORT 0x64
#define KEY_UP   0x01
#define KEY_DOWN 0x02

// Returns a character or special code KEY_UP/KEY_DOWN
char get_char(void);
