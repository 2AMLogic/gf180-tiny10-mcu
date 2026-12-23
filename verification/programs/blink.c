#include <stdint.h>

#include "regs.h"

/* PB0 goes high and low three times, then main returns into the start-up
   code's exit. Built with the default start-up code and nothing else, so the
   binary is the kind avr-gcc -mmcu=attiny10 links for any program: this is
   the unmodified-binary check of the target specification. */
static void pause(void)
{
    volatile uint8_t i;

    for (i = 0; i != 16; i++)
        ;
}

int main(void)
{
    uint8_t n;

    DDRB = 0x01;
    for (n = 0; n != 3; n++) {
        PORTB = 0x01;
        pause();
        PORTB = 0x00;
        pause();
    }
    return 0;
}
