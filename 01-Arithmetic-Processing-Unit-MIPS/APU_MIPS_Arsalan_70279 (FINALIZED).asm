#  Arithmetic Processing Unit (APU) Project 7

.data

# String constants 
banner:      .asciiz "\n====================================================\n"
title:       .asciiz "   ARITHMETIC PROCESSING UNIT  "
div:         .asciiz "----------------------------------------------------\n"
nl:          .asciiz "\n"

hdr_arith:   .asciiz "\n[MODULE 2]  ARITHMETIC ENGINE ADD / SUB / MUL\n"
hdr_logic:   .asciiz "\n[MODULE 3]  LOGICAL OPS  AND / OR / SLL / SRL\n"
hdr_cache:   .asciiz "\n[MODULE 4]  CACHE SIMULATION Direct-Mapped (4 Lines)\n"
hdr_mmu:     .asciiz "\n[MODULE 5]  ADDRESS TRANSLATION Virtual to Physical\n"
hdr_perf:    .asciiz "\n[MODULE 6]  PERFORMANCE METRICS\n"

s_iter:      .asciiz "  i="
s_ai:        .asciiz "  A[i]="
s_ai1:       .asciiz "  A[i+1]="
s_add:       .asciiz "  ADD="
s_sub:       .asciiz "  SUB="
s_mul:       .asciiz "  MUL="

s_op1:       .asciiz "  Operand1  = "
s_op2:       .asciiz "  Operand2  = "
s_and:       .asciiz "  AND       = "
s_or:        .asciiz "  OR        = "
s_sll:       .asciiz "  SLL (<<2) = "
s_srl:       .asciiz "  SRL (>>1) = "

s_acc:       .asciiz "  Access #"
s_cidx:      .asciiz "  Index="
s_tag:       .asciiz "  Tag="
s_hit:       .asciiz "  [HIT]\n"
s_miss:      .asciiz "  [MISS]\n"

s_virt:      .asciiz "  VAddr=0x"
s_vpn:       .asciiz "  VPN="
s_off:       .asciiz "  Off="
s_pfn:       .asciiz "  PFN="
s_phys:      .asciiz "  PAddr=0x"

s_icount:    .asciiz "  Instruction Count : "
s_hits:      .asciiz "  Cache Hits        : "
s_misses:    .asciiz "  Cache Misses      : "
s_hitrate:   .asciiz "  Hit Rate          : "
s_missrate:  .asciiz "  Miss Rate         : "
s_cpi:       .asciiz "  Estimated CPI     : "
s_pct:       .asciiz "%\n"
s_done:      .asciiz "\n  ** APU Execution Complete **\n"

#  Module 1: Data Memory 
# 12 signed integers: positive, negative, and zero values
A:          .word  15, -8, 23, 0, -17, 42, 7, -3, 56, -11, 30, 9

# Output arrays for arithmetic results
R_add:      .word  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
R_sub:      .word  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
R_mul:      .word  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

# Direct-mapped cache: 4 lines, tags initialised to -1 (invalid)
cache_tags:  .word -1, -1, -1, -1

# Page table: VPN 0-7 mapped to physical frame numbers
page_table:  .word  3, 7, 1, 5, 0, 6, 2, 4


.text
.globl main

main:
    li    $s0, 0
    li    $s1, 0
    li    $s2, 0
    li    $s3, 0
    li    $s7, 12

    la    $s4, A
    la    $s5, cache_tags
    la    $s6, page_table

    li    $v0, 4
    la    $a0, banner
    syscall
    la    $a0, title
    syscall
    la    $a0, banner
    syscall

    jal   mod_arithmetic
    jal   mod_logical
    jal   mod_cache
    jal   mod_mmu
    jal   mod_metrics

    li    $v0, 10
    syscall

#  MODULE 2 ARITHMETIC ENGINE
#  Iterates i=0..11, computes ADD/SUB/MUL on pairs A[i], A[i+1].
#  A[11] pairs with A[0] to avoid out-of-bounds access.

mod_arithmetic:
    addi  $sp, $sp, -4
    sw    $ra, 0($sp)

    li    $v0, 4
    la    $a0, hdr_arith
    syscall
    la    $a0, div
    syscall

    li    $t0, 0                     # i = 0

arith_loop:
    beq   $t0, $s7, arith_end

    sll   $t6, $t0, 2
    add   $t6, $s4, $t6
    lw    $t1, 0($t6)                # load A[i]
    addi  $s0, $s0, 2

    addi  $t7, $t0, 1
    beq   $t7, $s7, load_wrap
    sll   $t7, $t7, 2
    add   $t7, $s4, $t7
    lw    $t2, 0($t7)                # load A[i+1]
    addi  $s0, $s0, 2
    j     do_arith

load_wrap:
    lw    $t2, 0($s4)                # A[11] pairs with A[0]
    addi  $s0, $s0, 1

do_arith:
    add   $t3, $t1, $t2
    sub   $t4, $t1, $t2
    mul   $t5, $t1, $t2
    addi  $s0, $s0, 3

    sll   $t6, $t0, 2
    la    $t7, R_add
    add   $t7, $t7, $t6
    sw    $t3, 0($t7)

    la    $t7, R_sub
    add   $t7, $t7, $t6
    sw    $t4, 0($t7)

    la    $t7, R_mul
    add   $t7, $t7, $t6
    sw    $t5, 0($t7)
    addi  $s0, $s0, 6

    li    $v0, 4
    la    $a0, s_iter
    syscall
    li    $v0, 1
    move  $a0, $t0
    syscall

    li    $v0, 4
    la    $a0, s_ai
    syscall
    li    $v0, 1
    move  $a0, $t1
    syscall

    li    $v0, 4
    la    $a0, s_ai1
    syscall
    li    $v0, 1
    move  $a0, $t2
    syscall

    li    $v0, 4
    la    $a0, s_add
    syscall
    li    $v0, 1
    move  $a0, $t3
    syscall

    li    $v0, 4
    la    $a0, s_sub
    syscall
    li    $v0, 1
    move  $a0, $t4
    syscall

    li    $v0, 4
    la    $a0, s_mul
    syscall
    li    $v0, 1
    move  $a0, $t5
    syscall

    li    $v0, 4
    la    $a0, nl
    syscall

    addi  $t0, $t0, 1
    addi  $s0, $s0, 1
    j     arith_loop

arith_end:
    lw    $ra, 0($sp)
    addi  $sp, $sp, 4
    jr    $ra


#  MODULE 3 LOGICAL OPERATIONS
#  Uses A[2]=23 and A[4]=-17 as operands.
#  Demonstrates: AND, OR, SLL (x4), SRL (/2)

mod_logical:
    addi  $sp, $sp, -4
    sw    $ra, 0($sp)

    li    $v0, 4
    la    $a0, hdr_logic
    syscall
    la    $a0, div
    syscall

    lw    $t1,  8($s4)               # A[2] = 23
    lw    $t2, 16($s4)               # A[4] = -17
    addi  $s0, $s0, 2

    li    $v0, 4
    la    $a0, s_op1
    syscall
    li    $v0, 1
    move  $a0, $t1
    syscall
    li    $v0, 4
    la    $a0, nl
    syscall

    li    $v0, 4
    la    $a0, s_op2
    syscall
    li    $v0, 1
    move  $a0, $t2
    syscall
    li    $v0, 4
    la    $a0, nl
    syscall

    and   $t3, $t1, $t2
    addi  $s0, $s0, 1
    li    $v0, 4
    la    $a0, s_and
    syscall
    li    $v0, 1
    move  $a0, $t3
    syscall
    li    $v0, 4
    la    $a0, nl
    syscall

    or    $t3, $t1, $t2
    addi  $s0, $s0, 1
    li    $v0, 4
    la    $a0, s_or
    syscall
    li    $v0, 1
    move  $a0, $t3
    syscall
    li    $v0, 4
    la    $a0, nl
    syscall

    sll   $t3, $t1, 2
    addi  $s0, $s0, 1
    li    $v0, 4
    la    $a0, s_sll
    syscall
    li    $v0, 1
    move  $a0, $t3
    syscall
    li    $v0, 4
    la    $a0, nl
    syscall

    srl   $t3, $t1, 1
    addi  $s0, $s0, 1
    li    $v0, 4
    la    $a0, s_srl
    syscall
    li    $v0, 1
    move  $a0, $t3
    syscall
    li    $v0, 4
    la    $a0, nl
    syscall

    lw    $ra, 0($sp)
    addi  $sp, $sp, 4
    jr    $ra

#  MODULE 4 CACHE SIMULATION
#  4-entry direct-mapped cache.
#  index = word_address & 3   (mod 4)
#  tag   = word_address >> 2
#  On miss: update tag array.

mod_cache:
    addi  $sp, $sp, -4
    sw    $ra, 0($sp)

    li    $v0, 4
    la    $a0, hdr_cache
    syscall
    la    $a0, div
    syscall

    li    $t7, -1
    sw    $t7,  0($s5)
    sw    $t7,  4($s5)
    sw    $t7,  8($s5)
    sw    $t7, 12($s5)
    addi  $s0, $s0, 4

    li    $t0, 0

cache_loop:
    beq   $t0, $s7, cache_end

    sll   $t6, $t0, 2
    add   $t6, $s4, $t6             # byte address of A[i]
    srl   $t7, $t6, 2               # word address

    andi  $t8, $t7, 3               # cache index = word_addr % 4
    srl   $t9, $t7, 2               # tag         = word_addr / 4

    sll   $t7, $t8, 2
    add   $t7, $s5, $t7
    lw    $t7, 0($t7)               # stored tag at cache line
    addi  $s0, $s0, 3

    addi  $s3, $s3, 1

    li    $v0, 4
    la    $a0, s_acc
    syscall
    li    $v0, 1
    move  $a0, $t0
    syscall

    li    $v0, 4
    la    $a0, s_cidx
    syscall
    li    $v0, 1
    move  $a0, $t8
    syscall

    li    $v0, 4
    la    $a0, s_tag
    syscall
    li    $v0, 1
    move  $a0, $t9
    syscall

    beq   $t7, $t9, cache_hit

cache_miss:
    addi  $s2, $s2, 1
    addi  $s0, $s0, 2
    sll   $t7, $t8, 2
    add   $t7, $s5, $t7
    sw    $t9, 0($t7)               # fill cache line with new tag
    addi  $s0, $s0, 1
    li    $v0, 4
    la    $a0, s_miss
    syscall
    j     cache_next

cache_hit:
    addi  $s1, $s1, 1
    addi  $s0, $s0, 1
    li    $v0, 4
    la    $a0, s_hit
    syscall

cache_next:
    addi  $t0, $t0, 1
    addi  $s0, $s0, 1
    j     cache_loop

cache_end:
    lw    $ra, 0($sp)
    addi  $sp, $sp, 4
    jr    $ra

#  MODULE 5 ADDRESS TRANSLATION (MMU)
#  Virtual address format: [upper bits = VPN | lower 4 bits = offset]
#  Physical address: (page_table[VPN] << 4) | offset
#  Translates first 8 array element addresses.

mod_mmu:
    addi  $sp, $sp, -4
    sw    $ra, 0($sp)

    li    $v0, 4
    la    $a0, hdr_mmu
    syscall
    la    $a0, div
    syscall

    li    $t0, 0
    li    $t7, 8                    # translate 8 addresses

mmu_loop:
    beq   $t0, $t7, mmu_end

    sll   $t6, $t0, 2
    add   $t1, $s4, $t6             # virtual address of A[i]
    addi  $s0, $s0, 2

    andi  $t2, $t1, 0xF             # page offset (lower 4 bits)
    srl   $t3, $t1, 4
    andi  $t3, $t3, 0x7             # VPN (3 bits, range 0-7)
    addi  $s0, $s0, 3

    sll   $t4, $t3, 2
    add   $t4, $s6, $t4
    lw    $t4, 0($t4)               # PFN = page_table[VPN]
    addi  $s0, $s0, 2

    sll   $t5, $t4, 4
    or    $t5, $t5, $t2             # physical address
    addi  $s0, $s0, 2

    li    $v0, 4
    la    $a0, s_virt
    syscall
    li    $v0, 34
    move  $a0, $t1
    syscall

    li    $v0, 4
    la    $a0, s_vpn
    syscall
    li    $v0, 1
    move  $a0, $t3
    syscall

    li    $v0, 4
    la    $a0, s_off
    syscall
    li    $v0, 1
    move  $a0, $t2
    syscall

    li    $v0, 4
    la    $a0, s_pfn
    syscall
    li    $v0, 1
    move  $a0, $t4
    syscall

    li    $v0, 4
    la    $a0, s_phys
    syscall
    li    $v0, 34
    move  $a0, $t5
    syscall

    li    $v0, 4
    la    $a0, nl
    syscall

    addi  $t0, $t0, 1
    addi  $s0, $s0, 1
    j     mmu_loop

mmu_end:
    lw    $ra, 0($sp)
    addi  $sp, $sp, 4
    jr    $ra

#  MODULE 6 PERFORMANCE METRICS
#  Computes: hit rate, miss rate, estimated CPI
#  CPI = BASE_CPI(1) + (miss_count * MISS_PENALTY(10)) / total_accesses

mod_metrics:
    addi  $sp, $sp, -4
    sw    $ra, 0($sp)

    li    $v0, 4
    la    $a0, hdr_perf
    syscall
    la    $a0, div
    syscall

    li    $v0, 4
    la    $a0, s_icount
    syscall
    li    $v0, 1
    move  $a0, $s0
    syscall
    li    $v0, 4
    la    $a0, nl
    syscall

    li    $v0, 4
    la    $a0, s_hits
    syscall
    li    $v0, 1
    move  $a0, $s1
    syscall
    li    $v0, 4
    la    $a0, nl
    syscall

    li    $v0, 4
    la    $a0, s_misses
    syscall
    li    $v0, 1
    move  $a0, $s2
    syscall
    li    $v0, 4
    la    $a0, nl
    syscall

    beq   $s3, $zero, metrics_end

    mul   $t0, $s1, 100
    div   $t0, $s3
    mflo  $t0                       # hit rate %

    mul   $t1, $s2, 100
    div   $t1, $s3
    mflo  $t1                       # miss rate %

    li    $v0, 4
    la    $a0, s_hitrate
    syscall
    li    $v0, 1
    move  $a0, $t0
    syscall
    li    $v0, 4
    la    $a0, s_pct
    syscall

    li    $v0, 4
    la    $a0, s_missrate
    syscall
    li    $v0, 1
    move  $a0, $t1
    syscall
    li    $v0, 4
    la    $a0, s_pct
    syscall

    mul   $t2, $s2, 10
    div   $t2, $s3
    mflo  $t2
    addi  $t2, $t2, 1               # CPI = 1 + miss_penalty_contribution

    li    $v0, 4
    la    $a0, s_cpi
    syscall
    li    $v0, 1
    move  $a0, $t2
    syscall
    li    $v0, 4
    la    $a0, nl
    syscall

metrics_end:
    li    $v0, 4
    la    $a0, s_done
    syscall
    la    $a0, banner
    syscall

    lw    $ra, 0($sp)
    addi  $sp, $sp, 4
    jr    $ra
