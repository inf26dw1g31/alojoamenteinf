# Modelo Entidade-Relacionamento

```mermaid
erDiagram
    ALOJAMENTO ||--o{ RESERVA : "tem"
    HOSPEDE ||--o{ RESERVA : "faz"
    RESERVA }o--o{ SERVICO_EXTRA : "inclui"
    RESERVA_SERVICO {
        int reserva_id FK
        int servico_id FK
    }

    ALOJAMENTO {
        int id PK
        string nome
        string localidade
        string tipo
        int capacidade
    }
    HOSPEDE {
        int id PK
        string nome
        string nacionalidade
        string email
    }
    RESERVA {
        int id PK
        int alojamento_id FK
        int hospede_id FK
        date checkin
        date checkout
        string estado
    }
    SERVICO_EXTRA {
        int id PK
        string nome
        decimal preco
    }
```

## Cardinalidades

- Alojamento → Reserva: 1:n
- Hóspede → Reserva: 1:n
- Reserva ↔ Serviço extra: m:n, implementada pela tabela `reserva_servico`
