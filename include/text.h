#pragma once

#define VGA_WIDTH 80
#define VGA_HEIGHT 25

void putchar(char c);
void puts(const char* s);
void clear_screen(void);
void update_cursor(int x, int y);