.text
.globl main
main:
    addi x1, x0, 5
    addi x2, x0, 7
    addi x3, x0, -1
    lui  x6, 2                 # base de dados: 0x2000

    # Cada teste grava 1 se o desvio for tomado e 0 caso contrario.
    blt  x3, x1, blt_tomado
    addi x5, x0, 0
    jal  x0, blt_fim
blt_tomado:
    addi x5, x0, 1
blt_fim:
    sw   x5, 0(x6)             # BLT: -1 < 5 (com sinal) -> tomado

    blt  x1, x3, blt_nt_tomado
    addi x5, x0, 0
    jal  x0, blt_nt_fim
blt_nt_tomado:
    addi x5, x0, 1
blt_nt_fim:
    sw   x5, 4(x6)             # BLT: 5 < -1 (com sinal) -> nao tomado

    bge  x1, x3, bge_tomado
    addi x5, x0, 0
    jal  x0, bge_fim
bge_tomado:
    addi x5, x0, 1
bge_fim:
    sw   x5, 8(x6)             # BGE: 5 >= -1 (com sinal) -> tomado

    bge  x3, x1, bge_nt_tomado
    addi x5, x0, 0
    jal  x0, bge_nt_fim
bge_nt_tomado:
    addi x5, x0, 1
bge_nt_fim:
    sw   x5, 12(x6)            # BGE: -1 >= 5 (com sinal) -> nao tomado

    bltu x1, x2, bltu_tomado
    addi x5, x0, 0
    jal  x0, bltu_fim
bltu_tomado:
    addi x5, x0, 1
bltu_fim:
    sw   x5, 16(x6)            # BLTU: 5 <u 7 -> tomado

    bltu x3, x2, bltu_nt_tomado
    addi x5, x0, 0
    jal  x0, bltu_nt_fim
bltu_nt_tomado:
    addi x5, x0, 1
bltu_nt_fim:
    sw   x5, 20(x6)            # BLTU: 0xffffffff <u 7 -> nao tomado

    bgeu x3, x2, bgeu_tomado
    addi x5, x0, 0
    jal  x0, bgeu_fim
bgeu_tomado:
    addi x5, x0, 1
bgeu_fim:
    sw   x5, 24(x6)            # BGEU: 0xffffffff >=u 7 -> tomado

    bgeu x2, x3, bgeu_nt_tomado
    addi x5, x0, 0
    jal  x0, bgeu_nt_fim
bgeu_nt_tomado:
    addi x5, x0, 1
bgeu_nt_fim:
    sw   x5, 28(x6)            # BGEU: 7 >=u 0xffffffff -> nao tomado

fim:
    jal  x0, fim
