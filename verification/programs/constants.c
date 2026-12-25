#include <stdint.h>

#include "regs.h"

/* Program memory cannot be loaded directly on this core; it is mapped into
   the data space from byte address 0x4000 (DS40002060A, p.24 and Figure 6-1
   on p.25). The linker places a plain const array there, so reading it
   through an ordinary pointer exercises that mapping. The pointer is
   volatile-qualified so the loads are real instructions; the compiler would
   otherwise fold the array's known contents into immediates. The array is
   copied to SRAM, each byte of the copy is written to ECHO, so that it is
   seen on the peripheral bus, and the program exits normally. */
static const uint8_t table[8] = {0x00, 0x7F, 0x80, 0xFF, 0x55, 0xAA, 0x0F, 0xF0};
static volatile uint8_t copy[8];

int main(void)
{
    const volatile uint8_t *from = table;
    uint8_t i;

    for (i = 0; i != 8; i++) {
        copy[i] = from[i];
        ECHO = copy[i];
    }
    return 0;
}
