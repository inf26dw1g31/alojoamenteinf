# Alojamento & Reservas — API REST

**Desenvolvimento Web I · Avaliação Contínua, Momento 2 · Universidade da Maia**

| | |
| --- | --- |
| Grupo | inf26dw1g31 |
| Elementos | A046364 - Giovana Lima<br>A050175 - Tonilson Aguiar<br>A048619 - César Maia |
| Repositório | https://github.com/inf26dw1g31/alojoamenteinf |
| Imagens Docker | [inf26dw1g31/alojamento-api](https://hub.docker.com/r/inf26dw1g31/alojamento-api) · [inf26dw1g31/alojamento-mysql](https://hub.docker.com/r/inf26dw1g31/alojamento-mysql) |
| Base URI | `http://localhost:8080` |

## Organização do repositório

| Pasta / ficheiro | Conteúdo |
| --- | --- |
| [`backend/`](backend/) | API em Node.js + Express (código em `src/` e `Dockerfile`) |
| [`database/`](database/) | Base de dados MySQL: `schema.sql` (tabelas e dados) e `Dockerfile` |
| [`docs/`](docs/) | Documentação: contrato OpenAPI, modelo de dados e desenho dos recursos |
| [`postman/`](postman/) | Collection do Postman para testar a API |
| [`frontend/`](frontend/) | Vazia (o M2 não inclui front end) |
| [`docker-compose.yml`](docker-compose.yml) | Arranca os 2 containers (MySQL + API) com imagens publicadas no Docker Hub |
| [`docker-compose.build.yml`](docker-compose.build.yml) | Acrescenta a construção local das duas imagens |

## Tecnologias

- [Node.js](https://nodejs.org/): servidor da API
- [Express](https://expressjs.com/): framework para criar as rotas da API
- [MySQL 8.4](https://www.mysql.com/): base de dados
- [Docker](https://www.docker.com/) e [Docker Compose](https://docs.docker.com/compose/): containers da aplicação
- [OpenAPI 3.0](https://spec.openapis.org/oas/v3.0.3): documentação da API
- [Postman](https://www.postman.com/): testes da API

### Bibliotecas

- `mysql2`: ligação do Node.js ao MySQL
- `express-openapi-validator`: valida os pedidos com o contrato OpenAPI
- `swagger-ui-express`: mostra a documentação em `/api-docs`
- `js-yaml`: lê o ficheiro `openapi.yaml`

## Índice

1. [Tema](#1-tema)
2. [Requisitos cumpridos](#2-requisitos-cumpridos)
3. [Arquitetura](#3-arquitetura)
4. [Modelo de dados](#4-modelo-de-dados)
5. [Recursos e endpoints](#5-recursos-e-endpoints)
6. [Regras de negócio](#6-regras-de-negócio)
7. [Instalação e execução](#7-instalação-e-execução)
8. [Testes com o Postman](#8-testes-com-o-postman)
9. [Referências](#9-referências)
10. [Galeria](#10-galeria)
11. [Utilização de IA](#11-utilização-de-ia)
---

## 1. Tema

Gestão de **alojamento local e reservas**. A API permite gerir:

- **Alojamentos:** barcos, apartamentos, quartos e moradias, com capacidade e preço por noite;
- **Hóspedes:** as pessoas responsáveis pelas reservas;
- **Reservas:** a estadia de um hóspede num alojamento, entre duas datas;
- **Serviços extra:** pequeno-almoço, limpeza, transfer, etc., que podem ser acrescentados às reservas.

O servidor calcula o valor total de cada reserva a partir das noites, do preço do alojamento e dos serviços extra, e impede reservas com datas sobrepostas no mesmo alojamento.

## 2. Requisitos cumpridos

| # | Requisito | Onde está |
| --- | --- | --- |
| 1 | Arquitetura de serviços REST | Recursos identificados por URIs com nomes (`/alojamentos`, `/reservas/{id}`), sem estado no servidor, verbos HTTP para as operações |
| 2 | Pelo menos 4 verbos HTTP (CRUD) | `GET`, `POST`, `PUT` e `DELETE` em todos os recursos ([secção 5](#5-recursos-e-endpoints)) |
| 3 | Pelo menos 4 recursos | Alojamentos, Hóspedes, Reservas e Serviços extra |
| 4 | Relação 1:n | Alojamento → Reservas e Hóspede → Reservas (`/alojamentos/{id}/reservas`, `/hospedes/{id}/reservas`) |
| 5 | Representações em JSON | Todos os pedidos e respostas usam `application/json` |
| 6 | Documentação OpenAPI 3.0 | [`docs/openapi/openapi.yaml`](docs/openapi/openapi.yaml), também em `http://localhost:8080/api-docs` |
| 7 | Collection do Postman | [`postman/AlojamentoReservas.postman_collection.json`](postman/AlojamentoReservas.postman_collection.json) |
| 8 | MySQL como SGBD | [`database/schema.sql`](database/schema.sql): 5 tabelas com 30 registos cada |
| 9 | Node.js como servidor aplicacional | [`backend/`](backend/): Express + mysql2, com o contrato OpenAPI a validar os pedidos (*design-first*) |
| 10 | Aplicação multi-container | [`docker-compose.yml`](docker-compose.yml): containers MySQL e Node.js |
| Valorizado | Filtros por parâmetros HTTP | Parâmetros de query nas 4 coleções ([secção 5.3](#53-filtros)) |
| Valorizado | Relação m:n | Reservas ↔ Serviços extra, pela tabela `reserva_servico` (`/reservas/{id}/servicos`, `/servicos/{id}/reservas`) |

## 3. Arquitetura

```mermaid
flowchart LR
    C["Cliente<br/>Postman · Swagger UI"] -- "HTTP + JSON<br/>porta 8080" --> API
    subgraph docker ["docker compose"]
        API["alojamento-api<br/>Node.js + Express"] -- "SQL<br/>mysql:3306" --> DB[("alojamento-mysql<br/>MySQL 8.4")]
    end
```

- O **container `alojamento-api`** corre o backend Node.js. No arranque carrega o `openapi.yaml`, que valida cada pedido (`express-openapi-validator`) e gera a documentação em `/api-docs` (Swagger UI).
- O **container `alojamento-mysql`** usa a imagem oficial do MySQL 8.4, com o `schema.sql` copiado para `/docker-entrypoint-initdb.d/`, que o carrega no primeiro arranque.
- A API liga-se ao MySQL pelo nome do serviço (`mysql`), através de variáveis de ambiente (`DB_HOST`, `DB_USER`, etc.).

O backend está organizado em camadas:

```
pedido HTTP → validação OpenAPI → routes → controllers → services → models → MySQL
                                                ↑ regras de negócio   ↑ SQL
```

Mais detalhes em [`backend/README.md`](backend/README.md).

## 4. Modelo de dados

```mermaid
erDiagram
    ALOJAMENTO ||--o{ RESERVA : "tem"
    HOSPEDE ||--o{ RESERVA : "faz"
    RESERVA ||--o{ RESERVA_SERVICO : "inclui"
    SERVICO ||--o{ RESERVA_SERVICO : "aparece em"

    ALOJAMENTO {
        bigint id PK
        varchar nome
        enum tipo
        varchar localidade
        int capacidade
        decimal preco_noite
    }
    HOSPEDE {
        bigint id PK
        varchar nome
        varchar email UK
        varchar nacionalidade
    }
    RESERVA {
        bigint id PK
        bigint alojamento_id FK
        bigint hospede_id FK
        date checkin
        date checkout
        int num_hospedes
        enum estado
        decimal valor_total
    }
    SERVICO {
        bigint id PK
        varchar nome
        decimal preco
        enum tipo_preco
    }
    RESERVA_SERVICO {
        bigint reserva_id PK, FK
        bigint servico_id PK, FK
        int quantidade
        decimal preco_unitario
    }
```

O modelo completo, com todas as colunas e as regras de integridade, está em [`docs/er-model.md`](docs/er-model.md).

| Tabela | Registos | Chaves estrangeiras | Ao apagar |
| --- | --- | --- | --- |
| `alojamento` | 30 | | Recusado se tiver reservas (409) |
| `hospede` | 30 | | Recusado se tiver reservas (409) |
| `servico` | 30 | | Recusado se estiver em reservas (409) |
| `reserva` | 30 | `alojamento_id`, `hospede_id` | Apaga os seus serviços extra (ON DELETE CASCADE) |
| `reserva_servico` | 30 | `reserva_id`, `servico_id` | |

Os dados são fictícios.

## 5. Recursos e endpoints

O desenho completo dos recursos (passos do *Resource-oriented design*) está em [`docs/desenho-recursos.md`](docs/desenho-recursos.md).

### 5.1 Operações CRUD e relações

| Método | URI | Descrição | Respostas |
| --- | --- | --- | --- |
| `GET` | `/alojamentos` | Listar alojamentos (com filtros opcionais) | 200, 400 |
| `POST` | `/alojamentos` | Criar alojamento | 201, 400 |
| `GET` | `/alojamentos/{id}` | Obter um alojamento | 200, 404 |
| `PUT` | `/alojamentos/{id}` | Atualizar alojamento | 200, 400, 404 |
| `DELETE` | `/alojamentos/{id}` | Apagar alojamento | 204, 404, 409 |
| `GET` | `/alojamentos/{id}/reservas` | Reservas de um alojamento (1:n) | 200, 404 |
| `GET` | `/hospedes` | Listar hóspedes (com filtros opcionais) | 200, 400 |
| `POST` | `/hospedes` | Criar hóspede | 201, 400, 409 |
| `GET` | `/hospedes/{id}` | Obter um hóspede | 200, 404 |
| `PUT` | `/hospedes/{id}` | Atualizar hóspede | 200, 400, 404, 409 |
| `DELETE` | `/hospedes/{id}` | Apagar hóspede | 204, 404, 409 |
| `GET` | `/hospedes/{id}/reservas` | Reservas de um hóspede (1:n) | 200, 404 |
| `GET` | `/reservas` | Listar reservas (com filtros opcionais) | 200, 400 |
| `POST` | `/reservas` | Criar reserva | 201, 400, 404, 409 |
| `GET` | `/reservas/{id}` | Obter uma reserva | 200, 404 |
| `PUT` | `/reservas/{id}` | Atualizar reserva | 200, 400, 404, 409 |
| `DELETE` | `/reservas/{id}` | Apagar reserva (e os seus serviços extra) | 204, 404 |
| `GET` | `/reservas/{id}/servicos` | Serviços extra de uma reserva (m:n) | 200, 404 |
| `POST` | `/reservas/{id}/servicos` | Acrescentar um serviço a uma reserva (m:n) | 201, 400, 404, 409 |
| `DELETE` | `/reservas/{id}/servicos/{servicoId}` | Retirar um serviço de uma reserva (m:n) | 204, 404 |
| `GET` | `/servicos` | Listar serviços extra (com filtros opcionais) | 200, 400 |
| `POST` | `/servicos` | Criar serviço extra | 201, 400 |
| `GET` | `/servicos/{id}` | Obter um serviço extra | 200, 404 |
| `PUT` | `/servicos/{id}` | Atualizar serviço extra | 200, 400, 404 |
| `DELETE` | `/servicos/{id}` | Apagar serviço extra | 204, 404, 409 |
| `GET` | `/servicos/{id}/reservas` | Reservas que incluem um serviço (m:n) | 200, 404 |

### 5.2 Exemplo de representação

`GET /reservas/1`

```json
{
  "id": 1,
  "alojamentoId": 1,
  "hospedeId": 1,
  "checkin": "2026-10-10",
  "checkout": "2026-10-13",
  "numHospedes": 2,
  "estado": "concluida",
  "valorTotal": 421
}
```

Os erros são devolvidos em JSON, por exemplo `{ "message": "Reserva não encontrada." }`.

### 5.3 Filtros

Todos os filtros são opcionais e podem ser combinados.

| URI | Parâmetro | Exemplo |
| --- | --- | --- |
| `/alojamentos` | `localidade`, `tipo`, `capacidadeMin` | `/alojamentos?localidade=Porto&tipo=quarto` |
| `/hospedes` | `nome` (pesquisa parcial), `nacionalidade` | `/hospedes?nome=Silva` |
| `/reservas` | `checkin` (a partir de), `checkout` (até), `estado`, `alojamento`, `hospede` | `/reservas?checkin=2026-12-01&estado=confirmada` |
| `/servicos` | `precoMax`, `tipoPreco` | `/servicos?precoMax=10&tipoPreco=por_noite` |

## 6. Regras de negócio

| Regra | Resposta se falhar |
| --- | --- |
| O pedido tem de cumprir o contrato OpenAPI (campos obrigatórios, tipos, valores permitidos) | 400 |
| O `checkout` tem de ser posterior ao `checkin` | 400 |
| O número de hóspedes não pode ultrapassar a capacidade do alojamento | 400 |
| O alojamento e o hóspede de uma reserva têm de existir | 404 |
| Uma reserva não pode ter datas sobrepostas a outra reserva ativa (não cancelada) do mesmo alojamento | 409 |
| Um serviço só pode ser acrescentado uma vez a cada reserva | 409 |
| O email de cada hóspede é único | 409 |
| Não se apaga um alojamento ou hóspede com reservas, nem um serviço usado em reservas | 409 |

**Cálculo do valor total** (feito pelo servidor sempre que a reserva ou os seus serviços mudam):

```
valorTotal = noites × precoNoite + Σ serviços
  serviço por_noite:   preço × quantidade × noites
  serviço por_pessoa:  preço × quantidade × número de hóspedes
  serviço por_reserva: preço × quantidade
```

O preço de cada serviço fica guardado na reserva (`preco_unitario`) no momento em que é acrescentado, por isso alterar o preço de um serviço não muda as reservas já feitas.


## 7. Instalação e execução

### 7.1 Com Docker (recomendado)

Requisitos: Docker Desktop (ou Docker Engine com o plugin compose).

Para executar as imagens publicadas no Docker Hub, sem construir localmente:

```bash
docker compose pull
docker compose up -d
```

- API: http://localhost:8080
- Documentação (Swagger UI): http://localhost:8080/api-docs
- MySQL (para consultas): `localhost:3307`, utilizador `root`, password `12345678`

O primeiro arranque demora alguns segundos, enquanto o MySQL carrega os dados. Para repor a base de dados no estado inicial:

```bash
docker compose down -v
docker compose up -d
```

Para construir as imagens localmente e arrancar a aplicação:

```bash
docker compose -f docker-compose.yml -f docker-compose.build.yml up --build
```

### 7.2 Sem Docker (MySQL e Node.js locais)

```bash
mysql -u root -p --default-character-set=utf8mb4 < database/schema.sql
cd backend
npm install
npm start
```

Os dados de ligação por omissão são `localhost`, `root`, `12345678`, `alojamento_local`; ver as variáveis de ambiente em [`backend/README.md`](backend/README.md).

### 7.3 Publicar as imagens no DockerHub

```bash
docker login
docker compose -f docker-compose.yml -f docker-compose.build.yml build
docker compose -f docker-compose.yml -f docker-compose.build.yml push
```

## 8. Testes com o Postman

Importar [`postman/AlojamentoReservas.postman_collection.json`](postman/AlojamentoReservas.postman_collection.json) no Postman. A coleção tem 46 pedidos em 9 pastas:

| Pasta | Conteúdo |
| --- | --- |
| 1 a 4 | CRUD de cada recurso |
| 5 | Filtros |
| 6 | Relações 1:n |
| 7 | Relação m:n, incluindo o recálculo do valor total |
| 8 | Erros esperados (400, 404, 409) |
| 9 | Limpeza dos registos criados |

Cada pedido tem um teste ao código de estado. Os pedidos de criação guardam o `id` devolvido em variáveis da coleção (`novoHospedeId`, `novaReservaId`, etc.), usadas pelos pedidos seguintes. Para correr tudo de uma vez: **Run collection**, com a base de dados no estado inicial. O endereço da API está na variável `baseUrl` (`http://localhost:8080`).

## 9. Referências

- Slides: *REST Services*, *Node.js* e *OpenAPI 3.0*.
- OpenAPI Specification 3.0: https://spec.openapis.org/oas/v3.0.3
- Express: https://expressjs.com/
- express-openapi-validator: https://cdimascio.github.io/express-openapi-validator-documentation/
- mysql2: https://sidorares.github.io/node-mysql2/docs
- Imagem oficial do MySQL: https://hub.docker.com/_/mysql
- Docker Compose: https://docs.docker.com/compose/

## 10. Galeria

Capturas de ecrã da aplicação a funcionar. As imagens estão em [`docs/images/`](docs/images/).

### Docker

| | |
| --- | --- |
| ![Construção das imagens (`docker compose build`)](docs/images/01-docker-build.png) | ![Publicação no DockerHub e arranque (`push` e `up`)](docs/images/02-docker-push-up.png) |
| Construção das imagens (`docker compose build`) | Publicação no DockerHub e arranque (`push` e `up`) |
| ![MySQL pronto e API ligada à base de dados](docs/images/03-docker-api-a-correr.png) | ![Os 2 containers no Docker Desktop](docs/images/04-docker-desktop.png) |
| MySQL pronto e API ligada à base de dados | Os 2 containers no Docker Desktop |
| ![Os 2 repositórios públicos no DockerHub](docs/images/05-dockerhub.png) | |
| Os 2 repositórios públicos no DockerHub |  |

### Documentação OpenAPI (Swagger UI)

| | |
| --- | --- |
| ![Endpoints de Alojamentos](docs/images/06-swagger-alojamentos.png) | ![Endpoints de Hóspedes](docs/images/07-swagger-hospedes.png) |
| Endpoints de Alojamentos | Endpoints de Hóspedes |
| ![Endpoints de Reservas (incluindo a relação m:n)](docs/images/08-swagger-reservas.png) | ![Endpoints de Serviços extra](docs/images/09-swagger-servicos.png) |
| Endpoints de Reservas (incluindo a relação m:n) | Endpoints de Serviços extra |
| ![Schemas: valores permitidos (enums)](docs/images/10-schemas-enums.png) | ![Schema Alojamento](docs/images/11-schema-alojamento.png) |
| Schemas: valores permitidos (enums) | Schema Alojamento |
| ![Schema Hóspede](docs/images/12-schema-hospede.png) | ![Schema Reserva](docs/images/13-schema-reserva.png) |
| Schema Hóspede | Schema Reserva |
| ![Schema Serviço](docs/images/14-schema-servico.png) | ![Schemas ReservaServico e Erro](docs/images/15-schema-reservaservico-erro.png) |
| Schema Serviço | Schemas ReservaServico e Erro |

### Pedidos e filtros

| | |
| --- | --- |
| ![`GET /alojamentos`: lista em JSON](docs/images/16-get-alojamentos.png) | ![Filtros combinados (localidade, tipo e capacidade)](docs/images/17-filtros-parametros.png) |
| `GET /alojamentos`: lista em JSON | Filtros combinados (localidade, tipo e capacidade) |
| ![Filtro sem resultados: lista vazia com código 200](docs/images/18-filtros-sem-resultados.png) | ![Filtro `localidade=Porto` e `capacidadeMin=4`](docs/images/19-filtros-resultado.png) |
| Filtro sem resultados: lista vazia com código 200 | Filtro `localidade=Porto` e `capacidadeMin=4` |

### Testes com o Postman

| | |
| --- | --- |
| ![Run collection: 78 testes, 0 falhas](docs/images/20-postman-78-testes.png) | ![Reserva aceite (201) e reserva com datas sobrepostas (409)](docs/images/23-postman-201-vs-409.png) |
| Run collection: 78 testes, 0 falhas | Reserva aceite (201) e reserva com datas sobrepostas (409) |
| ![Reserva criada (201) com o valor total calculado](docs/images/21-postman-reserva-201.png) | ![Datas sobrepostas: erro 409](docs/images/22-postman-reserva-409.png) |
| Reserva criada (201) com o valor total calculado | Datas sobrepostas: erro 409 |
| ![Serviços extra de uma reserva (relação m:n)](docs/images/24-postman-relacao-mn.png) | |
| Serviços extra de uma reserva (relação m:n) |  |

## 11. Utilização de IA

Conforme pedido no enunciado, cada elemento descreve as ferramentas de IA que usou,
as prompts principais, o contributo para o resultado e uma reflexão crítica.

### Giovana Lima (A046364)

**Ferramenta:** Claude (Anthropic), com acesso ao repositório e ao navegador.

**Prompts principais**

| # | Prompt |
| --- | --- |
| 1 | "Analisa o repositório do projeto e explica-me a estrutura de forma simples." |
| 2 | "Verifica cada requisito e lista do que falta." |
| 3 | "Antes de eu apagar o ficheiro database/docker-compose.yml, confirma se é usado em algum lado do projeto." |
| 4 | "Ajuda a publicar as imagens Docker no DockerHub." |
| 5 | "Explica o que é o Docker Compose, o que faz e para que serve." |

**O que eu fiz e decidi**
- Defini as prioridades do trabalho com base no enunciado do M2.
- Instalei e configurei o ambiente Docker no meu computador (Docker Desktop e WSL).
- Clonei o repositório e corri a aplicação com `docker compose up`.
- Criei a conta `inf26dw1g31` no DockerHub, construí e publiquei as 2 imagens.
- Testei a API no Swagger: listagem de alojamentos e filtros combinados.
- Importei e corri a collection do Postman (78 testes, 0 falhas).
- Testei as regras de negócio: reserva aceite (201) e reserva com datas sobrepostas (409).
- Tirei e selecionei as capturas de ecrã para a galeria e enviei-as para o GitHub.
- Pedi a verificação de todas as dependências antes de apagar qualquer ficheiro.

**Reflexão crítica**
- A IA foi útil para verificar o trabalho de forma sistemática, comparando cada
  requisito do enunciado com o que estava no repositório.
- Usei a IA como apoio e não como substituto: todas as decisões foram minhas e
  nenhuma alteração foi publicada sem a minha revisão.
- Validei os resultados por mim, correndo a aplicação no meu computador e
  testando-a no Swagger e no Postman, em vez de confiar apenas no que a IA dizia.
- Pedir à IA para confirmar as dependências antes de apagar ficheiros mostrou ser
  uma boa prática, porque evita partir o projeto.
- Também usei a IA para aprender: pedi explicações sobre o Docker Compose e o
  Swagger.

### Tonilson Aguiar (A050175)

**Ferramentas:** Gemini (Google) e ChatGPT (OpenAI), usados como apoio na definição da estrutura inicial do projeto, revisão técnica, testes e configuração Docker.

**Prompts principais**

| # | Prompt |
| --- | --- |
| 1 | "Ajuda-me a estruturar uma base inicial simples para uma API REST em Node.js com pastas organizadas, para servir de ponto de partida à equipa." |
| 2 | "Revê este ficheiro openapi.yaml e verifica se existem exemplos inválidos, descrições incompletas ou incoerências com as rotas da API." |
| 3 | "Sugere cenários de teste para validar CRUD, filtros HTTP, relações 1:n e m:n, cálculo do valor total e códigos de erro 400, 404 e 409." |
| 4 | "Como separar o docker-compose.yml de execução do ficheiro de build local usando apenas imagens do Docker Hub, sem afetar testes já existentes?" |
| 5 | "Como isolar os contentores e as portas deste projeto para evitar conflitos com outros serviços Docker e com o MySQL local?" |


- Criei a estrutura inicial do repositório e um sistema base de exemplo em Node.js para servir de modelo e ponto de partida para o grupo trabalhar de forma organizada.
- Coordenei a divisão inicial do trabalho com a equipa: arranquei com a base do backend enquanto o César avançou com o contrato OpenAPI e a base de dados, tendo posteriormente pegado nessa estrutura inicial para concluir toda a implementação do backend.
- Revi o contrato `docs/openapi/openapi.yaml` e corrigi o campo `nome` vazio em `AlojamentoExemplo` e a descrição incompleta do endpoint `POST /reservas`.
- Executei testes funcionais completos à API em Docker (CRUD nos 4 recursos, filtros por query params, relações 1:n e m:n, recálculo de `valorTotal` e respostas 400, 404 e 409), mantendo o isolamento das portas `8080` e `3307`.
- Separei a configuração multi-container em dois ficheiros (`docker-compose.yml` apenas para execução a partir das imagens do Docker Hub e `docker-compose.build.yml` para construção local) e criei o `.dockerignore` na raiz.
- Validei ambos os ficheiros com `docker compose config` e testei o arranque isolado do `docker-compose.yml` numa pasta temporária sem o código-fonte ao lado.
- Atualizei a documentação (`README.md` e `database/README.md`) com os links públicos do Docker Hub e os novos comandos de execução/build, além de limpar ficheiros placeholder desnecessários no backend.

**Conclusaõ**
- O Gemini e o ChatGPT foram úteis para comparar opções de organização de pastas no arranque do trabalho, estruturar casos de teste mais abrangentes e identificar pequenos erros de configuração no OpenAPI e no Docker.
- As ferramentas serviram apenas como apoio técnico: a estrutura base, a articulação com o resto do grupo e todas as decisões de arquitetura foram revistas e aplicadas por mim.
- Não confiei nas respostas geradas sem validação prática; cada correção foi confirmada localmente correndo os contentores, testando os pedidos à API e verificando que os 78 testes do Postman da equipa não eram afetados.
- Separar o ficheiro de execução do ficheiro de build ajudou-me a consolidar a diferença entre construir imagens em desenvolvimento e distribuir uma aplicação pronta a correr noutra máquina através do Docker Hub.

### César Maia (A048619)
 **Ferramentas:** Utilizei Claude(Anthropic) para apoio na estrutura principal do projeto e na revisão de código ou erros sucintos no meio do desenvolvimento de algumas tarefas.

 **Prompts principais**
 
| # | Prompt |
| --- | --- |
| 1 | "Ajuda-me a criar exemplos de serviços Node.js com 'mysql2' e fazer ligação a um ficheiro db.js " |
| 2 | "Revê o código do meu alojamentocontroller para ter a certeza de que não vai haver erro com o resto das hierarquias" |
| 3 | "O que achas que devo melhorar nos meus serviços?"

** Conclusão **
- O claude foi uma boa ferramenta para me conseguir organizar e agendar algumas das tarefas que ainda estavam por fazer ou rever em questões de código devido a falhas.
- Consegui resolver e documentar bastante informação daquilo que pesquisei para resolver os problemas de routes e services que tive no backend.
- Tentei ao máximo perguntar várias vezes se a rota que ele me aconselhava era realmente a correta conforme os ficheiros que fui criando para o projeto, pois muitas vezes as falhas tornavam-se constantes.
