.text
.globl main
main:
    addi x1, x0, 1
    addi x2, x0, 0
    addi x3, x0, 1
    addi x4, x0, 31
    addi x5, x0, 32
    addi x6, x0, -8
    lui  x7, 0x80000
    lui  x10, 2

    # SLL: quantidades 0, 1, 31 e 32
    sll x11, x1, x2
    sw  x11, 0(x10)
    sll x11, x1, x3
    sw  x11, 4(x10)
    sll x11, x1, x4
    sw  x11, 8(x10)
    sll x11, x1, x5
    sw  x11, 12(x10)

    # SRL com o bit mais significativo ligado
    srl x11, x7, x2
    sw  x11, 16(x10)
    srl x11, x7, x3
    sw  x11, 20(x10)
    srl x11, x7, x4
    sw  x11, 24(x10)
    srl x11, x7, x5
    sw  x11, 28(x10)

    # SRA preserva o sinal
    sra x11, x7, x2
    sw  x11, 32(x10)
    sra x11, x7, x3
    sw  x11, 36(x10)
    sra x11, x7, x4
    sw  x11, 40(x10)
    sra x11, x7, x5
    sw  x11, 44(x10)

    # Mesmo valor negativo em SRL e SRA
    srl x11, x6, x3
    sw  x11, 48(x10)
    sra x11, x6, x3
    sw  x11, 52(x10)

fim:
    jal x0, fim
