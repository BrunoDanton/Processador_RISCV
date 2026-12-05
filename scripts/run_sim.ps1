foreach ($p in @("C:\iverilog\gtkwave\bin", "$env:USERPROFILE\iverilog\gtkwave\bin", "C:\iverilog\bin", "$env:USERPROFILE\iverilog\bin")) {
    if (Test-Path $p) { $env:Path = "$p;$env:Path" }
}

$rootDir = Split-Path $PSScriptRoot -Parent
Push-Location $rootDir

try {
    if (-not (Get-Command iverilog -ErrorAction SilentlyContinue)) {
        Write-Host "ERRO: iverilog nao encontrado no PATH." -ForegroundColor Red
        exit 1
    }

    New-Item -ItemType Directory -Force -Path "sim" | Out-Null
    $rtl = (Get-ChildItem "rtl\*.v" | Sort-Object Name).FullName

    Write-Host "Compilando processador RISC-V..." -ForegroundColor Cyan
    & iverilog -o sim/sim_riscv.out -s testbench @rtl tb/top/testbench.v

    if ($LASTEXITCODE -eq 0) {
        Write-Host "`nExecutando simulacao..." -ForegroundColor Cyan
        & vvp sim/sim_riscv.out

        $vcdPath = Join-Path $rootDir "sim\riscvtest.vcd"
        if (Test-Path $vcdPath) {
            $gtkwaveCmd = Get-Command gtkwave -ErrorAction SilentlyContinue
            if ($gtkwaveCmd) {
                Write-Host "`nAbrindo GTKWave com as formas de onda..." -ForegroundColor Green
                Start-Process -FilePath $gtkwaveCmd.Source -ArgumentList "`"$vcdPath`"" -WorkingDirectory $rootDir
            } else {
                Write-Host "`nVCD gerado em $vcdPath (gtkwave nao encontrado no PATH)." -ForegroundColor Yellow
            }
        }
    } else {
        Write-Host "Falha na compilacao!" -ForegroundColor Red
        exit $LASTEXITCODE
    }
} finally {
    Pop-Location
}
