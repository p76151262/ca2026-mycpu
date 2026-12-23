// SPDX-License-Identifier: MIT
// quiz-nn: RV32I cube solver and sine network routines (Problem E).

    .text

    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:                      # a0 = p * 1197 + o, p = a0, o = a1
    slli    t0, a0, 3           # 8 * p
    add     t0, t0, a0          # 9 * p
    slli    t1, t0, 2           # 36 * p
    add     t1, t1, t0          # 45 * p
    slli    t0, t0, 7           # 1152 * p
    add     t0, t0, t1          # 1197 * p
    add     a0, t0, a1          # 1197 * p + o
    ret
    .size quiz_rank, .-quiz_rank

    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:                      # a0 = quiz_states + 130 * i, i = a0
    slli    t0, a0, 7           # 128 * i
    slli    t1, a0, 1           # 2 * i
    add     t0, t0, t1          # 130 * i
    lui     a0, %hi(quiz_states)
    addi    a0, a0, %lo(quiz_states)
    add     a0, a0, t0
    ret
    .size quiz_slot, .-quiz_slot

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # element dst = element src, dst = a0, src = a1 (even)
    beq     a0, a1, 2f
    lui     t2, %hi(quiz_states)
    addi    t2, t2, %lo(quiz_states)

    slli    t0, a0, 7
    slli    t1, a0, 1
    add     t0, t0, t1
    add     a0, t2, t0          # dst pointer

    slli    t0, a1, 7
    slli    t1, a1, 1
    add     t0, t0, t1
    add     a1, t2, t0          # src pointer

    addi    t2, a0, 128         # end of 32 words
1:
    lw      t0, 0(a1)
    lw      t1, 4(a1)
    lw      t3, 8(a1)
    lw      t4, 12(a1)
    sw      t0, 0(a0)
    sw      t1, 4(a0)
    sw      t3, 8(a0)
    sw      t4, 12(a0)
    addi    a1, a1, 16
    addi    a0, a0, 16
    bne     a0, t2, 1b

    lh      t0, 0(a1)           # remaining 2 bytes
    sh      t0, 0(a0)
2:
    ret
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:                     # a0 = a * b, a = a0, b = a1 from -4096 to 4096
    bge     a1, zero, 1f
    sub     a0, zero, a0
    sub     a1, zero, a1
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
    ret
    .size quiz_mul16, .-quiz_mul16

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # a0 = the sine of u in Q4.12, u = a0, tables at a1
    addi    sp, sp, -32
    sw      ra, 28(sp)
    sw      s0, 24(sp)
    sw      s1, 20(sp)
    sw      s2, 16(sp)
    sw      s3, 12(sp)
    sw      s4, 8(sp)
    sw      s5, 4(sp)

    mv      s0, a0              # u
    mv      s1, a1              # base pointer p
    lh      s2, 48(s1)          # B2
    slli    s2, s2, 12          # acc = B2 * 4096
    mv      s3, s1              # cursor for W[j] (B at +16, V at +32)
    addi    s4, s1, 16          # end of W[0..7]

1:
    lh      a0, 0(s3)           # W[j]
    mv      a1, s0              # u
    call    quiz_mul16
    srai    a0, a0, 12
    lh      t0, 16(s3)          # B[j]
    add     t0, a0, t0          # z = ((W[j] * u) >> 12) + B[j]

    # ref_act(z, p + 50): t = clamp(z + 16384, 0, 32767)
    lui     t1, 4               # 16384
    add     t0, t0, t1
    bge     t0, zero, 2f
    li      t0, 0
2:
    lui     t1, 8               # 32768
    addi    t1, t1, -1          # 32767
    ble     t0, t1, 3f
    mv      t0, t1
3:
    srli    t1, t0, 10          # i = t >> 10
    andi    a1, t0, 1023        # f = t & 1023
    slli    t1, t1, 1
    add     t1, s1, t1
    lh      s5, 50(t1)          # tab[i]
    lh      t2, 52(t1)          # tab[i + 1]
    sub     a0, t2, s5          # tab[i + 1] - tab[i]
    call    quiz_mul16          # (tab[i + 1] - tab[i]) * f
    srai    a0, a0, 10
    add     a1, s5, a0          # act = tab[i] + (((tab[i+1] - tab[i]) * f) >> 10)

    lh      a0, 32(s3)          # V[j]
    call    quiz_mul16          # V[j] * act
    add     s2, s2, a0          # acc += V[j] * act

    addi    s3, s3, 2
    bne     s3, s4, 1b

    srai    a0, s2, 12          # acc >> 12

    lw      s5, 4(sp)
    lw      s4, 8(sp)
    lw      s3, 12(sp)
    lw      s2, 16(sp)
    lw      s1, 20(sp)
    lw      s0, 24(sp)
    lw      ra, 28(sp)
    addi    sp, sp, 32
    ret
    .size quiz_net, .-quiz_net

    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:                       # a0 = sum over m = n..0 of (x ^ m), n = a0, x = a1
    beqz    a0, 1f
    addi    sp, sp, -16
    sw      ra, 12(sp)
    sw      s0, 8(sp)
    xor     s0, a1, a0          # x ^ n
    addi    a0, a0, -1
    call    quiz_dfs
    add     a0, a0, s0
    lw      s0, 8(sp)
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
1:
    mv      a0, a1
    ret
    .size quiz_dfs, .-quiz_dfs
