.text
.globl main
main:
    addi x1, x0, -10
    lui  x4, 0xA5A5A
    addi x4, x4, 0x5A5
    lui  x5, 0x0F0F1
    addi x5, x5, -241
    lui  x6, 0x80000

    # rs1 negativo
    ori  x2, x1, 12
    sw   x2, 512(x0)
    andi x2, x1, 12
    sw   x2, 516(x0)
    xori x2, x1, 12
    sw   x2, 520(x0)

    # Padroes de 32 bits
    ori  x2, x4, 240
    sw   x2, 524(x0)
    andi x2, x4, 240
    sw   x2, 528(x0)
    xori x2, x4, -1
    sw   x2, 532(x0)
    ori  x2, x6, 2047
    sw   x2, 536(x0)
    andi x2, x6, -1
    sw   x2, 540(x0)
    xori x2, x6, -1
    sw   x2, 544(x0)

    # Tres operacoes seguidas, cada uma usa o resultado anterior
    ori  x10, x4, 240
    andi x11, x10, 255
    xori x12, x11, 170
    sw   x10, 548(x0)
    sw   x11, 552(x0)
    sw   x12, 556(x0)

    # Destino igual a origem
    ori  x13, x4, 240
    andi x13, x13, 255
    xori x13, x13, 170
    sw   x13, 560(x0)

    # x0 como origem
    ori  x2, x0, 291
    sw   x2, 564(x0)
    andi x2, x0, -1
    sw   x2, 568(x0)
    xori x2, x0, -1
    sw   x2, 572(x0)

    # x0 como destino
    ori  x0, x4, 291
    sw   x0, 576(x0)
    andi x0, x4, 0
    sw   x0, 580(x0)
    xori x0, x4, -1
    sw   x0, 584(x0)
    ori  x0, x0, -1
    sw   x0, 588(x0)

    # Alternancia entre imediato e tipo R
    ori  x14, x4, 240
    and  x15, x14, x5
    xori x16, x15, 170
    or   x17, x16, x5
    andi x18, x17, 255
    xor  x19, x18, x5
    sw   x14, 592(x0)
    sw   x15, 596(x0)
    sw   x16, 600(x0)
    sw   x17, 604(x0)
    sw   x18, 608(x0)
    sw   x19, 612(x0)

fim:
    jal x0, fim
