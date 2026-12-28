#ifndef REGS_H
#define REGS_H

#include <stdint.h>

/* I/O register addresses of the part, from the data sheet's Register Summary
   (DS40002060A, p.157). Written here rather than taken from a vendor header. */
/* No register of the part: an I/O address with a test register of the bench behind it,
   for a program to show a byte on the peripheral bus. */
#define ECHO   (*(volatile uint8_t *)0x30)
#define PINB   (*(volatile uint8_t *)0x00)
#define DDRB   (*(volatile uint8_t *)0x01)
#define PORTB  (*(volatile uint8_t *)0x02)
#define PCMSK  (*(volatile uint8_t *)0x10)
#define PCICR  (*(volatile uint8_t *)0x12)
#define EIMSK  (*(volatile uint8_t *)0x13)
#define EICRA  (*(volatile uint8_t *)0x15)
#define OCR0AL (*(volatile uint8_t *)0x26)
#define OCR0AH (*(volatile uint8_t *)0x27)
#define TCCR0B (*(volatile uint8_t *)0x2D)
#define TCCR0A (*(volatile uint8_t *)0x2E)
#define WDTCSR (*(volatile uint8_t *)0x31)
#define CLKPSR (*(volatile uint8_t *)0x36)
#define SMCR   (*(volatile uint8_t *)0x3A)
#define RSTFLR (*(volatile uint8_t *)0x3B)
#define CCP    (*(volatile uint8_t *)0x3C)

#define POWER_DOWN_ENABLE 0x05 /* SM2:0 = 010 and SE = 1 (p. 35) */
#define CCP_IOREG 0xD8         /* unlock protected I/O writes (p. 21) */

#endif
