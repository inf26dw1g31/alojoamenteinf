# Modelo Entidade-Relacionamento

Base de dados `alojamento_local` (MySQL 8.4). O script completo, com as tabelas e os dados, está em [`database/schema.sql`](../database/schema.sql).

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
        varchar morada
        int capacidade
        decimal preco_noite
        varchar descricao
    }
    HOSPEDE {
        bigint id PK
        varchar nome
        varchar email UK
        varchar telefone
        varchar nacionalidade
        varchar documento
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
        varchar descricao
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

## Cardinalidades

| Relação | Tipo | Implementação |
| --- | --- | --- |
| Alojamento → Reserva | 1:n | `reserva.alojamento_id` → `alojamento.id` |
| Hóspede → Reserva | 1:n | `reserva.hospede_id` → `hospede.id` |
| Reserva ↔ Serviço extra | m:n | Tabela de ligação `reserva_servico`, com chave primária `(reserva_id, servico_id)` |

## Regras de integridade

| Chave estrangeira | Ao apagar o registo referido |
| --- | --- |
| `reserva.alojamento_id` | Recusado (`RESTRICT`): a API devolve 409 |
| `reserva.hospede_id` | Recusado (`RESTRICT`): a API devolve 409 |
| `reserva_servico.reserva_id` | Apaga também os serviços da reserva (`CASCADE`) |
| `reserva_servico.servico_id` | Recusado (`RESTRICT`): a API devolve 409 |

Restrições `CHECK`: `checkout > checkin`, `capacidade >= 1`, `num_hospedes >= 1`, `quantidade >= 1`, preços não negativos. O email do hóspede é único.

Na base de dados as colunas usam *snake_case* (`preco_noite`); na API os mesmos campos usam *camelCase* (`precoNoite`). A conversão é feita nas queries dos modelos (`backend/src/models/`), com `AS`.
