MODULE ?=
INPUT  ?=

.PHONY: help all tests knapsack-test knapsack clean

ifeq ($(OS),Windows_NT)
  PS := powershell -NoProfile -ExecutionPolicy Bypass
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
  ifneq ($(MODULE),)
	@$(PS) -File scripts/run_tests.ps1 -Module $(MODULE)
  else
	@$(PS) -File scripts/run_tests.ps1
  endif
else
	@bash scripts/run_tests.sh $(MODULE)
endif

knapsack-test:
ifeq ($(OS),Windows_NT)
	@$(PS) -File scripts/run_knapsack_a.ps1
else
	@bash scripts/run_knapsack_a.sh
endif

knapsack:
ifeq ($(OS),Windows_NT)
  ifneq ($(INPUT),)
	@$(PS) -File scripts/run_knapsack.ps1 -InputFile $(INPUT)
  else
	@$(PS) -File scripts/run_knapsack.ps1
  endif
else
	@bash scripts/run_knapsack.sh $(INPUT)
endif

clean:
ifeq ($(OS),Windows_NT)
	@$(PS) -Command "Remove-Item -Force -ErrorAction SilentlyContinue sim/unit/*.vvp, sim/integracao/*.vvp, sim/sim_all.out, sim/sim_knapsack.out"
else
	@rm -f sim/unit/*.vvp sim/integracao/*.vvp sim/sim_all.out sim/sim_knapsack.out
endif
