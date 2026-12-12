foreach ($p in @("$env:USERPROFILE\iverilog\bin", "C:\iverilog\bin")) {
    if (Test-Path $p) { $env:Path = "$p;$env:Path" }
}
Push-Location (Split-Path $PSScriptRoot -Parent)

try {
    New-Item -ItemType Directory -Force -Path "sim" | Out-Null
    $rtl = (Get-ChildItem "rtl\*.v" | Sort-Object Name).FullName

    & iverilog -o sim/sim_all.out -s tb_all_programs @rtl tb/top/tb_all_programs.v

    if ($LASTEXITCODE -eq 0) {
        vvp sim/sim_all.out
    } else {
        Write-Host "Falha na compilacao!" -ForegroundColor Red
        exit $LASTEXITCODE
    }
} finally {
    Pop-Location
}
