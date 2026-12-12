param(
    [string]$Module = ""
)

foreach ($p in @("$env:USERPROFILE\iverilog\bin", "C:\iverilog\bin")) {
    if (Test-Path $p) { $env:Path = "$p;$env:Path" }
}
Push-Location (Split-Path $PSScriptRoot -Parent)

try {
    New-Item -ItemType Directory -Force -Path "sim\unit", "sim\integracao" | Out-Null
    $rtl = (Get-ChildItem "rtl\*.v" | Sort-Object Name).FullName

    function Invoke-TestSuite {
        param(
            [string]$Title,
            [System.IO.FileInfo[]]$Testbenches,
            [string]$OutDir
        )

        Write-Host "`n$Title" -ForegroundColor Cyan
        $ok = 0
        $falha = 0

        foreach ($tb in $Testbenches) {
            $nome = $tb.BaseName
            $out  = "$OutDir/$nome.vvp"

            & iverilog -g2012 -Wall -Wno-timescale -s $nome -o $out @rtl $tb.FullName
            if ($LASTEXITCODE -ne 0) {
                Write-Host "[ NAO COMPILOU ] $nome" -ForegroundColor Red
                $falha++
                continue
            }

            $saida = & vvp $out | Where-Object { $_ -notmatch '\$finish called' }
            $saida | ForEach-Object { Write-Host $_ }

            if (($saida -match "FALHOU") -or -not ($saida -match "TESTE OK")) {
                $falha++
            } else {
                $ok++
            }
        }

        Write-Host "Resultado ${Title}: $ok OK, $falha com falha." -ForegroundColor $(if ($falha -eq 0) { "Green" } else { "Red" })
        return @{ Ok = $ok; Falha = $falha }
    }

    $totalOk = 0
    $totalFalha = 0

    if ($Module -ne "") {
        $unitTbs = @(Get-Item "tb/unidade/tb_$Module.v")
        $resUnit = Invoke-TestSuite -Title "Testes Unitarios" -Testbenches $unitTbs -OutDir "sim/unit"
        $totalOk += $resUnit.Ok
        $totalFalha += $resUnit.Falha
    } else {
        $unitTbs = Get-ChildItem "tb/unidade/tb_*.v" | Sort-Object Name
        $resUnit = Invoke-TestSuite -Title "Testes Unitarios" -Testbenches $unitTbs -OutDir "sim/unit"
        $totalOk += $resUnit.Ok
        $totalFalha += $resUnit.Falha

        $intTbs = Get-ChildItem "tb/integracao/tb_int_*.v" | Sort-Object Name
        $resInt = Invoke-TestSuite -Title "Testes de Integracao" -Testbenches $intTbs -OutDir "sim/integracao"
        $totalOk += $resInt.Ok
        $totalFalha += $resInt.Falha
    }

    Write-Host "`n==================== [ RESUMO GERAL ] ====================" -ForegroundColor Cyan
    Write-Host "Total: $totalOk OK, $totalFalha com falha." -ForegroundColor $(if ($totalFalha -eq 0) { "Green" } else { "Red" })
    if ($totalFalha -ne 0) { exit 1 }
} finally {
    Pop-Location
}
