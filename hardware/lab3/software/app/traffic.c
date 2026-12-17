#include "system.h"
#include "io.h"
#include "alt_types.h"

/* Low six bits: road A (main) and road B (secondary), forward direction. */
enum {
    A_RED = 1u << 0,
    A_YELLOW = 1u << 1,
    A_GREEN = 1u << 2,
    B_RED = 1u << 3,
    B_YELLOW = 1u << 4,
    B_GREEN = 1u << 5,
    BOTH_RED = A_RED | B_RED,
    MIRROR_SWITCH = 1u << 7
};

/* Avalon interval timer registers and control bits. */
#define TIMER_STATUS          0
#define TIMER_CONTROL         1
#define TIMER_PERIOD_LOW      2
#define TIMER_PERIOD_HIGH     3
#define TIMER_TIMEOUT         0x1u
#define TIMER_CONT_START      0x6u
#define TIMER_STOP            0x8u
#define TIMER_RELOAD          (5000000u - 1u)  /* 100 ms at 50 MHz */

struct phase {
    alt_u32 signals;
    alt_u32 ticks;
};

/* Variant 3: main road has two lanes; secondary road has one lane. */
static const struct phase cycle[] = {
    {BOTH_RED,          10},  /* 1 s: safe start */
    {A_GREEN | B_RED,  100},  /* 10 s: main road */
    {A_YELLOW | B_RED,  20},  /* 2 s: main clearance */
    {BOTH_RED,          10},  /* 1 s: safety gap */
    {A_RED | B_GREEN,   60},  /* 6 s: secondary road */
    {A_RED | B_YELLOW,  20}   /* 2 s: secondary clearance */
};

#define PHASE_COUNT (sizeof(cycle) / sizeof(cycle[0]))

static void show_phase(alt_u32 signals)
{
    /* Duplicate signals for the opposite directions of both roads. */
    IOWR(LEDS_BASE, 0, signals | (signals << 6));
}

static void timer_start(void)
{
    IOWR(TIMER_BASE, TIMER_CONTROL, TIMER_STOP);
    IOWR(TIMER_BASE, TIMER_PERIOD_LOW, TIMER_RELOAD & 0xFFFFu);
    IOWR(TIMER_BASE, TIMER_PERIOD_HIGH, TIMER_RELOAD >> 16);
    IOWR(TIMER_BASE, TIMER_STATUS, 0u);
    IOWR(TIMER_BASE, TIMER_CONTROL, TIMER_CONT_START);
}

/* Return 0 when SW7 requests the PIO mirror test and restart. */
static int wait_phase(alt_u32 ticks)
{
    while (ticks != 0u) {
        alt_u32 switches = IORD(SWITCHES_BASE, 0);

        if ((switches & MIRROR_SWITCH) != 0u) {
            IOWR(TIMER_BASE, TIMER_CONTROL, TIMER_STOP);
            do {
                IOWR(LEDS_BASE, 0, switches & 0xFFu);
                switches = IORD(SWITCHES_BASE, 0);
            } while ((switches & MIRROR_SWITCH) != 0u);
            return 0;
        }

        if ((IORD(TIMER_BASE, TIMER_STATUS) & TIMER_TIMEOUT) != 0u) {
            IOWR(TIMER_BASE, TIMER_STATUS, 0u);
            --ticks;
        }
    }
    return 1;
}

int main(void)
{
    alt_u32 index;

    for (;;) {
        show_phase(BOTH_RED);
        timer_start();

        for (index = 0u;;) {
            show_phase(cycle[index].signals);
            if (!wait_phase(cycle[index].ticks)) {
                break;  /* Restart from all-red after the mirror test. */
            }
            if (++index == PHASE_COUNT) {
                index = 0u;
            }
        }
    }

    return 0;
}
