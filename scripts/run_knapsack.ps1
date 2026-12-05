param(
    [string]$InputFile = ""
)

foreach ($p in @("$env:USERPROFILE\iverilog\bin", "C:\iverilog\bin")) {
    if (Test-Path $p) { $env:Path = "$p;$env:Path" }
}
Push-Location (Split-Path $PSScriptRoot -Parent)

try {
    New-Item -ItemType Directory -Force -Path "sim" | Out-Null
    $rtl = (Get-ChildItem "rtl\*.v" | Sort-Object Name).FullName

    & iverilog -o sim/sim_knapsack.out -s tb_knapsack @rtl tb/top/tb_knapsack.v

    if ($LASTEXITCODE -eq 0) {
        if ($InputFile -ne "") {
            vvp sim/sim_knapsack.out "+INPUT=$InputFile"
        } else {
            vvp sim/sim_knapsack.out
        }
    } else {
        Write-Host "Falha na compilacao!" -ForegroundColor Red
        exit $LASTEXITCODE
    }
} finally {
    Pop-Location
}
