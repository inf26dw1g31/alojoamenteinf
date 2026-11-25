# 1. Desenho orientado a recursos

Tema: **gestão de alojamento local e reservas**. A API disponibiliza 4 recursos (Alojamentos, Hóspedes, Reservas e Serviços extra), com duas relações 1:n e uma relação m:n.

O desenho segue os 5 passos do *Resource-oriented design* lecionado: determinar os recursos, decidir os métodos, ligar os recursos, determinar os schemas e escolher o content type.

---

## 1.1 Determinar os recursos

Os URIs usam nomes no plural (substantivos, não verbos) e não revelam a tecnologia usada na implementação.

| Recurso | Descrição | Coleção | Item |
| --- | --- | --- | --- |
| Alojamento | Unidade que pode ser reservada (barco, apartamento, quarto, moradia) | `/alojamentos` | `/alojamentos/{id}` |
| Hóspede | Pessoa responsável por uma reserva | `/hospedes` | `/hospedes/{id}` |
| Reserva | Estadia de um hóspede num alojamento, entre duas datas | `/reservas` | `/reservas/{id}` |
| Serviço extra | Serviço que pode ser acrescentado a uma reserva (pequeno-almoço, limpeza, transfer) | `/servicos` | `/servicos/{id}` |

---

## 1.2 Decidir os métodos de cada recurso

### Operações CRUD

| URI | GET | POST | PUT | DELETE |
| --- | --- | --- | --- | --- |
| `/alojamentos` | Listar alojamentos | Criar alojamento | | |
| `/alojamentos/{id}` | Obter um alojamento | | Atualizar alojamento | Apagar alojamento |
| `/hospedes` | Listar hóspedes | Criar hóspede | | |
| `/hospedes/{id}` | Obter um hóspede | | Atualizar hóspede | Apagar hóspede |
| `/reservas` | Listar reservas | Criar reserva | | |
| `/reservas/{id}` | Obter uma reserva | | Atualizar reserva | Apagar reserva |
| `/servicos` | Listar serviços | Criar serviço | | |
| `/servicos/{id}` | Obter um serviço | | Atualizar serviço | Apagar serviço |

### Operações sobre as relações

| URI | Método | Descrição | Relação |
| --- | --- | --- | --- |
| `/alojamentos/{id}/reservas` | GET | Reservas de um alojamento | 1:n |
| `/hospedes/{id}/reservas` | GET | Reservas de um hóspede | 1:n |
| `/reservas/{id}/servicos` | GET | Serviços extra de uma reserva | m:n |
| `/reservas/{id}/servicos` | POST | Acrescentar um serviço a uma reserva | m:n |
| `/reservas/{id}/servicos/{servicoId}` | DELETE | Retirar um serviço de uma reserva | m:n |
| `/servicos/{id}/reservas` | GET | Reservas que incluem um serviço | m:n |

### Filtros (parâmetros de query)

Todos os filtros são opcionais e podem ser combinados.

| URI | Parâmetro | Tipo | Significado |
| --- | --- | --- | --- |
| `/alojamentos` | `localidade` | string | Alojamentos dessa localidade |
| | `tipo` | string | `barco`, `apartamento`, `quarto` ou `moradia` |
| | `capacidadeMin` | integer | Alojamentos com pelo menos essa capacidade |
| `/hospedes` | `nome` | string | Hóspedes cujo nome contém o texto |
| | `nacionalidade` | string | Hóspedes dessa nacionalidade |
| `/reservas` | `checkin` | string (date) | Reservas com entrada nessa data ou depois |
| | `checkout` | string (date) | Reservas com saída nessa data ou antes |
| | `estado` | string | `pendente`, `confirmada`, `cancelada` ou `concluida` |
| | `alojamento` | integer | Reservas desse alojamento (id) |
| | `hospede` | integer | Reservas desse hóspede (id) |
| `/servicos` | `precoMax` | number | Serviços com preço igual ou inferior |

Exemplo: `GET /reservas?checkin=2026-12-01&estado=confirmada`

### Códigos de estado HTTP

| Método | Sucesso | Erros possíveis |
| --- | --- | --- |
| GET (coleção) | `200 OK` | `400 Bad Request` (filtro inválido) |
| GET (item) | `200 OK` | `404 Not Found` |
| POST | `201 Created` | `400 Bad Request`, `404 Not Found` (alojamento, hóspede ou serviço inexistente), `409 Conflict` |
| PUT | `200 OK` | `400 Bad Request`, `404 Not Found`, `409 Conflict` |
| DELETE | `204 No Content` | `404 Not Found`, `409 Conflict` |

Situações de `409 Conflict`:
- criar ou alterar uma reserva com datas sobrepostas a outra reserva do mesmo alojamento;
- acrescentar a uma reserva um serviço que ela já tem;
- apagar um alojamento ou um hóspede que ainda tem reservas.

---

## 1.3 Ligar os recursos

| Relação | Cardinalidade | Regra |
| --- | --- | --- |
| Alojamento → Reserva | 1:n | Um alojamento tem várias reservas; cada reserva corresponde a um único alojamento |
| Hóspede → Reserva | 1:n | Um hóspede faz várias reservas; cada reserva pertence a um único hóspede |
| Reserva ↔ Serviço extra | m:n | Uma reserva pode ter vários serviços; um serviço pode estar em várias reservas |

A relação m:n é guardada numa tabela de ligação, `reserva_servico`, que regista também a quantidade e o preço do serviço no momento da reserva.

```mermaid
erDiagram
    ALOJAMENTO ||--o{ RESERVA : "tem"
    HOSPEDE ||--o{ RESERVA : "faz"
    RESERVA ||--o{ RESERVA_SERVICO : "inclui"
    SERVICO ||--o{ RESERVA_SERVICO : "aparece em"

    ALOJAMENTO {
        bigint id PK
        varchar nome
        varchar tipo
        varchar localidade
        varchar morada
        int capacidade
        decimal precoNoite
        varchar descricao
    }
    HOSPEDE {
        bigint id PK
        varchar nome
        varchar email
        varchar telefone
        varchar nacionalidade
        varchar documento
    }
    RESERVA {
        bigint id PK
        bigint alojamentoId FK
        bigint hospedeId FK
        date checkin
        date checkout
        int numHospedes
        varchar estado
        decimal valorTotal
    }
    SERVICO {
        bigint id PK
        varchar nome
        varchar descricao
        decimal preco
        varchar tipoPreco
    }
    RESERVA_SERVICO {
        bigint reservaId PK, FK
        bigint servicoId PK, FK
        int quantidade
        decimal precoUnitario
    }
```

---

## 1.4 Determinar os schemas

Os campos marcados com ✓ são obrigatórios no POST e no PUT. O `id` é gerado pela base de dados.

### Alojamento

| Campo | Tipo | Obrigatório | Exemplo |
| --- | --- | --- | --- |
| id | integer (int64) | | `1` |
| nome | string | ✓ | `"Sleepboat Douro"` |
| tipo | string (enum) | ✓ | `"barco"` |
| localidade | string | ✓ | `"Porto"` |
| morada | string | | `"Cais de Gaia, 4400-111 Vila Nova de Gaia"` |
| capacidade | integer (mín. 1) | ✓ | `4` |
| precoNoite | number | ✓ | `120.00` |
| descricao | string | | `"Barco-casa com vista para a Ribeira"` |

### Hóspede

| Campo | Tipo | Obrigatório | Exemplo |
| --- | --- | --- | --- |
| id | integer (int64) | | `1` |
| nome | string | ✓ | `"Ana Ferreira"` |
| email | string (email) | ✓ | `"ana.ferreira@example.com"` |
| telefone | string | | `"+351 912 345 678"` |
| nacionalidade | string | ✓ | `"Portuguesa"` |
| documento | string | | `"CC 12345678"` |

### Reserva

| Campo | Tipo | Obrigatório | Exemplo |
| --- | --- | --- | --- |
| id | integer (int64) | | `1` |
| alojamentoId | integer (int64) | ✓ | `1` |
| hospedeId | integer (int64) | ✓ | `3` |
| checkin | string (date) | ✓ | `"2026-12-01"` |
| checkout | string (date) | ✓ | `"2026-12-04"` |
| numHospedes | integer (mín. 1) | ✓ | `2` |
| estado | string (enum) | | `"confirmada"` (por omissão `"pendente"`) |
| valorTotal | number | | `360.00` (calculado pelo servidor) |

Regras: o `checkout` tem de ser posterior ao `checkin`, e o `numHospedes` não pode ultrapassar a capacidade do alojamento.

### Serviço extra

| Campo | Tipo | Obrigatório | Exemplo |
| --- | --- | --- | --- |
| id | integer (int64) | | `1` |
| nome | string | ✓ | `"Pequeno-almoço"` |
| descricao | string | | `"Pequeno-almoço continental servido a bordo"` |
| preco | number | ✓ | `12.50` |
| tipoPreco | string (enum) | ✓ | `"por_pessoa"`, `"por_noite"` ou `"por_reserva"` |

### Serviço de uma reserva (relação m:n)

Representação devolvida por `GET /reservas/{id}/servicos` e enviada no `POST`.

| Campo | Tipo | Obrigatório | Exemplo |
| --- | --- | --- | --- |
| servicoId | integer (int64) | ✓ | `2` |
| nome | string | (só na resposta) | `"Limpeza extra"` |
| quantidade | integer (mín. 1) | | `1` |
| precoUnitario | number | (só na resposta) | `25.00` |

---

## 1.5 Escolher o content type

- Pedidos e respostas em **JSON** (`application/json`).
- Datas como string no formato `YYYY-MM-DD` (`format: date` no OpenAPI).
- Valores monetários em euros, como número com duas casas decimais.
- O `POST` devolve `201 Created` com a representação do recurso criado (incluindo o `id` gerado).
