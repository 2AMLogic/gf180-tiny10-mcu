#include "regs.h"

int main(void)
{
    ECHO = CLKPSR;

    /* Miss the four-clock window on purpose, then read the prescaler back. */
    CCP = CCP_IOREG;
    __asm__ __volatile__("nop\n\tnop\n\tnop\n\tnop" ::: "memory");
    CLKPSR = 0;
    ECHO = CLKPSR;

    /* The compiler emits both protected-write instructions from C. */
    CCP = CCP_IOREG;
    CLKPSR = 0;
    ECHO = CLKPSR;
    return 0;
}
