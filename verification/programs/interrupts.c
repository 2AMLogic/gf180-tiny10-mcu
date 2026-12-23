#include <stdint.h>

#include "regs.h"

/* A falling edge on INT0 (PB2) drives PB0 high from the interrupt handler;
   the main loop drives it back low. INT0 is interrupt vector 1 (DS40002060A,
   Table 10-1, p.45). The start-up code routes vector 1 through the weak
   symbol __vector_1, so defining that symbol installs the handler without
   any vendor header. */
void __vector_1(void) __attribute__((signal, used, externally_visible));

void __vector_1(void)
{
    PORTB = 0x01;
}

int main(void)
{
    DDRB = 0x01;
    EICRA = 0x02; /* ISC01:ISC00 = 10: a falling edge requests INT0 (p.47) */
    EIMSK = 0x01; /* INT0 enabled (p.48) */
    __asm__ __volatile__("sei");
    for (;;)
        PORTB = 0x00;
}
