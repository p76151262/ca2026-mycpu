// SPDX-License-Identifier: MIT
// quiz-arith: RV32I arithmetic routines (Problem C).

    .text

    .globl quiz_mulu
    .type quiz_mulu, @function
quiz_mulu:                      # a0 = a * b modulo 2^32, a = a0, b = a1
    bltu    a1, a0, 1f
    mv      t0, a0
    mv      a0, a1
    mv      a1, t0
1:
    mv      t0, a0              # multiplicand
    li      a0, 0               # product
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
    ret
    .size quiz_mulu, .-quiz_mulu

    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:                    # a0 = a * b in Q15, rounded, tie away from zero
    xor     t2, a0, a1
    srai    t2, t2, 31          # sign mask: 0 or -1

    srai    t0, a0, 31
    xor     a0, a0, t0
    sub     a0, a0, t0          # |a|

    srai    t0, a1, 31
    xor     a1, a1, t0
    sub     a1, a1, t0          # |b|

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
    lui     t0, 4               # 0x4000 = 16384 = 2^14
    add     a0, a0, t0
    srli    a0, a0, 15
    xor     a0, a0, t2
    sub     a0, a0, t2          # apply sign
    ret
    .size quiz_qmul15, .-quiz_qmul15

    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:                   # a0 = n / d, a1 = n % d (unsigned, d != 0)
    bltu    a0, a1, 4f
    mv      t0, a1              # shifted divisor
    li      t1, 1               # quotient bit
    srli    t2, a0, 1           # n >> 1
1:
    bltu    t2, t0, 2f
    slli    t0, t0, 1
    slli    t1, t1, 1
    j       1b
2:
    li      t3, 0               # quotient
3:
    bltu    a0, t0, 5f
    sub     a0, a0, t0
    or      t3, t3, t1
5:
    srli    t0, t0, 1
    srli    t1, t1, 1
    bnez    t1, 3b
    mv      a1, a0              # remainder
    mv      a0, t3              # quotient
    ret
4:
    mv      a1, a0              # remainder = n
    li      a0, 0               # quotient = 0
    ret
    .size quiz_udivmod, .-quiz_udivmod

    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:                     # a0 = floor(sqrt(x)), a1 = x - a0 * a0
    lui     t0, 0x40000         # bit = 1 << 30
    li      t1, 0               # result
    beqz    a0, 4f
1:
    bgeu    a0, t0, 2f
    srli    t0, t0, 2
    j       1b
2:
    add     t2, t1, t0          # res + bit
    srli    t1, t1, 1
    bltu    a0, t2, 3f
    sub     a0, a0, t2
    add     t1, t1, t0
3:
    srli    t0, t0, 2
    bnez    t0, 2b
4:
    mv      a1, a0              # remainder
    mv      a0, t1              # floor(sqrt(x))
    ret
    .size quiz_isqrt, .-quiz_isqrt

    .globl quiz_smin
    .type quiz_smin, @function
quiz_smin:                      # a0 = the smaller of a0 and a1 (signed)
    slt     t0, a1, a0          # 1 if a1 < a0 else 0
    sub     t0, zero, t0        # -1 if a1 < a0 else 0
    xor     t1, a0, a1
    and     t1, t1, t0
    xor     a0, a0, t1
    ret
    .size quiz_smin, .-quiz_smin

    .globl quiz_clz5
    .type quiz_clz5, @function
quiz_clz5:                      # a0 = the leading zeros of a0 (a0 != 0)
    li      t0, 0
    srli    t1, a0, 16
    bnez    t1, 1f
    addi    t0, t0, 16
    slli    a0, a0, 16
1:
    srli    t1, a0, 24
    bnez    t1, 2f
    addi    t0, t0, 8
    slli    a0, a0, 8
2:
    srli    t1, a0, 28
    bnez    t1, 3f
    addi    t0, t0, 4
    slli    a0, a0, 4
3:
    srli    t1, a0, 30
    bnez    t1, 4f
    addi    t0, t0, 2
    slli    a0, a0, 2
4:
    srli    t1, a0, 31
    xori    t1, t1, 1
    add     a0, t0, t1
    ret
    .size quiz_clz5, .-quiz_clz5
