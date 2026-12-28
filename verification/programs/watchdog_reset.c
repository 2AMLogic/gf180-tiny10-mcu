#include "regs.h"

int main(void)
{
    uint8_t flags = RSTFLR;
    RSTFLR = 0; /* clear PORF or WDRF before configuring the watchdog */
    if (flags & (1 << 3)) {
        CCP = CCP_IOREG;
        WDTCSR = 0;
        ECHO = 2; /* booted after the watchdog reset */
        return 0;
    }

    ECHO = 1;
    WDTCSR = 1 << 3; /* WDE, system reset mode */
    for (;;) {}
}
