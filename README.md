# Alojamento & Reservas — API REST

**Desenvolvimento Web I · Avaliação Contínua, Momento 2 · Universidade da Maia**

| | |
| --- | --- |
| Grupo | inf26dw1g31 |
| Elementos | _[nome e número de cada elemento]_ |
| Repositório | https://github.com/inf26dw1g31/alojoamenteinf |
| Imagens Docker | `inf26dw1g31/alojamento-api` · `inf26dw1g31/alojamento-mysql` |
| Base URI | `http://localhost:8080` |

## Índice

1. [Tema](#1-tema)
2. [Requisitos cumpridos](#2-requisitos-cumpridos)
3. [Arquitetura](#3-arquitetura)
4. [Modelo de dados](#4-modelo-de-dados)
5. [Recursos e endpoints](#5-recursos-e-endpoints)
6. [Regras de negócio](#6-regras-de-negócio)
7. [Estrutura do repositório](#7-estrutura-do-repositório)
8. [Instalação e execução](#8-instalação-e-execução)
9. [Testes com o Postman](#9-testes-com-o-postman)
10. [Organização do trabalho](#10-organização-do-trabalho)
11. [Utilização de ferramentas de IA](#11-utilização-de-ferramentas-de-ia)
12. [Referências](#12-referências)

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

## 7. Estrutura do repositório

```
.
├── README.md                   Relatório (este ficheiro)
├── docker-compose.yml          Aplicação multi-container
├── backend/                    API Node.js (Express + mysql2)
│   ├── Dockerfile
│   ├── package.json
│   └── src/                    config · routes · controllers · services · models · middlewares
├── database/
│   ├── Dockerfile              Imagem MySQL com os dados
│   └── schema.sql              Tabelas e 30 registos por tabela
├── docs/
│   ├── openapi/openapi.yaml    Contrato OpenAPI 3.0
│   ├── er-model.md             Modelo entidade-relacionamento
│   └── desenho-recursos.md     Desenho orientado a recursos
├── postman/
│   └── AlojamentoReservas.postman_collection.json
└── frontend/                   Reservado para uma interface Web (fora do âmbito deste momento)
```

## 8. Instalação e execução

### 8.1 Com Docker (recomendado)

Requisitos: Docker Desktop (ou Docker Engine com o plugin compose).

```bash
docker compose up --build
```

- API: http://localhost:8080
- Documentação (Swagger UI): http://localhost:8080/api-docs
- MySQL (para consultas): `localhost:3307`, utilizador `root`, password `12345678`

O primeiro arranque demora alguns segundos, enquanto o MySQL carrega os dados. Para repor a base de dados no estado inicial:

```bash
docker compose down -v
docker compose up --build
```

Para usar as imagens publicadas no DockerHub, sem as construir:

```bash
docker compose pull
docker compose up
```

### 8.2 Sem Docker (MySQL e Node.js locais)

```bash
mysql -u root -p --default-character-set=utf8mb4 < database/schema.sql
cd backend
npm install
npm start
```

Os dados de ligação por omissão são `localhost`, `root`, `12345678`, `alojamento_local`; ver as variáveis de ambiente em [`backend/README.md`](backend/README.md).

### 8.3 Publicar as imagens no DockerHub

```bash
docker login
docker compose build
docker compose push
```

## 9. Testes com o Postman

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

## 10. Organização do trabalho

| Responsável | Pasta de trabalho | Entregável |
| --- | --- | --- |
| Backend | `backend/` | API REST Node.js e integração MySQL |
| API/Docs | `docs/openapi/` e `postman/` | Contrato OpenAPI e collection |
| Base de dados | `database/` | Modelo ER, esquema e dados |
| Frontend | `frontend/` | Aplicação Web (não exigida neste momento) |

_[Completar com o nome do elemento responsável por cada parte.]_

## 11. Utilização de ferramentas de IA

> _Secção a rever e completar pelo grupo antes da entrega: confirmar a lista, acrescentar o uso feito por cada elemento e escrever a reflexão crítica._

**Ferramenta:** Claude (Anthropic), através da aplicação claude.ai.

### 11.1 Prompts principais e contributo

| # | Prompt (resumido) | O que a ferramenta produziu | O que o grupo fez com o resultado |
| --- | --- | --- | --- |
| 1 | "Dá-me ideias para concluir esta avaliação" (com o enunciado em anexo) | Quatro propostas de tema com recursos, relações 1:n e m:n e filtros | Escolhemos o tema de alojamento local |
| 2 | "Dá-me apenas os passos a fazer conforme o que foi lecionado" (com os slides de REST, Node.js e OpenAPI) | Plano em 8 passos alinhado com os slides | _[completar]_ |
| 3 | "Faz-me o passo 1" | Desenho dos recursos: URIs, métodos, filtros, códigos de estado, relações, schemas e diagrama ER | _[completar: o que foi revisto ou alterado]_ |
| 4 | "Vamos fazer isto" (passo 2, base de dados) | Script SQL com 5 tabelas, chaves estrangeiras, restrições e 30 registos por tabela | _[confirmar: testado no MySQL local]_ |
| 5 | "Faz o resto que falta adicionar a este projeto" | Contrato OpenAPI, configuração Docker, coleção do Postman e esboço do relatório | Ficheiros integrados na estrutura do repositório |
| 6 | Pedido para juntar o trabalho à estrutura já existente no repositório | Backend em `backend/src` (camadas do grupo), correção do Docker e atualização da documentação | _[completar: o que foi testado, corrigido e alterado]_ |

### 11.2 Como foi validado

- A ferramenta testou as rotas, os controllers, os serviços e os modelos numa base de dados de teste com os mesmos dados, usando a sequência da coleção do Postman (45 pedidos com o código de estado esperado). A validação pelo contrato OpenAPI, o MySQL real e o Docker não foram testados pela ferramenta.
- _[completar: testes feitos pelo grupo com o Docker e com a coleção do Postman]_

### 11.3 Reflexão crítica

_[A escrever pelo grupo. Sugestões de pontos: em que partes a IA poupou tempo; que erros ou suposições foi preciso corrigir; que partes o grupo teve de perceber bem para conseguir explicar na apresentação; limites da ferramenta.]_

## 12. Referências

- Slides de Desenvolvimento Web I: *REST Services*, *Node.js* e *OpenAPI 3.0* (UMAIA).
- OpenAPI Specification 3.0: https://spec.openapis.org/oas/v3.0.3
- Express: https://expressjs.com/
- express-openapi-validator: https://cdimascio.github.io/express-openapi-validator-documentation/
- mysql2: https://sidorares.github.io/node-mysql2/docs
- Imagem oficial do MySQL: https://hub.docker.com/_/mysql
- Docker Compose: https://docs.docker.com/compose/
