@echo off
if exist "%USERPROFILE%\iverilog\bin" set "PATH=%USERPROFILE%\iverilog\bin;%USERPROFILE%\iverilog\gtkwave\bin;%PATH%"
if exist "C:\iverilog\bin" set "PATH=C:\iverilog\bin;C:\iverilog\gtkwave\bin;%PATH%"
pushd "%~dp0.."

if not exist sim mkdir sim

echo ========================================
echo   Compilando Processador RISC-V...
echo ========================================
iverilog -o sim/sim_riscv.out -s testbench rtl/*.v tb/top/testbench.v

if %errorlevel% neq 0 (
    echo.
    echo [ERRO] Falha na compilacao!
    popd
    pause
    exit /b %errorlevel%
)

echo.
echo ========================================
echo   Executando Simulacao (vvp)...
echo ========================================
vvp sim/sim_riscv.out

if exist sim\riscvtest.vcd (
    echo.
    echo ========================================
    echo   Abrindo formas de onda no GTKWave...
    echo ========================================
    start gtkwave sim/riscvtest.vcd
)

popd
pause
