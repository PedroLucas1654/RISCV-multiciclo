param(
    [Parameter(Mandatory = $true)]
    [string]$FonteProcessador
)

$ErrorActionPreference = 'Stop'
$raizRelatorio = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$fonte = (Resolve-Path $FonteProcessador).Path
$revisao = (& git -C $fonte rev-parse HEAD).Trim()
if ($revisao -ne '31be360c5e588b97dfb41845f02335c5fa7f0ff2') {
    throw "A fonte deve estar na revisao integrada 31be360. Revisao recebida: $revisao"
}

$temporario = Join-Path ([IO.Path]::GetTempPath()) ('oac-relatorio-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $temporario | Out-Null
New-Item -ItemType Directory -Path (Join-Path $temporario 'tests/extra') -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $temporario 'relatorio_final/evidencias') -Force | Out-Null

Copy-Item -LiteralPath (Join-Path $fonte 'tests/programa_imm.hex') -Destination (Join-Path $temporario 'tests/programa_imm.hex')
Copy-Item -LiteralPath (Join-Path $fonte 'tests/programa_branch.hex') -Destination (Join-Path $temporario 'tests/programa_branch.hex')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'programa_extra.hex') -Destination (Join-Path $temporario 'tests/extra/programa_extra.hex')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'programa_shift.hex') -Destination (Join-Path $temporario 'relatorio_final/evidencias/programa_shift.hex')

$modulos = @(
    'PC.vhd', 'xRegs.vhd', 'Ula.vhd', 'geradorImediato.vhd',
    'registrador.vhd', 'Mem.vhd', 'ControleULA.vhd',
    'Controle.vhd', 'RiscVMulticiclo.vhd'
) | ForEach-Object { Join-Path $fonte $_ }

$testes = @(
    @{ Nome = 'imm_inicial'; Memoria = Join-Path $fonte 'tests/MemoriaTeste.vhd'; Vcd = 'ondas_imm_inicial_integrada.vcd' },
    @{ Nome = 'imm_extra'; Memoria = Join-Path $PSScriptRoot 'MemoriaTesteExtra.vhd'; Vcd = 'ondas_imm_integrada.vcd' },
    @{ Nome = 'shift'; Memoria = Join-Path $PSScriptRoot 'MemoriaShiftTeste.vhd'; Vcd = 'ondas_shift_integrada.vcd' },
    @{ Nome = 'branch'; Memoria = Join-Path $fonte 'tests/MemoriaBranchTeste.vhd'; Vcd = 'ondas_branch_integrada.vcd' }
)

Push-Location $temporario
try {
    foreach ($teste in $testes) {
        $trabalho = Join-Path $temporario $teste.Nome
        New-Item -ItemType Directory -Path $trabalho | Out-Null
        & ghdl -a --std=08 --workdir=$trabalho @modulos $teste.Memoria (Join-Path $fonte 'tbRISCV.vhd')
        if ($LASTEXITCODE -ne 0) { throw "Falha na analise: $($teste.Nome)" }
        & ghdl -e --std=08 --workdir=$trabalho tb_Processador
        if ($LASTEXITCODE -ne 0) { throw "Falha na elaboracao: $($teste.Nome)" }
        $onda = Join-Path $raizRelatorio ('figuras/' + $teste.Vcd)
        $registro = Join-Path $PSScriptRoot ('resultado_' + $teste.Nome + '.txt')
        & ghdl -r --std=08 --workdir=$trabalho tb_Processador --vcd=$onda 2>&1 | Tee-Object -FilePath $registro
        if ($LASTEXITCODE -ne 0) { throw "Falha na simulacao: $($teste.Nome)" }
        Write-Output "Simulacao concluida: $($teste.Nome)"
    }
}
finally {
    Pop-Location
}

Write-Output "Arquivos temporarios de compilacao: $temporario"
