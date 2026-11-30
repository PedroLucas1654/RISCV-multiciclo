"""Gera cronogramas a partir dos VCDs reais da versão integrada."""

from bisect import bisect_right
from pathlib import Path

import matplotlib.pyplot as plt


FIGURAS = Path(__file__).resolve().parents[1] / "figuras"


def ler_vcd(caminho):
    sinais = {}
    codigos = {}
    escopos = []
    tempo = 0
    corpo = False

    for linha in caminho.read_text(encoding="ascii").splitlines():
        partes = linha.split()
        if not corpo:
            if linha.startswith("$scope"):
                escopos.append(partes[2])
            elif linha.startswith("$upscope"):
                escopos.pop()
            elif linha.startswith("$var"):
                codigo = partes[3]
                nome = partes[4].split("[")[0]
                completo = ".".join(escopos + [nome])
                codigos.setdefault(codigo, []).append(completo)
                sinais[completo] = []
            elif linha == "$enddefinitions $end":
                corpo = True
        elif linha.startswith("#"):
            tempo = int(linha[1:]) / 1_000_000  # VCD do GHDL: 1 fs
        elif linha.startswith("b") and len(partes) == 2:
            for nome in codigos.get(partes[1], []):
                sinais[nome].append((tempo, partes[0][1:]))
        elif linha and linha[0] in "01xXzZ":
            for nome in codigos.get(linha[1:], []):
                sinais[nome].append((tempo, linha[0]))
    return sinais


def valor(sinais, nome, instante):
    eventos = sinais["tb_processador.dut." + nome]
    posicao = bisect_right([t for t, _ in eventos], instante) - 1
    return eventos[posicao][1]


def hexa(sinais, nome, instante):
    return f"{int(valor(sinais, nome, instante), 2):08X}"


def trilha(ax, sinais, nome, inicio, fim, base, criterio):
    eventos = sinais["tb_processador.dut." + nome]
    pontos = [(inicio, valor(sinais, nome, inicio))]
    pontos += [(t, v) for t, v in eventos if inicio < t < fim]
    pontos.append((fim, pontos[-1][1]))
    tempos = [t for t, _ in pontos]
    niveis = [base + 0.65 * criterio(v) for _, v in pontos]
    ax.step(tempos, niveis, where="post", color="black", linewidth=1.3)


def painel(ax, sinais, titulo, inicio, execucao, fim, tipo):
    ax.axvspan(execucao[0], execucao[1], color="0.90", zorder=0)
    if tipo == "branch":
        linhas = [
            ("PCWriteCond", "pcwritecond", lambda v: v == "1"),
            ("cond_ula", "cond_ula", lambda v: v == "1"),
            ("PCWrite", "pcwrite", lambda v: v == "1"),
        ]
    else:
        operacao = "11" if tipo == "imm" else "10"
        linhas = [
            ("ALUOp ativo", "aluop", lambda v, op=operacao: v == op),
            ("ALUOutWrite", "aluoutwrite", lambda v: v == "1"),
            ("RegWrite", "regwrite", lambda v: v == "1"),
        ]
    for i, (_, nome, criterio) in enumerate(linhas):
        trilha(ax, sinais, nome, inicio, fim, 2 - i, criterio)

    ax.set_yticks([2.32, 1.32, 0.32], [item[0] for item in linhas])
    ax.set_ylim(-0.10, 2.85)
    ax.set_xlim(inicio, fim)
    ax.grid(axis="x", color="0.82", linewidth=0.5)
    ax.set_title(titulo, loc="left", fontsize=10, pad=7)
    ax.tick_params(axis="both", labelsize=8)
    ax.set_xlabel("Tempo (ns)", fontsize=8)

    t = execucao[0] + 1
    if tipo == "branch":
        dados = (f"PC instr.=0x{hexa(sinais, 'pc_instr', t)}; "
                 f"PC antes=0x{hexa(sinais, 'pc_atual', t)}; "
                 f"PC depois=0x{hexa(sinais, 'pc_atual', execucao[1] + 1)}")
    else:
        dados = (f"A=0x{hexa(sinais, 'entrada_ula_a', t)}; "
                 f"B=0x{hexa(sinais, 'entrada_ula_b', t)}; "
                 f"Z=0x{hexa(sinais, 'resultado_ula', t)}")
    ax.text(0.01, -0.52, dados, transform=ax.transAxes, fontsize=8)


def salvar(nome_vcd, nome_pdf, casos, tipo):
    sinais = ler_vcd(FIGURAS / nome_vcd)
    fig, eixos = plt.subplots(len(casos), 1, figsize=(8.1, 2.35 * len(casos)))
    for eixo, (titulo, inicio, execucao, fim) in zip(eixos, casos):
        painel(eixo, sinais, titulo, inicio, execucao, fim, tipo)
    fig.subplots_adjust(left=0.19, right=0.98, top=0.95, bottom=0.09,
                        hspace=1.02)
    fig.savefig(FIGURAS / nome_pdf, bbox_inches="tight")
    plt.close(fig)


salvar("ondas_imm_integrada.vcd", "onda_imm.pdf", [
    ("ORI com rs1 = -10", 265, (275, 285), 300),
    ("ANDI com rs1 = -10", 345, (355, 365), 380),
    ("XORI com rs1 = -10", 425, (435, 445), 460),
], "imm")

salvar("ondas_shift_integrada.vcd", "onda_shift.pdf", [
    ("SRL: 0x80000000 por 1", 745, (755, 765), 780),
    ("SRA: 0x80000000 por 1", 1065, (1075, 1085), 1100),
], "shift")

salvar("ondas_branch_integrada.vcd", "onda_branch.pdf", [
    ("BLT tomado: -1 < 5", 185, (195, 205), 220),
    ("BLT não tomado: 5 < -1", 295, (305, 315), 330),
], "branch")

print("Figuras geradas a partir dos três VCDs da main integrada.")
