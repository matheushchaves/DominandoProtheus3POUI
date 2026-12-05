# Frente 3: recursos para agentes de IA — design

Data: 2026-12-05 · Tamanho: projeto · Status: aguardando aprovação
Pesquisa de base: `2026-12-05-pesquisa-ia-advpl-tlpp.md`

## Intenção

O `protheus-devkit` é base de trabalho e material de ensino. O autor e os colegas usam agentes de IA variados. O objetivo é que qualquer agente feche sozinho o ciclo **escrever → compilar → ler o erro → corrigir** no ambiente Docker local, usando o conhecimento oficial da TOTVS em vez de reinventá-lo.

## Objetivos

1. Instalar as skills oficiais da TOTVS (versão fixada) para qualquer agente.
2. Compilar pelo terminal no appserver do Docker, em Mac, Linux e Windows.
3. Consultar o banco local (somente leitura), compatível com as consultas da skill oficial de dicionário.
4. Ler os logs do appserver.
5. `AGENTS.md` e `CLAUDE.md` do repositório.
6. MCP do PO UI configurado para Claude Code e VS Code (Copilot).
7. `.vscode/settings.json` válido e multiplataforma.

## Não objetivos

- Rodar testes PROBAT ou TIR (próxima etapa, depois de um teste exploratório).
- Template PO UI com Angular 21 (frente 4) e novidades da 2510 (frente 5).
- Integrar MCPs ou plugins da comunidade (sem licença aberta; só citados no README).
- Compilar em servidores que não sejam o Docker local.

## Anti-objetivos (falha, mesmo que "funcione")

- Senha no git, na saída dos scripts ou no contexto do agente.
- Fonte com acento quebrado no RPO (UTF-8 em vez de CP1252).
- Script que só funciona em um sistema operacional.
- Skills oficiais copiadas para dentro do git.

## Restrições (fatos verificados)

- Compilador: `@totvs/tds-ls` 2.2.8, binários em `bin/linux/advpls`, `bin/mac/advpls`, `bin/windows/advpls.exe`. Modo `cli` lê um roteiro `.ini` em **CP1252** com seções `[authentication]` e `[compile]`.
- Skills: `totvs/engpro-advpl-tlpp-skills` v1.0.1, asset `skills.zip` com `skills/<coleção>/<skill>/SKILL.md` (coleções `advpl-tlpp` e `superpowers`) e asset `AGENTS.md` com as regras de código.
- Dicionário no banco: tabelas `sx2990`, `sx3990`, `six990`, `sx6990` etc. (empresa 99). A skill oficial consulta `sx2`, `sx3`, `six` sem sufixo, colunas minúsculas e `d_e_l_e_t_ = ' '`.
- Appserver 2510: TCP `1234`, ambiente `environment`, build `7.00.240223P`. O `admin` precisa de senha definida (a tela nova exige troca no primeiro acesso).
- O `start.sh`/`start.ps1` **sobrescreve o `.env`** a cada subida, então a senha não pode morar nele.
- Windows: PowerShell 5.1 e 7. Mac/Linux: bash. Node.js (npm/npx) é pré-requisito do compilador e do MCP.

## Abordagens consideradas

| Caminho | A favor | Contra |
|---|---|---|
| **A. Skills oficiais + o que falta** (escolhido pelo autor) | Oficial, atualiza trocando a versão, serve qualquer agente | Precisa de internet na instalação |
| B. Copiar as skills oficiais para o repositório | Funciona sem internet | 100+ arquivos duplicados, atualização manual |
| C. Plugin da comunidade | Pronto | Sem licença, só Claude Code, não conhece o Docker |

## Decisões

### Versões num lugar só
`ferramentas/ia.env` com `TOTVS_SKILLS_VERSION=v1.0.1` e `TDS_LS_VERSION=2.2.8`, no mesmo espírito de `releases/<release>.env`.

### `ferramentas/prepara-ia.sh` e `.ps1` (um comando)
1. Baixa `skills.zip` da versão fixada e copia cada skill de `skills/advpl-tlpp/` para `.claude/skills/<skill>/` e `.agents/skills/<skill>/`.
2. Com `--com-superpowers` (`-ComSuperpowers`), copia também a coleção `superpowers`. Padrão: não copiar, porque quem já tem o plugin superpowers ficaria com skills duplicadas.
3. Baixa o `AGENTS.md` oficial para `.agents/totvs/AGENTS.md`.
4. Instala `@totvs/tds-ls` na versão fixada em `ferramentas/.tds-ls/` (`npm install --prefix`).
5. Registra as skills instaladas em `.agents/totvs/instaladas.txt`; uma reinstalação troca só essas e preserva skills do usuário.
6. É idempotente.

### Credenciais
`.env.local` na raiz (ignorado pelo git) com `PROTHEUS_USER` (padrão `admin`) e `PROTHEUS_PASSWORD`. Uma variável de ambiente com o mesmo nome tem prioridade. Modelo versionado: `.env.local.example`.

**Atualização (implementação):** o `advpls` autentica o `admin` com senha vazia; a troca obrigatória de senha só vale para o login interativo. Por isso a senha é opcional (vazia por padrão) e o `.env.local` só é necessário depois que alguém definir uma senha para o `admin`. O `build` do `[authentication]` usa `AUTO` (detecção automática).

### `ferramentas/compila.sh` e `.ps1 <fonte> [<fonte>...]`
1. Falha com mensagem clara se a autenticação falhar (sugere conferir o `.env.local`), se o appserver não estiver de pé ou se o `advpls` não estiver instalado (sugere `prepara-ia`).
2. Encoding: fonte só ASCII → nada; UTF-8 válido com acentos → converte para CP1252 no lugar e avisa; caractere sem equivalente em CP1252 → erro com a linha.
3. Gera o roteiro `.ini` temporário em CP1252, com permissão só do usuário, apagado ao sair mesmo com erro: servidor fixo `localhost`, porta `1234`, `secure=0`, ambiente `environment`, `recompile=T`, `includes=<repo>/includes`.
4. Roda `advpls cli`, mostra a saída sem nunca imprimir a senha, e sai com código ≠ 0 se algum fonte falhar.

**Atualização (implementação):** toda compilação com sucesso derruba a porta multiprotocolo e o REST do appserver. É um comportamento documentado pela TOTVS em ambiente de teste ([TDN](https://tdn.totvs.com/x/TIp-Hw)) e foi reproduzido aqui. Por isso o `compila`, depois de um sucesso, reinicia o appserver e espera o REST responder; `--sem-reinicio` pula esse passo (para várias compilações seguidas). Com o servidor ocupado logo após uma compilação, a autenticação pode falhar; o `compila` tenta de novo uma vez após 10 s.

### `ferramentas/sql.sh` e `.ps1 "<SELECT ...>"`
1. Garante (idempotente) o schema `dic` com uma view sem sufixo para cada tabela de dicionário da empresa 99 (`dic.sx3` → `public.sx3990`). Não cria nada no schema `public`.
2. Executa a consulta numa transação somente leitura, com `search_path = dic, public`, via `docker compose exec -T postgres-db psql`.
3. Assim as consultas da skill oficial funcionam sem alteração.

### `ferramentas/logs.sh` e `.ps1 [--linhas N] [--erros]`
Mostra o fim do `console.log` do appserver. `--erros` filtra `THREAD ERROR`, `[ERROR]`, `[FATAL]` e `Error -`, com algumas linhas de contexto.

### `AGENTS.md` (raiz, português)
- O que é o repositório e o mapa das pastas.
- Ambiente: como subir, release, portas (8080 WebApp, 1234 TCP, 8081 REST, 5432 Postgres), ambiente `environment`.
- Ciclo do agente: escrever → `compila` → `logs` → corrigir; SQL com `sql`.
- Regras: fontes em CP1252; não ler `.env.local`; nunca pedir nem mostrar senha; compilar só no Docker local; a skill oficial `advpl-tlpp-compile` (VS Code) só quando o usuário pedir o VS Code.
- Padrões de código: seguir `.agents/totvs/AGENTS.md`; se não existir, rodar `prepara-ia`.

`CLAUDE.md`: importa `@AGENTS.md` e `@.agents/totvs/AGENTS.md`.

### MCP do PO UI
`.mcp.json` (Claude Code) e `.vscode/mcp.json` (Copilot) com `npx -y @po-ui/mcp@<versão>`. Usar a última 21.x publicada, alinhada ao `protheus-lib-core` 21; se não houver, `22.1.0` com aviso no `AGENTS.md`.

### VS Code
`.vscode/settings.json` vira um objeto válido: CP1252 só para fontes ADVPL/TLPP (`"[advpl]": { "files.encoding": "windows1252" }`), sem caminhos de máquina. `.vscode/extensions.json` recomenda `totvs.tds-vscode`.

### README e `.gitignore`
- README: seção "Desenvolvendo com IA" (prepara-ia, `.env.local`, compila/sql/logs, MCP, plugins da comunidade como opção).
- `.gitignore`: `.agents/`, `.claude/skills/`, `.env.local`, `ferramentas/.tds-ls/`.

## Verificação (aceite)

1. `prepara-ia`: existem `.claude/skills/mvc-generator/SKILL.md` e `.agents/totvs/AGENTS.md`; `advpls --version` roda.
2. `compila`: um fonte válido compila (código 0); um com erro de sintaxe falha (código ≠ 0) e mostra a linha; um UTF-8 com "ção" é convertido e compila; sem senha, erro claro; a senha não aparece em nenhuma saída nem log (`grep`).
3. `sql`: `select x2_chave, x2_nome from sx2 where d_e_l_e_t_ = ' ' and x2_chave = 'SA1'` devolve a SA1; um `update` falha por ser somente leitura.
4. `logs`: mostra as últimas linhas; `--erros` mostra só erros.
5. MCP: o servidor `po-ui` aparece conectado no Claude Code.
6. Aceite com agente: no Claude Code, "crie um endpoint REST TLPP hello e compile" usa a skill oficial e o `compila`, e compila.
7. Windows: os `.ps1` rodam no PowerShell 7 do Mac contra o mesmo Docker; o teste no Windows real fica como pendência declarada.

## Escolhas do Claude (revisão como implementador)

- Views do `dic`: tabelas do `public` que casam com `^(sx[0-9a-z]|six)990$`; as tabelas `*_ttat_log` ficam de fora. Empresa fixa `99`, a única do ambiente de desenvolvimento.
- `compila` recebe arquivos, não pastas. A saída vai só para a tela; nada é gravado em log.
- Sem Node.js, o `prepara-ia` para com uma mensagem que aponta o site de download.

## O que fica para quem implementar

- Se o `[authentication]` exige `build` e como detectá-lo.
- O texto exato da saída do `advpls` para sucesso e falha.
- Se o binário `bin/mac/advpls` é universal ou só x86_64 (nesse caso, depende do Rosetta do macOS, não do Docker).
- Versão mínima do Node.
