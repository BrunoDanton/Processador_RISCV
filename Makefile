IVERILOG ?= iverilog
VVP      ?= vvp
RTL      := $(sort $(wildcard rtl/*.v))
UNIT_TBS := $(sort $(wildcard tb/unidade/tb_*.v))
INT_TBS  := $(sort $(wildcard tb/integracao/tb_int_*.v))
MODULE   ?=
INPUT    ?=

.PHONY: help all tests knapsack-test knapsack clean

ifeq ($(OS),Windows_NT)
  PS := powershell -NoProfile -ExecutionPolicy Bypass -Command
  ADD_PATH := foreach ($$p in @("$$env:USERPROFILE\iverilog\bin", "C:\iverilog\bin")) { if (Test-Path $$p) { $$env:Path = "$$p;$$env:Path" } };
endif

help:
	@echo Alvos disponiveis:
	@echo   make tests [MODULE=alu]                  - Testes unitarios e de integracao
	@echo   make knapsack-test                       - Teste automatizado do knapsack01 (5 casos)
	@echo   make knapsack [INPUT=arquivo.txt]        - Executa knapsack01 (arquivo ou teclado)
	@echo   make all                                 - Executa tests + knapsack-test
	@echo   make clean                               - Remove arquivos compilados em sim/

all: tests knapsack-test

tests:
ifeq ($(OS),Windows_NT)
	@$(PS) '$(ADD_PATH) \
	  New-Item -ItemType Directory -Force -Path "sim\unit","sim\integracao" | Out-Null; \
	  $$rtl = (Get-ChildItem "rtl\*.v" | Sort-Object Name).FullName; \
	  function Run-Suite([string]$$title, $$tbs, [string]$$outDir) { \
	    Write-Host "`n==================== [ $$title ] ====================" -ForegroundColor Cyan; \
	    $$ok = 0; $$falha = 0; \
	    foreach ($$tb in $$tbs) { \
	      $$n = $$tb.BaseName; $$o = "$$outDir/$$n.vvp"; \
	      & $(IVERILOG) -g2012 -Wall -Wno-timescale -s $$n -o $$o @rtl $$tb.FullName; \
	      if ($$LASTEXITCODE -ne 0) { Write-Host "[ NAO COMPILOU ] $$n" -ForegroundColor Red; $$falha++; continue } \
	      $$s = & $(VVP) $$o | Where-Object { $$_ -notmatch "\$$finish called" }; \
	      $$s | ForEach-Object { Write-Host $$_ }; \
	      if (($$s -match "FALHOU") -or -not ($$s -match "TESTE OK")) { $$falha++ } else { $$ok++ } \
	    } \
	    Write-Host "Resultado $${title}: $$ok OK, $$falha com falha." -ForegroundColor $$(if ($$falha -eq 0) { "Green" } else { "Red" }); \
	    return @{ Ok = $$ok; Falha = $$falha } \
	  } \
	  $$totOk = 0; $$totFalha = 0; \
	  if ("$(MODULE)" -ne "") { \
	    $$r = Run-Suite "TESTES UNITARIOS" @(Get-Item "tb/unidade/tb_$(MODULE).v") "sim/unit"; \
	    $$totOk += $$r.Ok; $$totFalha += $$r.Falha; \
	  } else { \
	    $$r1 = Run-Suite "TESTES UNITARIOS" (Get-ChildItem "tb/unidade/tb_*.v" | Sort-Object Name) "sim/unit"; \
	    $$r2 = Run-Suite "TESTES DE INTEGRACAO" (Get-ChildItem "tb/integracao/tb_int_*.v" | Sort-Object Name) "sim/integracao"; \
	    $$totOk = $$r1.Ok + $$r2.Ok; $$totFalha = $$r1.Falha + $$r2.Falha; \
	  } \
	  Write-Host "`n==================== [ RESUMO GERAL ] ====================" -ForegroundColor Cyan; \
	  Write-Host "Total: $$totOk OK, $$totFalha com falha." -ForegroundColor $$(if ($$totFalha -eq 0) { "Green" } else { "Red" }); \
	  if ($$totFalha -ne 0) { exit 1 }'
else
	@mkdir -p sim/unit sim/integracao
	@run_suite() { \
	  title="$$1"; out_dir="$$2"; shift 2; \
	  echo ""; echo "==================== [ $$title ] ===================="; \
	  ok=0; falha=0; \
	  for tb in "$$@"; do \
	    nome=$$(basename "$$tb" .v); out="$${out_dir}/$${nome}.vvp"; \
	    if ! $(IVERILOG) -g2012 -Wall -Wno-timescale -s "$$nome" -o "$$out" $(RTL) "$$tb"; then \
	      echo "[ NAO COMPILOU ] $$nome"; falha=$$((falha + 1)); continue; \
	    fi; \
	    saida=$$($(VVP) "$$out" | grep -v '\$$finish called' || true); \
	    printf '%s\n' "$$saida"; \
	    if printf '%s\n' "$$saida" | grep -q "FALHOU" || ! printf '%s\n' "$$saida" | grep -q "TESTE OK"; then \
	      falha=$$((falha + 1)); \
	    else ok=$$((ok + 1)); fi; \
	  done; \
	  echo "Resultado $${title}: $$ok OK, $$falha com falha."; \
	  tot_ok=$$((tot_ok + ok)); tot_falha=$$((tot_falha + falha)); \
	}; \
	tot_ok=0; tot_falha=0; \
	if [ -n "$(MODULE)" ]; then \
	  run_suite "TESTES UNITARIOS" "sim/unit" "tb/unidade/tb_$(MODULE).v"; \
	else \
	  run_suite "TESTES UNITARIOS" "sim/unit" $(UNIT_TBS); \
	  run_suite "TESTES DE INTEGRACAO" "sim/integracao" $(INT_TBS); \
	fi; \
	echo ""; echo "==================== [ RESUMO GERAL ] ===================="; \
	echo "Total: $$tot_ok OK, $$tot_falha com falha."; \
	[ "$$tot_falha" -eq 0 ]
endif

knapsack-test:
ifeq ($(OS),Windows_NT)
	@$(PS) '$(ADD_PATH) \
	  New-Item -ItemType Directory -Force -Path "sim" | Out-Null; \
	  $$rtl = (Get-ChildItem "rtl\*.v" | Sort-Object Name).FullName; \
	  & $(IVERILOG) -o sim/sim_all.out -s tb_all_programs @rtl tb/top/tb_all_programs.v; \
	  if ($$LASTEXITCODE -ne 0) { exit $$LASTEXITCODE } \
	  & $(VVP) sim/sim_all.out; exit $$LASTEXITCODE'
else
	@mkdir -p sim
	$(IVERILOG) -o sim/sim_all.out -s tb_all_programs $(RTL) tb/top/tb_all_programs.v
	$(VVP) sim/sim_all.out
endif

knapsack:
ifeq ($(OS),Windows_NT)
	@$(PS) '$(ADD_PATH) \
	  New-Item -ItemType Directory -Force -Path "sim" | Out-Null; \
	  $$rtl = (Get-ChildItem "rtl\*.v" | Sort-Object Name).FullName; \
	  & $(IVERILOG) -o sim/sim_knapsack.out -s tb_knapsack @rtl tb/top/tb_knapsack.v; \
	  if ($$LASTEXITCODE -ne 0) { exit $$LASTEXITCODE } \
	  if ("$(INPUT)" -ne "") { & $(VVP) sim/sim_knapsack.out "+INPUT=$(INPUT)" } else { & $(VVP) sim/sim_knapsack.out }'
else
	@mkdir -p sim
	$(IVERILOG) -o sim/sim_knapsack.out -s tb_knapsack $(RTL) tb/top/tb_knapsack.v
	@if [ -n "$(INPUT)" ]; then \
	  $(VVP) sim/sim_knapsack.out "+INPUT=$(INPUT)"; \
	else \
	  $(VVP) sim/sim_knapsack.out; \
	fi
endif

clean:
ifeq ($(OS),Windows_NT)
	@$(PS) 'if (Test-Path "sim") { Remove-Item -Recurse -Force "sim" }'
else
	@rm -rf sim
endif
