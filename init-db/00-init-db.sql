-- ============================================================================
-- 00-init-db.sql — BOOTSTRAP MÍNIMO (só cria os bancos VAZIOS)
-- ----------------------------------------------------------------------------
-- Desde 2026-06-19 o SCHEMA (tabelas, índices, seeds, function/events/triggers) NÃO
-- mora mais aqui — cada serviço é dono do seu schema e o gerencia via MIGRATIONS
-- versionadas, aplicadas no boot e re-executáveis na manutenção:
--
--   banco `ezcall`  → ez-call-api            (App/Migration/migrations/*.sql; `php index.php db:migrate`)
--   banco `reports` → ez-call-report-generate (migrations/*.sql; `npm run migrate`)
--   banco `dialer`  → ez-call-dialer          (migrations/*.sql; Umzug no boot)
--
-- Este arquivo só GARANTE QUE OS BANCOS EXISTEM (vazios) antes de qualquer serviço subir,
-- eliminando corrida de boot para CONSUMIDORES cross-banco (ex.: a api lê `reports`). Os
-- serviços donos também fazem `ensureDatabase` no boot (report-generate/dialer) — isto aqui
-- é cinto-e-suspensório, idempotente (CREATE DATABASE IF NOT EXISTS).
--
-- IMPORTANTE: o init-db do MySQL só roda no PRIMEIRO boot (datadir vazio). Em bases já
-- existentes, este arquivo nunca re-executa — quem evolui o schema são as migrations.
--
-- O conteúdo antigo (tabelas/seeds/rotinas/índices) foi ARQUIVADO em
-- ../init-db-archive-2026-06-19/ para referência (não é mais executado). Fonte de verdade
-- agora = as migrations de cada serviço. Ver docs/DATABASES.md §Migrations.
-- `dialer` NÃO é criado aqui (é 100% do ez-call-dialer, como sempre foi).
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `ezcall`  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS `reports` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
