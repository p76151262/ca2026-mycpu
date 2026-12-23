// SPDX-License-Identifier: MIT
// quiz-sine: RV32I sine approximation routines (Problem D).
// Quintic coefficients for A = 51421 with A - B + C = 2^15 and A - 3B + 5C = 0:
//   A = 51421, B = 20922, C = 2269.

    .text

    .globl quiz_f32_to_bf16
    .type quiz_f32_to_bf16, @function
quiz_f32_to_bf16:               # a0 = the BF16 pattern of the binary32 pattern a0 (no NaN)
    srli    t0, a0, 16
    andi    t0, t0, 1
    lui     t1, 8               # 0x8000
    addi    t1, t1, -1          # 0x7FFF
    add     t0, t0, t1
    add     a0, a0, t0
    srli    a0, a0, 16
    ret
    .size quiz_f32_to_bf16, .-quiz_f32_to_bf16

    .globl quiz_fold
    .type quiz_fold, @function
quiz_fold:                      # a0 = r (0 to Q), a1 = 1 when the sine of the angle a0 is negative
    srli    a1, a0, 11
    andi    a1, a1, 1           # neg = bit 11
    slli    a0, a0, 21
    srli    a0, a0, 21          # p = angle & 0x7FF
    li      t0, 1024
    bleu    a0, t0, 1f
    slli    t0, t0, 1           # 2048
    sub     a0, t0, a0          # r = 2048 - p
1:
    ret
    .size quiz_fold, .-quiz_fold

    .globl quiz_mulq15
    .type quiz_mulq15, @function
quiz_mulq15:                    # a0 = (a0 * a1) >> 15, unsigned, the product below 2^32
    bltu    a1, a0, 1f
    mv      t0, a0
    mv      a0, a1
    mv      a1, t0
1:
    mv      t0, a0
    li      a0, 0
    beqz    a1, 3f
2:
    andi    t1, a1, 1
    beqz    t1, 4f
    add     a0, a0, t0
4:
    slli    t0, t0, 1
    srli    a1, a1, 1
    bnez    a1, 2b
3:
    srli    a0, a0, 15
    ret
    .size quiz_mulq15, .-quiz_mulq15

    .globl quiz_sinq
    .type quiz_sinq, @function
quiz_sinq:                      # a0 = P(x / Q) in Q15, x = a0 from 0 to Q
    addi    sp, sp, -16
    sw      ra, 12(sp)
    sw      s0, 8(sp)
    sw      s1, 4(sp)

    slli    s0, a0, 5           # u = x << 5
    mv      a0, s0
    mv      a1, s0
    call    quiz_mulq15
    mv      s1, a0              # u2 = (u * u) >> 15

    # Compute C * u2 where C = 2269 = 2048 + 256 - 32 - 4 + 1
    slli    t0, s1, 11          # 2048 * u2
    slli    t1, s1, 8           # 256 * u2
    add     t0, t0, t1
    slli    t1, s1, 5           # 32 * u2
    sub     t0, t0, t1
    slli    t1, s1, 2           # 4 * u2
    sub     t0, t0, t1
    add     t0, t0, s1          # 2269 * u2
    srli    t0, t0, 15

    li      t1, 20922           # B
    sub     a1, t1, t0          # t = B - ((C * u2) >> 15)
    mv      a0, s1
    call    quiz_mulq15

    li      t1, 51421           # A
    sub     a1, t1, a0          # t = A - ((u2 * t) >> 15)
    mv      a0, s0
    call    quiz_mulq15         # p = (u * t) >> 15

    lw      s1, 4(sp)
    lw      s0, 8(sp)
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size quiz_sinq, .-quiz_sinq
