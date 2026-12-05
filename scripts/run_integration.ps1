foreach ($p in @("$env:USERPROFILE\iverilog\bin", "C:\iverilog\bin")) {
    if (Test-Path $p) { $env:Path = "$p;$env:Path" }
}
Push-Location (Split-Path $PSScriptRoot -Parent)

try {
    New-Item -ItemType Directory -Force -Path "sim\integracao" | Out-Null
    $rtl = (Get-ChildItem "rtl\*.v" | Sort-Object Name).FullName
    $tbs = Get-ChildItem "tb/integracao/tb_int_*.v" | Sort-Object Name

    $ok = 0
    $falha = 0

    foreach ($tb in $tbs) {
        $nome = $tb.BaseName
        $out  = "sim/integracao/$nome.vvp"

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

    Write-Host "`nResultado integracao: $ok OK, $falha com falha." -ForegroundColor $(if ($falha -eq 0) { "Green" } else { "Red" })
    if ($falha -ne 0) { exit 1 }
} finally {
    Pop-Location
}
