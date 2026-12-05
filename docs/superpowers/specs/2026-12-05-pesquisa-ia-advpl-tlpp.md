# Pesquisa: IA para desenvolvimento ADVPL/TLPP (dez/2026)

Base para o design da frente 3 (agentes de IA no protheus-devkit).

## Oficial TOTVS

| Recurso | O que é | Situação |
|---|---|---|
| [totvs/engpro-advpl-tlpp-skills](https://github.com/totvs/engpro-advpl-tlpp-skills) | 20 skills ADVPL/TLPP + 14 skills genéricas ("superpowers"), `AGENTS.md`/`CLAUDE.md` com as regras de código. Padrão aberto [Agent Skills](https://agentskills.io): Claude Code, Copilot, Cursor, Codex, Gemini etc. | MIT, 182★, release v1.0.1, atualizado em 03/12/2026. Mantido pela Engenharia Protheus. |
| [`@po-ui/mcp`](https://www.npmjs.com/package/@po-ui/mcp) | Servidor MCP com a documentação do PO UI (componentes, guias, busca) | v22.1.0 (docs da 22; o template usa a 21) |
| [totvs/tds-ls](https://github.com/totvs/tds-ls) (`advpls`) | Compilador em linha de comando: modo `cli` (roteiro `.ini`: autenticar, compilar, patch) e `appre` (pré-compilação sem servidor) | v2.2.8 no npm (`@totvs/tds-ls`) |
| [PROBAT](https://tdn.totvs.com/display/tec/PROBAT) | Testes unitários/integrados em TLPP (nativo do tlppCore), automatizável por script e CI | Precisa investigar a execução por linha de comando |
| [totvs/tir](https://github.com/totvs/tir) | Testes de interface (WebApp) em Python | 124★; há skill oficial `tir-test-generator` |
| [totvs/tds-vscode](https://github.com/totvs/tds-vscode) | Extensão oficial do VS Code (compila, debug, linter) | v2.1.6 |

### Skills oficiais (coleção advpl-tlpp)

advpl-tlpp-compile (via VS Code) · advpl-tlpp-sdd (desenvolvimento guiado por especificação) · advpl-to-tlpp-migration · code-review · context-map · create-implementation-plan · data-dictionary-lookup (SX2/SX3/SIX/SX6… por SQL) · documentation-writer (ProtheusDOC) · entry-point-designer · fwmsexcelxlsx-generator · fwrest-client-generator · mvc-generator · query-builder · refactor · refactor-method-complexity-reduce · sql-code-review · sql-optimization · tir-test-generator · tlpp-rest-endpoint-generator · utf8-to-cp1252-conversion (scripts `.sh` e `.bat`).

### Lacunas das skills oficiais que este repo pode cobrir

1. **Compilar sem o VS Code.** A skill oficial compila só pela extensão do VS Code, e o usuário digita a senha. Ela diz explicitamente para não usar quando se quer `advpls` em linha de comando. No ambiente Docker local, um script com `advpls cli` deixa o agente compilar, ler o erro e corrigir sozinho.
2. **Banco para o dicionário.** A skill `data-dictionary-lookup` precisa de uma ferramenta de SQL. O Postgres do Docker local responde às consultas nas tabelas SX.
3. **Logs.** Ler o `console.log` do appserver para diagnosticar erro de execução.

## Comunidade (sem licença aberta: recomendar, não copiar)

| Projeto | O que faz |
|---|---|
| [thalysjuvenal/advpl-specialist](https://github.com/thalysjuvenal/advpl-specialist) (204★) | Plugin do Claude Code: gerar, migrar, revisar, diagnosticar e testar; converte para CP1252 no fim do turno |
| [tbc-servicos/dataagile-agent-kit](https://github.com/tbc-servicos/dataagile-agent-kit) | Plugin para Claude Code, Codex e Gemini: base técnica, compilação via TDS-CLI, testes TIR, MCP PO UI |
| [Guipegoraro/tds-mcp](https://github.com/Guipegoraro/tds-mcp) | MCP que compila e gera patch via `advpls` |
| [limaduzz11/protheus-research](https://github.com/limaduzz11/protheus-research), [danielmontagna86-source/tdn-protheus-mcp](https://github.com/danielmontagna86-source/tdn-protheus-mcp) | MCP de busca no TDN |
| [jaylson/claude-skill-advpl](https://github.com/jaylson/claude-skill-advpl) | Skill de ADVPL/TLPP para o Claude.ai |
| [mfritschdotgo/advpl-lint](https://github.com/mfritschdotgo/advpl-lint) | Linter de ADVPL |
| [Michi AI](https://www.michi-ai.com.br/) | Startup brasileira de IA para Protheus no VS Code (comercial) |

## Pontos de atenção

- **Encoding:** fontes ADVPL/TLPP e o roteiro do `advpls` precisam estar em CP1252. Agentes gravam UTF-8.
- **Senha:** a TOTVS proíbe o agente de ver a senha na skill oficial. Num script local, a senha do ambiente de desenvolvimento fica num `.env` ignorado pelo git e nunca vai para servidores que não sejam o Docker local.
- **Projetos da comunidade sem licença:** não dá para copiar para dentro do repo; só indicar.
