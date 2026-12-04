# Repositório de Containers Docker para Protheus

Este repositório contém um conjunto de arquivos e scripts para configurar e executar containers Docker para o ambiente Protheus. Utilizamos o Docker para facilitar a criação, distribuição e gerenciamento do ambiente de desenvolvimento do Protheus, garantindo consistência e agilidade em diferentes máquinas.

## Pré-requisitos

### Arquivos do Protheus (RPO e dicionário)

O ambiente precisa de três arquivos na raiz do repositório, **todos da mesma release** escolhida:

| Arquivo na raiz | Pacote no Portal do Cliente |
|---|---|
| `tttm120.rpo` | Repositório de objetos (ex.: `25-10-06-REPOSITORIO_DE_OBJETOS_BRASIL_12_1_2510_TTTM120.RPO`, renomeado) |
| `sxsbra.txt` | Dicionários completos (ex.: `25-10-06-BRA-DICIONARIOS_COMPL_12_1_2510.ZIP`) |
| `sx2.unq` | Mesmo ZIP do dicionário |

Baixe na Central de Downloads do Portal do Cliente: https://suporte.totvs.com/portal/p/10098/download (Downloads e Atualizações > Linha Protheus > Microsiga Protheus Versão 12.1.XX).

Exemplo para a 2510 (macOS/Linux):

```bash
cp ~/Downloads/*_12_1_2510_TTTM120.RPO tttm120.rpo
unzip -o ~/Downloads/*DICIONARIOS_COMPL_12_1_2510.ZIP -d .
```

Os arquivos antigos da 12.1.2210 continuam neste [Google Drive](https://drive.google.com/drive/folders/1Af9_ZCXitiXX55v-8Vw8k-eB95RYh3Op?usp=sharing); o `sx2.unq` dessa release está em `releases/sx2-2210.unq` (copie para a raiz como `sx2.unq`).

### Release do Protheus e versões das imagens

Cada release tem um arquivo em `releases/` com as tags das imagens oficiais `totvsengpro`, testadas em conjunto. O padrão é a **12.1.2510**.

| Release | postgres-dev | dbaccess-postgres-dev | appserver-dev | license-dev |
|---|---|---|---|---|
| **12.1.2510** (padrão) | 12.1.2510_bra | 24.1.1.0 | 24.3.1.1 | 3.7.0 |
| 12.1.2410 | 12.1.2410_bra | 24.1.0.2 | 24.3.0.5 | 3.6.2 |
| 12.1.2310 | 12.1.2310_bra | 23.1.1.4 | 20.3.2.8 | 3.6.1 |
| 12.1.2210 | 12.1.2210_bra | 22.1.1.2 | 20.3.1.4 | 3.5.1 |

Para uma release nova, basta criar `releases/<release>.env` com as tags publicadas em https://hub.docker.com/u/totvsengpro.

> Ao trocar de release, derrube o ambiente anterior (`docker compose down`) antes de subir o novo.

### Docker

Você também deve ter o Docker instalado em sua máquina. Você pode baixar e instalar o Docker a partir do [site oficial do Docker](https://www.docker.com/get-started).


## Estrutura do Repositório

- `docker-compose.yml`: serviços (license, postgres, dbaccess, appserver, pgAdmin). As tags vêm do `.env`.
- `releases/`: um `.env` por release do Protheus com as tags das imagens.
- `config/appserver.ini` e `config/pgadmin-servers.json`: configurações montadas nos containers.
- `start.sh` (macOS/Linux) e `start.ps1` (Windows): geram o `.env` e o `dbaccess.ini` e sobem o ambiente.
- `includes/`: arquivos `.ch` do Protheus para compilação.
- `src/`: fontes e o `cria-projeto.ps1`.

## Como Usar

1. Instale e abra o Docker (Docker Desktop no Windows/macOS; Docker Engine, OrbStack ou Colima também servem).
2. Clone o repositório e coloque `tttm120.rpo`, `sxsbra.txt` e `sx2.unq` na raiz (veja acima).
3. Rode o script do seu sistema:

**macOS / Linux**
```bash
./start.sh          # release padrão (2510)
./start.sh 2210     # outra release
```

**Windows (PowerShell)**
```powershell
./start.ps1                  # release padrão (2510)
./start.ps1 -Release 2210    # outra release
```

O script:
1. Verifica se o Docker está rodando e tenta abrir o Docker Desktop (Windows/macOS).
2. Copia `releases/<release>.env` para `.env`.
3. Gera o `dbaccess.ini` com a ferramenta `dbaccesscfg` da própria imagem.
4. Executa `docker compose up -d` (ou `docker-compose`, se só houver o legado).

A primeira subida importa o dicionário (`sxsbra.txt`) para o banco e demora. Acompanhe com:

```bash
docker compose exec appserver tail -f /opt/totvs/appserver/console.log
```

### Mac com Apple Silicon (M1/M2/M3/M4)

As imagens da TOTVS existem só para `linux/amd64`. O compose já declara `platform: linux/amd64`, então o Docker usa emulação. Funciona, mas fica mais lento, principalmente na carga inicial do dicionário. No Docker Desktop, deixe ligado **Settings > General > "Use Rosetta for x86_64/amd64 emulation on Apple Silicon"**, que é bem mais rápido que o QEMU, e reserve pelo menos 8 GB de memória para o Docker.


# Para acessar o Protheus Web:

Abra um navegador e acesse http://127.0.0.1:8080/.
Faça login com o usuário admin e senha vazia (sem senha).
Para usar o ambiente PO-UI, você precisará alterar a senha do usuário admin, caso contrário, a tela de login não avançará sem senha.

Para utilizar o Protheus Web com os programas SIGAMDI ou SIGACFG:

Após fazer o login, abra o programa desejado (SIGAMDI ou SIGACFG) com envirioment "enviroment".
Utilize o usuário admin e senha vazia (sem senha) para fazer o login.

## Acesso ao pgAdmin 4

Após a execução bem-sucedida do script anterior, siga estas etapas para acessar o pgAdmin 4:

1. Abra um navegador da web em sua máquina.

2. Acesse a URL [http://localhost:5050](http://localhost:5050) para acessar a interface do pgAdmin 4.

3. Faça login com as seguintes credenciais:
   - E-mail: `user@example.com`
   - Senha: `SuperSecretPassword`

4. Após o login, você será direcionado ao painel de controle do pgAdmin 4.

5. No painel esquerdo, expanda a seção "Servers" para ver o servidor PostgreSQL configurado.

6. Clique com o botão direito do mouse no servidor PostgreSQL e selecione "Connect Server".

7. Agora você pode explorar e gerenciar seu servidor PostgreSQL usando o pgAdmin 4.

Lembre-se de que os detalhes de configuração, como o endereço do servidor PostgreSQL, a porta e as credenciais, estão em `config/pgadmin-servers.json`.

---

## Como Usar cria-projeto.ps1
1. Abrir o PowerShell: Abra o PowerShell no diretório onde deseja executar o script.

2. Executar o Script: Cole o script no PowerShell e pressione Enter. O script solicitará algumas informações durante a execução.

3. Nome do Novo Projeto: Quando solicitado, insira o nome do novo projeto. Este nome será usado para criar uma nova pasta dentro de um diretório 'projects' localizado no mesmo diretório do script.

4. URL do Template: Por padrão, o script utiliza um repositório Git como template. O URL já está pré-definido no script (https://github.com/matheushchaves/DominandoProtheus3POUI.git), mas você pode modificar o script para usar outro template se desejar.

5. Configuração do Projeto:

O script criará a pasta do projeto, inicializará um repositório Git vazio e configurará o sparse-checkout para incluir apenas os caminhos especificados do template.
Em seguida, fará o fetch do branch principal do repositório template e aplicará um checkout.
6. Inicialização do Projeto: Após mover os arquivos necessários, o script re-inicializa um novo repositório Git, adiciona todos os arquivos e faz o primeiro commit.

7. Vinculação a um Repositório Git Remoto: O script perguntará se você deseja vincular o projeto a um repositório Git remoto. Se escolher "S", será solicitado a inserir a URL do repositório remoto. Após a vinculação, o projeto será enviado (push) para o repositório remoto.

8. Instalação de Dependências: Por fim, o script instala as dependências necessárias usando o comando npm i subsink.

9. Finalização: Uma mensagem de sucesso será exibida, indicando que o projeto foi criado com sucesso no diretório especificado.
---

### Encerrando o Ambiente

Após concluir suas tarefas com o pgAdmin 4 e os outros serviços, você pode encerrar o ambiente Docker usando o seguinte comando:

```bash
docker compose down
```

## Contribuições

Se você deseja contribuir para este repositório, siga as etapas mencionadas no README original. Certifique-se de que suas contribuições sejam relevantes para o contexto do ambiente Protheus.

## Contato

Se você tiver alguma dúvida ou precisar de ajuda específica para configurar ou usar o ambiente Protheus em containers Docker, sinta-se à vontade para criar uma issue neste repositório. Também estamos disponíveis por email em matheushchaves@gmail.com para qualquer assistência necessária.

---

Mantenha este README atualizado com qualquer informação relevante sobre o uso, configuração e manutenção dos containers Docker do Protheus. Isso garantirá que todos os colaboradores possam aproveitar ao máximo o ambiente configurado.
