#include "regs.h"

void __vector_2(void) __attribute__((signal, used, externally_visible));

void __vector_2(void)
{
    ECHO = 2;
}

int main(void)
{
    PCMSK = 1; /* a change on PB0 requests PCINT0 */
    PCICR = 1;
    SMCR = POWER_DOWN_ENABLE;
    __asm__ __volatile__("sei");
    for (;;) {
        __asm__ __volatile__("sleep" ::: "memory");
        ECHO = 0;
    }
}
