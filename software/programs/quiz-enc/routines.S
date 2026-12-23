// SPDX-License-Identifier: MIT
// quiz-enc: RV32I instruction encoding routines (Problem A).

    .text

    .globl quiz_mk_i
    .type quiz_mk_i, @function
quiz_mk_i:                      # a0 = opcode, a1 = funct3, a2 = rd, a3 = rs1, a4 = imm (12 bits)
    slli    a4, a4, 20
    slli    a3, a3, 15
    slli    a1, a1, 12
    slli    a2, a2, 7
    or      a0, a0, a2
    or      a0, a0, a1
    or      a0, a0, a3
    or      a0, a0, a4
    ret
    .size quiz_mk_i, .-quiz_mk_i

    .globl quiz_mk_s
    .type quiz_mk_s, @function
quiz_mk_s:                      # a0 = funct3, a1 = rs1, a2 = rs2, a3 = imm (-2048 to 2047)
    srli    t0, a3, 5
    slli    t0, t0, 25          # imm[11:5] -> w[31:25]
    andi    t1, a3, 0x1F
    slli    t1, t1, 7           # imm[4:0]  -> w[11:7]
    slli    a2, a2, 20          # rs2       -> w[24:20]
    slli    a1, a1, 15          # rs1       -> w[19:15]
    slli    a0, a0, 12          # funct3    -> w[14:12]
    ori     a0, a0, 0x23        # opcode
    or      a0, a0, t1
    or      a0, a0, a1
    or      a0, a0, a2
    or      a0, a0, t0
    ret
    .size quiz_mk_s, .-quiz_mk_s

    .globl quiz_mk_b
    .type quiz_mk_b, @function
quiz_mk_b:                      # a0 = funct3, a1 = rs1, a2 = rs2, a3 = off (even, -4096 to 4094)
    srli    t0, a3, 12
    slli    t0, t0, 31          # off[12]   -> w[31]
    srli    t1, a3, 5
    andi    t1, t1, 0x3F
    slli    t1, t1, 25          # off[10:5] -> w[30:25]
    andi    t2, a3, 0x1E
    slli    t2, t2, 7           # off[4:1]  -> w[11:8]
    srli    t3, a3, 11
    andi    t3, t3, 1
    slli    t3, t3, 7           # off[11]   -> w[7]
    slli    a2, a2, 20          # rs2       -> w[24:20]
    slli    a1, a1, 15          # rs1       -> w[19:15]
    slli    a0, a0, 12          # funct3    -> w[14:12]
    ori     a0, a0, 0x63        # opcode
    or      a0, a0, t3
    or      a0, a0, t2
    or      a0, a0, a1
    or      a0, a0, a2
    or      a0, a0, t1
    or      a0, a0, t0
    ret
    .size quiz_mk_b, .-quiz_mk_b

    .globl quiz_mk_j
    .type quiz_mk_j, @function
quiz_mk_j:                      # a0 = rd, a1 = off (even, -1048576 to 1048574)
    srli    t0, a1, 20
    slli    t0, t0, 31          # off[20]    -> w[31]
    srli    t1, a1, 1
    slli    t1, t1, 22
    srli    t1, t1, 1           # off[10:1]  -> w[30:21]
    srli    t2, a1, 11
    andi    t2, t2, 1
    slli    t2, t2, 20          # off[11]    -> w[20]
    srli    t3, a1, 12
    andi    t3, t3, 0xFF
    slli    t3, t3, 12          # off[19:12] -> w[19:12]
    slli    a0, a0, 7           # rd         -> w[11:7]
    ori     a0, a0, 0x6F        # opcode
    or      a0, a0, t3
    or      a0, a0, t2
    or      a0, a0, t1
    or      a0, a0, t0
    ret
    .size quiz_mk_j, .-quiz_mk_j

    .globl quiz_mk_u
    .type quiz_mk_u, @function
quiz_mk_u:                      # a0 = opcode (lui 0x37, auipc 0x17), a1 = rd, a2 = imm20
    slli    a2, a2, 12
    slli    a1, a1, 7
    or      a0, a0, a1
    or      a0, a0, a2
    ret
    .size quiz_mk_u, .-quiz_mk_u
