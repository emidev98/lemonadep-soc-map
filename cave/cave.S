/* Path C binary-patch cave.
 * Assembled at 0x1479d0c (a 756-byte zero hole inside .text, see README).
 * Entered by replacing the single instruction at file offset 0xcfbb5c
 *   str w8,[x19,#4460]      ; chip->ui_soc = w8 (1 or 0 from the raw pin)
 * with
 *   b 0x1479d0c
 * Returns to 0xcfbb60 with w8 = new ui_soc.
 *
 * Register contract at entry (from oplus_chg_update_ui_soc):
 *   x19 = struct oplus_chg_chip *   x22 = chip + 0x1000
 *   w8  = result of oplus_chg_soc_reduce_slow_when_1() (raw, 1 = keep, 0 = force 0)
 *   x29 = caller frame pointer (must be restored), x30 = caller return address
 *   w0-w7, w9-w18 free; x20/x21/x23/x24/x25/x26/x27/x28 live
 *
 * The cave calls oplus_chg_is_wls_present() and returns with `b`, so x30 (and
 * w8, which the callee clobbers as a caller-saved register) are saved in a
 * 16-byte frame and restored at the single `out` exit.  x29 doubles as the w8
 * slot via `mov w29, w8` (zero-extends); the real x29 comes back from the frame.
 * Using x29 across the `bl` is deliberate: the callee sees an ordinary 0/1 value in
 * its frame-pointer register, saves and restores it like any other callee, and never
 * dereferences it during its own prologue.  The real x29 is only needed again after
 * the `ldp`, i.e. by the caller's canary check.
 *
 * CONFIG_FRAME_POINTER=y: a stack trace taken while the callee runs follows the 0/1
 * value in x29 and stops at the cave instead of walking further up.  Cosmetic only —
 * x30/ret is correct via the saved slot, and the SCS, which the cave never touches
 * and the callee balances on its own.
 *
 * v4: the empty literal is 3350 mV (was 3300); the 3.31 V pin remains the hard 0 backstop.
 * v5: the map is entered from chip->soc <= 10, not only at 0 — under 0.86 A the gauge lagged at
 * 5 % when the cell was already at the reset point, so the v4 gate-on-zero never ran.
 *
 * The monotonic anchor lives in chip->soc_load (4472), which the driver only
 * writes once per boot and reads for two debug lines.  Bit 16 marks validity,
 * the low half stores last+1, so 0 and stale RTC seeds are both rejected.
 */
    .text
    .global cave
cave:
    stp     x29, x30, [sp, #-16]!
    mov     w29, w8                 /* park the pin result (zero-extends x29); w8 is caller-saved */
    mov     x0, x19
wls_call:
    .word   0                       /* bl 0xcfa36c, fixed up by build_cave.sh */
    ldr     w4, [x19, #4460]        /* ui_soc as it was before the pin */
    cbnz    w0, keep                /* wireless charging: old behaviour */
    ldrb    w3, [x22, #432]         /* chip->batt_exist */
    cbz     w3, keep
    ldrb    w3, [x22, #274]         /* chip->charger_exist (bit0) */
    tbnz    w3, #0, chg             /* wired charger: old behaviour */
    ldr     w3, [x19, #4456]        /* chip->soc */
    cmp     w3, #10                 /* v5: take over from gauge 10 % down, not only 0 */
    b.gt    keep                    /* gauge still well above the floor: old behaviour */
    /* ---- reserve: map cell-min OCV to 0..20 % ---- */
    ldr     w0, [x19, #4436]        /* chip->batt_volt_min, mV, raw */
    cmp     w0, #2500               /* guard against a dead gauge */
    b.le    keep
    ldr     w2, [x19, #4448]        /* chip->icharging, uA, + on discharge */
    mov     w3, #150                /* pack R, mOhm (measured 120-300) */
    mul     w2, w2, w3
    movz    w3, #0x4240
    movk    w3, #0xf, lsl #16       /* 1000000 */
    sdiv    w2, w2, w3
    add     w2, w0, w2              /* OCV estimate, mV */
    ldr     w5, lit_vfull           /* 3720 mV -> 20 % */
    ldr     w6, lit_vempty          /* 3350 mV -> 0 % (v4; pin stays the 3310 hard 0) */
    ldr     w7, lit_ptop            /* 20 */
    cmp     w2, w5
    b.ge    top
    cmp     w2, w6
    b.le    bot
    sub     w2, w2, w6
    mul     w1, w2, w7
    sub     w3, w5, w6
    sdiv    w1, w1, w3
    b       cap
top:
    mov     w1, w7
    b       cap
bot:
    mov     w1, wzr
cap:
    /* the raw cell voltage always caps the result: the map itself ends at 3350 mV
     * (v4), the pin forces 0 at 3310 mV, the PMIC cuts at 3300 mV.
     * Always take the +2 slack, also at/below the cut (raw_pct floored at 0),
     * so a dip stores 2 instead of 0. */
    sub     w2, w0, w6
    cmp     w2, #0
    b.gt    1f
    mov     w2, wzr
1:
    mul     w2, w2, w7
    sub     w3, w5, w6
    sdiv    w2, w2, w3
    add     w2, w2, #2              /* slack: never more than 2 points above the cut */
    cmp     w2, w1
    csel    w1, w2, w1, lt
clamp:
    ldr     w2, [x19, #4472]        /* chip->soc_load: bit16 valid, low half = last+1 */
    tbz     w2, #16, store
    and     w2, w2, #0xffff
    sub     w2, w2, #1
    cmp     w1, w2
    csel    w1, w2, w1, gt          /* never rise */
store:
    /* the anchor keeps the pre-force value; only the output is forced to 0 */
    add     w3, w1, #1
    orr     w3, w3, #0x10000
    str     w3, [x19, #4472]
    cbnz    w29, 1f
    mov     w8, wzr                 /* pin fired: hard 0 at raw < 3310 mV */
    b       out
1:
    mov     w8, w1
    b       out
chg:
    cmp     w4, #2
    b.lt    pin_out                 /* below 2 % keep the old 1/0 pin */
    mov     w8, w4                  /* otherwise let charging climb */
    b       reset
keep:
    mov     w8, w4
    b       reset
pin_out:
    mov     w8, w29
reset:
    str     wzr, [x19, #4472]       /* non-map path: drop the anchor, bit 16 included */
out:
    ldp     x29, x30, [sp], #16     /* caller frame pointer and return address */
    str     w8, [x19, #4460]
ret:
    .word   0                   /* b 0xcfbb60, fixed up by build_cave.sh */
    .align 3
lit_vfull:  .word 3720
lit_vempty: .word 3350
lit_ptop:   .word 20
