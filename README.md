# Processador RISC-V RV32I de Ciclo Único em Verilog

## Identificação

- **Disciplina:** COMP0415 – Arquitetura de Computadores (UFS / DCOMP – 2026.2)
- **Professor:** Prof. Calebe Conceição
- **Nome:** Bruno Danton Carneiro Silva
- **Matrícula:** 202500032478

---

## Decisões de Projeto do Processador

- **ISA completa (40 instruções RV32I):**
  - **Tipo R (10):** `add`, `sub`, `sll`, `slt`, `sltu`, `xor`, `srl`, `sra`, `or`, `and`
  - **Tipo I – ALU (9):** `addi`, `slti`, `sltiu`, `xori`, `ori`, `andi`, `slli`, `srli`, `srai`
  - **Loads (5):** `lb`, `lh`, `lw`, `lbu`, `lhu`
  - **Stores (3):** `sb`, `sh`, `sw` 
  - **Branches (6):** `beq`, `bne`, `blt`, `bge`, `bltu`, `bgeu`
  - **Tipo U (2):** `lui`, `auipc`
  - **Saltos (2):** `jal`, `jalr`
  - **Sistema / Memória (3):** `fence`, `ecall`, `ebreak`
- **Arquitetura Harvard de ciclo único:**
  - `imem`: 8 KB (`0x0000–0x1FFF`, 2048 palavras de 32 bits), leitura combinacional.
  - `dmem`: 16 KB (`0x0000–0x3FFF`, 4096 palavras de 32 bits), leitura combinacional.
  - `datapath` e `controller`: seleção de entrada A da ALU, `PCSrc` de 2 bits e congelamento do PC em `ebreak` ou `MemFault`.

---

## Algoritmo Recursivo: `knapsack01`

Implementação em Assembly RV32I do problema **Knapsack (Codeforces 1446A)**: encontrar um subconjunto não vazio de pesos com soma em $[\lceil W/2 \rceil, W]$, ou imprimir `-1`.

- **Código Assembly:** `programas/knapsack01.txt` (código de máquina em `programas/riscvtest.txt`, 99 instruções)
- **Entrada de exemplo:** `programas/knapsack_input.txt`
- **Explicação completa (algoritmo, código em C/Assembly, memória e limites):** `docs/slides_knapsack.pdf`

---

## Como Testar

Execute a partir da raiz do projeto (no Linux/macOS, dê permissão com `chmod +x scripts/*.sh`):

| Teste | Windows (PowerShell) | Linux / macOS |
| :--- | :--- | :--- |
| **Unitários + Integração** | `.\scripts\run_tests.ps1` *(ou `-Module alu`)* | `./scripts/run_tests.sh` *(ou `alu`)* |
| **Knapsack (automatizado)** | `.\scripts\run_knapsack_a.ps1` | `./scripts/run_knapsack_a.sh` |
| **Knapsack (arquivo)** | `.\scripts\run_knapsack.ps1 -InputFile programas/knapsack_input.txt` | `./scripts/run_knapsack.sh programas/knapsack_input.txt` |
| **Knapsack (teclado)** | `.\scripts\run_knapsack.ps1` | `./scripts/run_knapsack.sh` |