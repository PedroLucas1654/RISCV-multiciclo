# Relatório final — Grupo 14

O relatório foi elaborado com base na revisão integrada `31be360c5e588b97dfb41845f02335c5fa7f0ff2` da `main` remota. O arquivo `relatorio_final.pdf` tem 15 páginas. Os módulos VHDL do processador não foram alterados nesta etapa.

## Compilação do PDF

No diretório `relatorio_final`, com MiKTeX ou TeX Live e `pdflatex` disponível:

```powershell
pdflatex -interaction=nonstopmode -halt-on-error relatorio_final.tex
pdflatex -interaction=nonstopmode -halt-on-error relatorio_final.tex
```

A segunda passagem atualiza o sumário, as citações e as referências cruzadas. O documento usa `figuras/logo_unb_cortado.pdf` e as três figuras `figuras/onda_*.pdf`. O logotipo foi obtido dos arquivos digitais oficiais da UnB, indicados nas referências do relatório.

## Reprodução dos testes integrados

São necessários GHDL com suporte a VHDL 2008, PowerShell e uma cópia separada do repositório no commit `31be360`. Pode-se criar uma cópia com `git worktree add --detach <diretorio-temporario> 31be360`, sem alterar a branch atual. A partir da raiz deste projeto:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\relatorio_final\evidencias\executar_testes.ps1 -FonteProcessador 'C:\caminho\para\main-integrada'
```

O script analisa e elabora os nove módulos do processador, uma arquitetura de memória de teste por vez e `tbRISCV.vhd`. Ele cria diretórios de compilação temporários, carrega os programas hexadecimais a partir do endereço zero e salva os registros em `evidencias/resultado_*.txt`. Cada arquitetura de memória confere automaticamente os dados escritos por `SW`, encerra a simulação ao completar todos os casos e falha se o prazo for excedido. As quatro execuções esperadas são:

| Bateria | Verificações aprovadas | Término |
|---|---:|---:|
| Imm inicial | 24 | 2015 ns |
| Imm complementar | 26 | 2415 ns |
| Shift, preparado para este relatório | 14 | 1455 ns |
| Branch | 8 | 1175 ns |

Os VCDs são escritos em `figuras/`. Para recriar as figuras a partir dos VCDs reais, instale Python 3 com Matplotlib e execute, na raiz do projeto:

```powershell
python .\relatorio_final\evidencias\gerar_figuras.py
```

O assembly e o hexadecimal de Shift estão em `evidencias/`. Os arquivos de teste Imm complementar foram copiados para a mesma pasta porque sua origem local, `tests/extra`, não integra o commit analisado. Os testes Imm inicial e Branch vêm do próprio commit. O programa Shift foi montado com RARS 1.6; os programas hexadecimais estão incluídos para que o RARS não seja necessário para repetir as simulações no GHDL.

Não há evidência de simulação da versão integrada no ModelSim ou no EDA Playground. Essa validação exigida pelo enunciado continua pendente.
