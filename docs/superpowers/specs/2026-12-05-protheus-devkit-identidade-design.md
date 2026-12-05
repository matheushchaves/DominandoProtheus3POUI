# protheus-devkit: nome e estrutura do repositório

Data: 2026-12-05 · Tamanho: mudança pequena · Status: aguardando aprovação

## Intenção

O repositório serve a dois públicos:

- **Base de trabalho:** o autor e os colegas clonam, sobem o ambiente Protheus em Docker e programam (ADVPL/TLPP e PO UI), também com agentes de IA.
- **Ensino:** quem aprende encontra exemplos explicados.

O nome atual (`DominandoProtheus3POUI`) diz "só PO UI" e não mostra o lado de base de trabalho.

## Objetivos

1. Renomear o repositório no GitHub para `protheus-devkit`.
2. Organizar as pastas por uso: ambiente na raiz, `templates/`, `ferramentas/` e, depois, `exemplos/`.
3. Abrir o README explicando os dois usos e a estrutura.

## Não objetivos (ficam para outras frentes)

- Atualizar o template PO UI para Angular 21 (frente 4).
- Criar os recursos para agentes de IA e consertar o `.vscode/settings.json` (frente 3).
- Cobrir as novidades da 12.1.2510 (frente 5).

## Anti-objetivos (falha, mesmo que "funcione")

- Quebrar links antigos, o fork existente ou o clone local.
- Mudar o jeito de subir o ambiente: `./start.sh` e `./start.ps1` continuam na raiz.

## Abordagens consideradas (nome)

| Nome | A favor | Contra |
|---|---|---|
| `dominando-protheus` | Mantém a marca do lado de ensino | Menos claro como ferramenta de trabalho |
| **`protheus-devkit`** (escolhido pelo autor) | Deixa claro que é a base de trabalho | Perde a marca "Dominando" |
| Manter o nome atual | Nenhuma mudança | Diz "só PO UI"; o "3" confunde |

## Decisões

**Nome:** `protheus-devkit` (decisão do autor). O GitHub redireciona o nome antigo, então links, o fork e o clone continuam funcionando.

**Estrutura** (proposta aceita pelo autor):

| Hoje | Depois |
|---|---|
| raiz: `docker-compose.yml`, `start.*`, `config/`, `releases/`, `includes/` | sem mudança |
| `src/template/my-po-project/` + `src/template/POUI001.PRW` | `templates/po-ui/` |
| `src/cria-projeto.ps1` | `templates/cria-projeto.ps1`, com a URL e o caminho do template atualizados |
| `src/TIDev.prw` | `ferramentas/TIDev.prw` |
| `dbmonitor.exe` (raiz) | `ferramentas/dbmonitor.exe` |
| — | `exemplos/`: criada só quando o primeiro exemplo existir |

**Escolhas do Claude (corrija se discordar):**
- `includes/` fica na raiz: o compilador e os agentes usam essa pasta em todo projeto.
- Não criar `exemplos/` vazia agora; o README cita a pasta como "em breve".
- A pasta do Google Drive mantém o nome antigo. O link no README continua o mesmo.
- O `cria-projeto.ps1` só recebe os caminhos novos; a versão para Mac/Linux vem na frente 4.

## Ordem e dependências

1. Merge do PR #1 (ambiente 12.1.2510). A reorganização vem depois, para não conflitar.
2. Renomear o repositório no GitHub e atualizar o remote do clone local.
3. Em branch nova: mover as pastas, ajustar `cria-projeto.ps1` e README, abrir PR.

## Próximas frentes (cada uma com o seu design)

3. Recursos para agentes de IA: `AGENTS.md`/`CLAUDE.md`, compilação pelo terminal com `@totvs/tds-ls` (modo CLI) no appserver do Docker, leitura do `console.log`, VS Code com TDS para Mac e Windows.
4. Template PO UI com Angular 21 + PO UI 21 + `@totvs/protheus-lib-core` 21.1.4, testado de ponta a ponta com `FWCallApp` na 2510.
5. Novidades da 12.1.2510.
