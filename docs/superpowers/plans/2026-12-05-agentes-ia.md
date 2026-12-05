# Frente 3: agentes de IA — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Qualquer agente fecha o ciclo escrever → compilar → ler erro → corrigir no Docker local, com as skills oficiais da TOTVS.

**Architecture:** Scripts gêmeos `.sh`/`.ps1` em `ferramentas/` (prepara-ia, compila, sql, logs), versões em `ferramentas/ia.env`, credenciais em `.env.local`, instruções em `AGENTS.md`/`CLAUDE.md`, MCP do PO UI em `.mcp.json` e `.vscode/mcp.json`. Um verificador `ferramentas/testes/verifica-ia.sh` roda os aceites contra os scripts bash e, com `PWSH=<caminho>`, contra os `.ps1`.

**Tech Stack:** bash, PowerShell 5.1/7, Docker Compose, Node/npm, `@totvs/tds-ls` 2.2.8 (`advpls cli`), Postgres (psql no container), `@po-ui/mcp`.

**Spec:** `docs/superpowers/specs/2026-12-05-agentes-ia-design.md`

## Global Constraints

- Versões: skills `v1.0.1`; `@totvs/tds-ls` `2.2.8`; `@po-ui/mcp` última 21.x, senão `22.1.0`.
- Compilação só em `localhost:1234`, ambiente `environment`, `secure=0`, `includes=<repo>/includes`.
- Roteiro `.ini` e fontes ADVPL/TLPP em CP1252.
- Senha só em `.env.local` ou na variável `PROTHEUS_PASSWORD`; nunca impressa.
- SQL somente leitura, `search_path = dic, public`; views só no schema `dic`.
- Nada instalado entra no git: `.agents/`, `.claude/skills/`, `.env.local`, `ferramentas/.tds-ls/`.

## Review Focus

1. Caminho do repositório com espaço ou acento (Windows `C:\Users\João\...`): todos os scripts devem citar caminhos.
2. `compila` chamado com caminho relativo ou de outra pasta: converte para absoluto antes do `.ini`.
3. Fonte já em CP1252 com acentos não pode ser "convertido de novo" (heurística UTF-8 válida).
4. `compila` interrompido (Ctrl+C) não deixa o `.ini` com a senha no disco.
5. `sql` com aspas simples na consulta (`d_e_l_e_t_ = ' '`) chega intacta ao psql nos dois shells.

---

### Task 1: Base e instalador

**Files:** Create `ferramentas/ia.env`, `ferramentas/prepara-ia.sh`, `ferramentas/prepara-ia.ps1`, `ferramentas/testes/verifica-ia.sh`, `.env.local.example`; Modify `.gitignore`.

- [x] Branch `agentes-ia` a partir de `origin/main`.
- [x] `verifica-ia.sh` com o caso `prepara` (existem `.claude/skills/mvc-generator/SKILL.md`, `.agents/skills/mvc-generator/SKILL.md`, `.agents/totvs/AGENTS.md`, `.agents/totvs/instaladas.txt`; `advpls --version` sai 0). Rodar → FAIL.
- [x] Implementar `prepara-ia.sh`/`.ps1` (decisões do design; `--com-superpowers`/`-ComSuperpowers`). Rodar → PASS.

### Task 2: Credencial de teste

- [x] ~~Trocar a senha do `admin`~~ — desnecessário: o `advpls` autentica o `admin` com senha vazia. Senha opcional; `.env.local` só depois que alguém definir uma senha.

### Task 3: `compila`

**Files:** Create `ferramentas/compila.sh`, `ferramentas/compila.ps1`, `ferramentas/testes/fontes/` (`ok.prw` ASCII, `erro.prw` com erro de sintaxe, `utf8.prw` com "ção" em UTF-8 — copiado para pasta temporária no teste).

- [x] Casos em `verifica-ia.sh`: ok → 0; erro → ≠0 e cita `erro.prw`; utf8 → 0 e arquivo vira CP1252 (`iconv -f cp1252 -t utf-8` lê "ção"); senha errada (`PROTHEUS_PASSWORD=<valor falso>`) → ≠0 com mensagem de autenticação; nenhuma saída contém essa senha; nenhum `.ini` sobra no diretório temporário; caminho relativo funciona; pasta com espaço funciona. Rodar → FAIL.
- [x] Implementar. Rodar → PASS.

### Task 4: `sql`

**Files:** Create `ferramentas/sql.sh`, `ferramentas/sql.ps1`.

- [x] Casos: `select x2_chave from sx2 where d_e_l_e_t_ = ' ' and x2_chave = 'SA1'` devolve `SA1`; `update sx2990 set x2_nome = x2_nome` falha (read-only). Rodar → FAIL.
- [x] Implementar. Rodar → PASS.

### Task 5: `logs`

**Files:** Create `ferramentas/logs.sh`, `ferramentas/logs.ps1`.

- [x] Casos: `logs --linhas 5` imprime ≤ 5 linhas não vazias do `console.log`; `logs --erros` só imprime blocos com `ERROR`/`FATAL`/`THREAD ERROR`/`Error -`. Rodar → FAIL.
- [x] Implementar. Rodar → PASS.

### Task 6: Instruções, MCP, VS Code, README

**Files:** Create `AGENTS.md`, `CLAUDE.md`, `.mcp.json`, `.vscode/mcp.json`, `.vscode/extensions.json`; Rewrite `.vscode/settings.json`; Modify `README.md`.

- [x] Caso: `claude mcp list` (na raiz) mostra `po-ui` conectado; `.vscode/settings.json` e os dois `mcp.json` são JSON válidos (`python3 -m json.tool`). Rodar → FAIL → implementar → PASS.

### Task 7: Aceite e entrega

- [x] Como agente, seguir `AGENTS.md` e a skill `tlpp-rest-endpoint-generator` para criar um REST TLPP "hello" em pasta temporária e compilá-lo com `compila` → compila.
- [x] Baixar o PowerShell 7 portátil (osx-arm64) no scratchpad e rodar `PWSH=... verifica-ia.sh` → os mesmos casos passam com os `.ps1`.
- [x] Commit (spec, pesquisa, plano e código), push, PR para `main`.
