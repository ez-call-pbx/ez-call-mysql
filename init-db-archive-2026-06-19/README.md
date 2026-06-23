# init-db arquivado (2026-06-19)

Estes scripts criavam o SCHEMA (tabelas, índices, seeds, function/events/triggers) dos bancos
`ezcall` e `reports` no **primeiro boot** do container MySQL (via `/docker-entrypoint-initdb.d`).

A partir de 2026-06-19 esse schema passou a ser gerenciado por **migrations versionadas** dentro de
cada serviço dono (padronização — ver `docs/DATABASES.md §Migrations` e a memória
`project_migrations_standardization`):

| Script arquivado | Conteúdo | Agora vive em |
| --- | --- | --- |
| `00-init-db.sql.orig` | banco `reports` + tabelas + seed do watermark | `ez-call-report-generate/migrations/0001-reports-baseline.sql` |
| `01-init-db.sql` | banco `ezcall` + 17 tabelas + seeds | `ez-call-api/App/Migration/migrations/0001-ezcall-baseline.sql` |
| `02-init-db.sql` | function `LOGINSTATUS` + 3 events + 2 triggers (ezcall) | idem (mesma baseline da api) |
| `03-init-db.sql` | marcador legado (vazio; evento de purge já removido) | — (descartado) |
| `04-indexes-ezcall.sql` | 2 índices do `ezcall` | `ez-call-api/.../0001-ezcall-baseline.sql` |
| `05-indexes-asteriskcdrdb.sql` | 7 índices do `reports` (nome desatualizado: aponta para `reports`, não remoto) | `ez-call-report-generate/migrations/0001-reports-baseline.sql` |

O `init-db/00-init-db.sql` ATIVO agora só faz `CREATE DATABASE IF NOT EXISTS` dos bancos vazios.

**Mantidos só para referência histórica — NÃO são executados** (estão fora do diretório
`init-db/` que o Dockerfile copia para `/docker-entrypoint-initdb.d`). As baselines das migrations
foram verificadas ao vivo recriando um banco vazio idêntico a este schema.
