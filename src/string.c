#include <stdint.h>
#include "string.h"

int strcmp(const char* a, const char* b) {
    while (*a && *a == *b) {
        a++; b++;
    }
    return (int)(*a) - (int)(*b);
}

void strcpy(char* dest, const char* src) {
    while ((*dest++ = *src++));
}
