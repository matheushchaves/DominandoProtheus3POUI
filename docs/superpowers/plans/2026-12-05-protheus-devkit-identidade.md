# protheus-devkit: nome e estrutura — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Renomear o repositório para `protheus-devkit` e organizar as pastas por uso (`templates/`, `ferramentas/`), sem mudar o jeito de subir o ambiente.

**Architecture:** Só `git mv` e ajustes de texto. O ambiente Docker fica na raiz. O `cria-projeto.ps1` passa a buscar `templates/po-ui/` no repositório novo.

**Tech Stack:** git, gh CLI, PowerShell (script existente), Markdown.

**Spec:** `docs/superpowers/specs/2026-12-05-protheus-devkit-identidade-design.md`

## Global Constraints

- Nome novo: `protheus-devkit` (URL `https://github.com/matheushchaves/protheus-devkit`).
- `./start.sh`, `./start.ps1`, `docker-compose.yml`, `config/`, `releases/`, `includes/` continuam na raiz, sem mudança.
- Não criar `exemplos/` vazia.
- O link da pasta do Google Drive no README não muda.
- A reorganização só começa depois do merge do PR #1 em `main`.

## Review Focus

1. Quem roda `cria-projeto.ps1` depois do merge recebe o template de `templates/po-ui/` (o sparse-checkout e o `Move-Item` usam o caminho novo).
2. O clone local continua fazendo `git pull`/`push` depois da renomeação (remote atualizado).
3. Nenhum texto do repositório aponta para `src/` ou para o nome antigo, exceto o link do Drive.
4. Projetos criados pelo script (`templates/projects/*`) não entram no git.
5. Link antigo `github.com/matheushchaves/DominandoProtheus3POUI` redireciona para o novo.

---

### Task 1: Merge do PR #1 e renomeação

- [ ] **Step 1:** `gh pr merge 1 --merge` → Expected: PR #1 `MERGED`.
- [ ] **Step 2:** `gh repo rename protheus-devkit --yes` → Expected: `gh repo view --json name` mostra `protheus-devkit`.
- [ ] **Step 3:** `git remote set-url origin https://github.com/matheushchaves/protheus-devkit.git && git fetch origin` → Expected: fetch sem erro.
- [ ] **Step 4:** `curl -sI https://github.com/matheushchaves/DominandoProtheus3POUI` → Expected: `301` para `protheus-devkit` (Review Focus 5).

### Task 2: Reorganizar pastas, script e README

**Files:**
- Move: `src/template/my-po-project/` → `templates/po-ui/my-po-project/`; `src/template/POUI001.PRW` → `templates/po-ui/POUI001.PRW`
- Move: `src/cria-projeto.ps1` → `templates/cria-projeto.ps1`
- Move: `src/TIDev.prw` → `ferramentas/TIDev.prw`; `dbmonitor.exe` → `ferramentas/dbmonitor.exe`
- Modify: `templates/cria-projeto.ps1` (URL nova; sparse-checkout `templates/po-ui/*`; `Move-Item templates\po-ui\* .\`; `Remove-Item templates -Recurse`)
- Modify: `.gitignore` (`/src/projects/*` → `/templates/projects/*`)
- Modify: `README.md` (título `protheus-devkit`; abertura com os dois usos; seção "Estrutura do Repositório")
- Add: spec e este plano

- [ ] **Step 1:** Branch `reorganiza-protheus-devkit` a partir de `origin/main` atualizado.
- [ ] **Step 2:** `git mv` conforme a lista acima.
- [ ] **Step 3:** Editar `cria-projeto.ps1`, `.gitignore` e `README.md`.
- [ ] **Step 4 (verifica Review Focus 1):** Simular em bash o sparse-checkout do script contra o clone local, com o padrão `templates/po-ui/*` → Expected: `POUI001.PRW` e `my-po-project/angular.json` presentes; nenhum outro diretório de topo além de `templates`.
- [ ] **Step 5 (verifica Review Focus 3):** `git grep -nE "src/template|src\\\\template|DominandoProtheus3POUI"` → Expected: vazio (os docs de spec/plano citam o nome antigo só como histórico e ficam fora do grep).
- [ ] **Step 6 (verifica Review Focus 4):** `mkdir -p templates/projects/x && touch templates/projects/x/a && git status --porcelain templates/projects` → Expected: vazio; depois apagar `templates/projects`.
- [ ] **Step 7:** Commit, push e PR para `main`.
