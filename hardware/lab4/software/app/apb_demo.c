#include "system.h"
#include "io.h"
#include "alt_types.h"

/* Values from variant 9 of laboratory work 2. */
static const alt_u32 expected[4] = {
    0x00000009u,  /* Group list number. */
    0x03122026u,  /* 03.12.2026 in BCD. */
    0x4B4F5354u,  /* "KOST" in ASCII. */
    0x564C4144u   /* "VLAD" in ASCII. */
};

static alt_u32 observed[4];

int main(void)
{
    alt_u32 index;
    alt_u32 switches;
    alt_u32 byte_index;
    alt_u32 display_byte;
    alt_u32 leds;
    int failed;

    failed = 0;

    /* Write and read every APB register through the Avalon-MM bridge. */
    for (index = 0u; index < 4u; ++index) {
        /* IORD/IOWR offsets are word indices, not byte offsets. */
        IOWR(APB_REGS_BASE, index, expected[index]);
        observed[index] = IORD(APB_REGS_BASE, index);
        if (observed[index] != expected[index]) {
            failed = 1;
        }
    }

    for (;;) {
        /* SW1:SW0 select a register; SW3:SW2 select one of its bytes. */
        switches = IORD(SWITCHES_BASE, 0);
        index = switches & 0x3u;
        byte_index = (switches >> 2) & 0x3u;
        display_byte = (observed[index] >> (byte_index * 8u)) & 0xFFu;

        leds = display_byte;
        leds |= 1u << 9;                 /* LEDR9: self-test completed. */
        if (failed) {
            leds |= 1u << 8;             /* LEDR8: readback mismatch. */
            leds |= 1u << 11;            /* LEDG1: failure. */
        } else {
            leds |= 1u << 10;            /* LEDG0: all checks passed. */
        }
        IOWR(LEDS_BASE, 0, leds);
    }

    return 0;
}
