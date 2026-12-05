# Processador RISC-V RV32I de Ciclo Único em Verilog

## Identificação

- **Disciplina:** COMP0415 – Arquitetura de Computadores (UFS / DCOMP – 2026.2)
- **Professor:** Prof. Calebe Conceição
- **Nome:** Bruno Danton Carneiro Silva
- **Matrícula:** 202500032478


---

## Estrutura do Projeto

```text
Processador RiscV/
├── rtl/               adder.v, alu.v, alu_decoder.v, controller.v, datapath.v,
│                      dmem.v, extend_unit.v, imem.v, main_decoder.v, mux_2.v,
│                      mux_3.v, regfile.v, resetable_flip-flop.v,
│                      resetable_flip-flop_with_enable.v,
│                      single-cycle_processor.v, top.v
├── tb/
│   ├── unidade/       tb_alu.v, tb_branch_unit.v, tb_components.v, tb_controller.v,
│   │                  tb_dmem.v, tb_extend.v, tb_imem.v, tb_lsu.v,
│   │                  tb_next_pc.v, tb_regfile.v
│   ├── integracao/    tb_int_regfile_alu.v, tb_int_execucao.v,
│   │                  tb_int_busca.v, tb_int_memoria.v
│   └── top/           tb_all_programs.v, tb_knapsack.v, testbench.v
├── programas/         knapsack01.txt, riscvtest.txt, knapsack_input.txt
├── scripts/           run_unit.{ps1,sh}, run_integration.{ps1,sh},
│                      run_knapsack.{ps1,sh}, run_knapsack_a.{ps1,sh},
│                      run_sim.{ps1,sh,bat}
└── sim/               arquivos compilados (.out/.vvp), ondas (.vcd) e saídas
```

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

O programa em Assembly RISC-V está em `programas/knapsack01.txt` (código de máquina em `programas/riscvtest.txt`, 99 instruções RV32I).

### Problema
Dado $t$ casos de teste, cada caso informa a quantidade de itens $n$, a capacidade $W$ e os pesos $w_1, w_2, \dots, w_n$. Deve-se encontrar um subconjunto não vazio de índices distintos $j_1, \dots, j_m$ ($1 \le j_k \le n$) cuja soma de pesos satisfaça:

$$\lceil W / 2 \rceil \le \sum_{k=1}^{m} w_{j_k} \le W$$

Caso não exista solução, o programa imprime `-1`.

### Como funciona a recursão (`solve_rec`)
- Para cada caso, `main` calcula `half = ceil(W/2) = (W >> 1) + (W & 1)`, lê os $n$ pesos para `weights[]` e chama `jal ra, solve_rec` com `a0 = 1` (índice 1-based `i`) e `a1 = 0` (`sum`).
- A função recursiva `solve_rec(i, sum)` aloca um quadro de 8 bytes na pilha (`sp = sp - 8`), salvando `ra` e `i`:
  - **Caso base 1 (`sum >= half`):** retorna `1` (solução válida encontrada).
  - **Caso base 2 (`i > n`):** retorna `0` (sem solução).
  - **Se `w_i > W`:** ignora o item e chama recursivamente `solve_rec(i + 1, sum)`.
  - **Se `half <= w_i <= W`:** grava `chosen[0] = i`, `cnt = 1` e retorna `1` (solução de 1 item).
  - **Se `w_i < half`:** grava `i` em `chosen[cnt]`, incrementa `cnt` e chama recursivamente `solve_rec(i + 1, sum + w_i)`. Como `sum < half` e `w_i < half`, a nova soma nunca ultrapassa $W$.
- No epílogo, restaura `ra`, desaloca a pilha (`sp = sp + 8`) e retorna com `jalr zero, 0(ra)`.

### Memória e Chamadas de Sistema (`ecall`)
- **Memória `.data` / Pilha:** `weights` em `0x2000` (2 KB), `chosen` em `0x2800` (2 KB) e pilha `sp` iniciando em `0x3FFC` (crescendo para baixo).
- **Syscalls:** `a7 = 5` (ler inteiro em `a0`), `a7 = 1` (imprimir inteiro `a0`), `a7 = 11` (imprimir caractere `a0`), `a7 = 10` (encerrar).

### Exemplo de Entrada e Saída (`programas/knapsack_input.txt`)

**Entrada:**
```text
3
1 3
3
6 2
19 8 19 69 9 4
7 12
1 1 1 17 1 1 1
```

**Saída:**
```text
1
1
-1
6
1 2 3 5 6 7
```

---

## Como Compilar e Executar

Execute sempre a partir da raiz do projeto. No **Linux / macOS**, dê permissão de execução aos scripts na primeira vez com `chmod +x scripts/*.sh`.

### 1. Testes Unitários
- **Windows (PowerShell):**
  ```powershell
  .\scripts\run_unit.ps1
  # Apenas um módulo: .\scripts\run_unit.ps1 -Module alu
  ```
- **Linux / macOS:**
  ```bash
  ./scripts/run_unit.sh
  # Apenas um módulo: ./scripts/run_unit.sh alu
  ```

### 2. Testes de Integração
- **Windows (PowerShell):**
  ```powershell
  .\scripts\run_integration.ps1
  ```
- **Linux / macOS:**
  ```bash
  ./scripts/run_integration.sh
  ```

### 3. Teste Automatizado do `knapsack01`
- **Windows (PowerShell):** `.\scripts\run_knapsack_a.ps1`
- **Linux / macOS:** `./scripts/run_knapsack_a.sh`

### 4. Executar `knapsack01` com Entradas do Usuário (arquivo ou teclado)
- **Windows (PowerShell):**
  ```powershell
  .\scripts\run_knapsack.ps1 -InputFile programas/knapsack_input.txt
  # Ou via teclado (stdin): .\scripts\run_knapsack.ps1
  # Salvando saída: .\scripts\run_knapsack.ps1 -InputFile programas/knapsack_input.txt > sim/saida.txt
  ```
- **Linux / macOS:**
  ```bash
  ./scripts/run_knapsack.sh programas/knapsack_input.txt
  # Ou via teclado (stdin): ./scripts/run_knapsack.sh
  # Salvando saída: ./scripts/run_knapsack.sh programas/knapsack_input.txt > sim/saida.txt
  ```

### 5. Simulação com GTKWave
- **Windows:** `.\scripts\run_sim.ps1` (ou `scripts\run_sim.bat`)
- **Linux / macOS:** `./scripts/run_sim.sh`

---
