#include <stdint.h>

#include "regs.h"

/* 8-bit fast PWM on OC0A (PB0) at about half duty, left running. Waveform
   Generation Mode 5 is 8-bit fast PWM (DS40002060A, p.72); COM0A1:0 = 10
   clears OC0A on a compare match and sets it at BOTTOM (Table 12-3, p.82);
   CS02:0 = 001 clocks the timer without prescaling (p.83). OCR0A is 16 bits
   and its high byte is written first (p.69). */
int main(void)
{
    DDRB = 0x01;
    TCCR0A = 0x81; /* COM0A1 = 1, WGM01:0 = 01 */
    OCR0AH = 0x00;
    OCR0AL = 0x80;
    TCCR0B = 0x09; /* WGM02 = 1, CS02:0 = 001 */
    for (;;) {
    }
}
