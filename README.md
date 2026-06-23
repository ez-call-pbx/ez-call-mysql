# ez-call-mysql

Servidor MySQL 8.0.30 pré-configurado para a plataforma EzCall. Hospeda dois
databases: `ezcall` (operação) e `reports` (CDR processado e relatórios
pré-agregados — **renomeado de `asteriskcdrdb`→`reports` em 2026-06-08**; não
confundir com o `asteriskcdrdb` REMOTO do Asterisk, que é o CDR bruto).

## Estrutura de inicialização

Os arquivos em `init-db/` rodam automaticamente via
`/docker-entrypoint-initdb.d` **apenas no primeiro boot do volume**.
Ordem de execução é alfabética:

| Arquivo | Database | Conteúdo |
|---|---|---|
| `00-init-db.sql` | `reports` | `CREATE TABLE` (call_processed, report_*) |
| `01-init-db.sql` | `ezcall` | `CREATE TABLE` (agents, users, events, ...) |
| `02-init-db.sql` | `ezcall` | Functions, events, triggers |
| `03-init-db.sql` | `reports` | (vazio) — evento `purge_old_logs` REMOVIDO em 2026-06-08 |
| `04-indexes-ezcall.sql` | `ezcall` | Índices de performance |
| `05-indexes-asteriskcdrdb.sql` | `reports` | Índices de performance (arquivo mantém o nome legado `asteriskcdrdb`) |

## Índices de performance

Os índices de performance vivem **separados dos `CREATE TABLE`** em
[`init-db/04-indexes-ezcall.sql`](init-db/04-indexes-ezcall.sql) e
[`init-db/05-indexes-asteriskcdrdb.sql`](init-db/05-indexes-asteriskcdrdb.sql).

**Por que separados?**

- Mantém os `CREATE TABLE` enxutos e auditáveis.
- Permite versionar índices independentemente do schema.
- Facilita aplicar em ambientes existentes sem mexer no boot.

**Idempotência**: cada `CREATE INDEX` é precedido de checagem em
`INFORMATION_SCHEMA.STATISTICS`. Rodar múltiplas vezes é seguro — índices
existentes geram uma linha `info: "<nome> already exists"` em vez de erro.

> **Por que não `CREATE INDEX IF NOT EXISTS`?** MySQL 8.x não suporta essa
> sintaxe (só MariaDB e PostgreSQL). O padrão prepared-statement +
> `INFORMATION_SCHEMA` é o equivalente portátil.

### Como aplicar em ambientes existentes

Em ambientes onde o volume MySQL já foi criado (i.e., os arquivos `init-db/`
não rodam mais automaticamente), aplique os índices manualmente:

```bash
# Ambos os arquivos são idempotentes — pode rodar de novo sem medo.
docker exec -i ez-call-mysql mysql -uroot -p"$MYSQL_ROOT_PASSWORD" \
  < ez-call-mysql/init-db/04-indexes-ezcall.sql

docker exec -i ez-call-mysql mysql -uroot -p"$MYSQL_ROOT_PASSWORD" \
  < ez-call-mysql/init-db/05-indexes-asteriskcdrdb.sql
```

A senha do root sai do `.env` (`MYSQL_ROOT_PASSWORD`) — em dev, é o mesmo
`REDIS_PASS` por convenção do compose.

### Em prod: cuidados operacionais

- `CREATE INDEX` em InnoDB usa **online DDL** por padrão (sem bloqueio de
  leitura/escrita), mas IO sobe enquanto o índice é construído.
- Rode em janela de baixo tráfego. Tempo estimado: ~1 min por milhão de linhas.
- Tabelas que podem demorar: `call_processed`, `report_analytical_cc`,
  `report_analytical` (em ordem de volume típico).
- Tabelas com volume baixo (`events`, `unlocks`, `report_sla`,
  `report_synthetic*`): segundos.

### Histórico de alterações de índices

| Data | Arquivo | Mudança |
|---|---|---|
| 2026-05-22 | `04-indexes-ezcall.sql` | Criação. `idx_events_alias_start`, `idx_unlocks_date` |
| 2026-05-22 | `05-indexes-asteriskcdrdb.sql` | Criação. `idx_call_processed_calldate`, `idx_report_analytical_cc_calldate`, `idx_report_analytical_calldate`, `idx_report_synthetic_cc_agent_type`, `idx_report_synthetic_ext_type`, `idx_report_sla_queue_reference` |

Sempre que adicionar/alterar um índice, **registre aqui** e **atualize o
cabeçalho de histórico no arquivo `.sql` correspondente**.
