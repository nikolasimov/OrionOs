// Orion OS Kernel
#include <stdint.h>
#include "text.h"
#include "keyboard.h"
#include "string.h"

// Forward declarations
void kmain(void);
void shell(void);

#define HISTORY_SIZE 10
#define CMD_MAX_LEN 128


static char history[HISTORY_SIZE][CMD_MAX_LEN];
static int history_count = 0;
static int history_pos = 0;

// Kernel entry point
void _start(void) {
    kmain();
    for (;;) {} // Never return
}

// Shell implementation
void shell(void) {
    char buf[CMD_MAX_LEN];
    int len = 0;

    clear_screen();
    puts("Orion Shell\nType `help` for commands\n\n");
    while (1) {
        history_pos = history_count;
        len = 0;
        puts("$ ");
        for (;;) {
            char c = get_char();
            // history navigation
            if (c == KEY_UP || c == KEY_DOWN) {
                if (history_count == 0) continue;
                if (c == KEY_UP) {
                    if (history_pos > 0) history_pos--;
                } else {
                    if (history_pos < history_count - 1) history_pos++;
                    else {
                        history_pos = history_count;
                        // clear input
                        for (int j = 0; j < len; j++) { putchar('\b'); putchar(' '); putchar('\b'); }
                        len = 0;
                        continue;
                    }
                }
                // load history entry
                strcpy(buf, history[history_pos]);
                // clear old input
                for (int j = 0; j < len; j++) { putchar('\b'); putchar(' '); putchar('\b'); }
                // print recalled command
                int i;
                for (i = 0; buf[i]; i++) putchar(buf[i]);
                len = i;
                continue;
            }
            if (c == '\r' || c == '\n') {
                putchar('\n');
                buf[len] = '\0';
                if (len > 0) {
                    if (history_count < HISTORY_SIZE) {
                        strcpy(history[history_count++], buf);
                    } else {
                        for (int i = 1; i < HISTORY_SIZE; i++) {
                            strcpy(history[i - 1], history[i]);
                        }
                        strcpy(history[HISTORY_SIZE - 1], buf);
                    }
                }
                break;
            }
            if (c == '\b') {
                if (len > 0) {
                    len--;
                    putchar('\b');
                    putchar(' ');
                    putchar('\b');
                }
            } else if (len < (int)(sizeof(buf) - 1)) {
                buf[len++] = c;
                putchar(c);
            }
        }
        if (strcmp(buf, "help") == 0) {
            puts("Commands:\n");
            puts("  help  - show this help\n");
            puts("  clear - clear the screen\n");
            puts("  echo  - Echoes text back\n");
        } else if (strcmp(buf, "clear") == 0) {
            clear_screen();
        } else if (buf[0] == 'e' && buf[1] == 'c' && buf[2] == 'h' && buf[3] == 'o' && buf[4] == ' ') {
            puts(buf + 5);
            putchar('\n');
        }
        else if (len > 0) {
            puts("Unknown command: ");
            puts(buf);
            putchar('\n');
        }
    }
}

// Kernel main
void kmain(void) {
    puts("Welcome to the Orion OS\n");
    shell();
}

// All I/O and string operations are in separate modules
