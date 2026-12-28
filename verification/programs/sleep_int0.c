#include "regs.h"

void __vector_1(void) __attribute__((signal, used, externally_visible));

void __vector_1(void)
{
    ECHO = 1;
}

int main(void)
{
    EICRA = 0; /* INT0 senses the low level on PB2 */
    EIMSK = 1;
    SMCR = POWER_DOWN_ENABLE;
    __asm__ __volatile__("sei");
    for (;;) {
        __asm__ __volatile__("sleep" ::: "memory");
        ECHO = 0; /* main resumed after the handler */
    }
}
