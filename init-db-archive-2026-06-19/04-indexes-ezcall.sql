-- ============================================================================
-- 04-indexes-ezcall.sql
-- Índices de performance para o database `ezcall`.
-- ----------------------------------------------------------------------------
-- IDEMPOTENTE: cada índice é precedido por uma checagem em
-- INFORMATION_SCHEMA.STATISTICS e só é criado se ainda não existir.
-- Pode rodar múltiplas vezes sem erro.
--
-- Por que não usar `CREATE INDEX IF NOT EXISTS`?
--   MySQL 8.x NÃO suporta essa sintaxe (só MariaDB e PostgreSQL).
--   O padrão abaixo é o equivalente portátil para MySQL.
--
-- Quando rodar:
--   - Boot novo: roda automaticamente via /docker-entrypoint-initdb.d.
--   - Boot existente (volume já criado): rodar manualmente:
--       docker exec -i ez-call-mysql mysql -uroot -p$MYSQL_ROOT_PASSWORD \
--         < ez-call-mysql/init-db/04-indexes-ezcall.sql
--
-- Histórico:
--   - 2026-05-22 — Criação. Suporte à Fase B-3 do BACKEND_ALIGNMENT
--     (índices para reports paginados com sort dinâmico). Decorrente da
--     Fase B-2 que expôs filesort em ordenações de ReportPauseController e
--     ReportUnlockController.
-- ============================================================================

USE ezcall;
SET NAMES utf8mb4;

-- ----------------------------------------------------------------------------
-- idx_events_alias_start
-- Usado por ReportPauseController::index (WHERE alias='PAUSA' + ORDER BY start).
-- Composto: alias primeiro (cardinalidade baixa ~2: LOGIN/PAUSA),
-- start depois (cardinalidade alta). Cobre WHERE+ORDER BY sem filesort.
-- ----------------------------------------------------------------------------
SET @idx_exists := (
  SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
  WHERE TABLE_SCHEMA = 'ezcall'
    AND TABLE_NAME   = 'events'
    AND INDEX_NAME   = 'idx_events_alias_start'
);
SET @sql := IF(@idx_exists = 0,
  'CREATE INDEX idx_events_alias_start ON events (alias, start)',
  'SELECT "idx_events_alias_start already exists" AS info'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ----------------------------------------------------------------------------
-- idx_unlocks_date
-- Usado por ReportUnlockController::index (WHERE date BETWEEN + ORDER BY date).
-- ----------------------------------------------------------------------------
SET @idx_exists := (
  SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
  WHERE TABLE_SCHEMA = 'ezcall'
    AND TABLE_NAME   = 'unlocks'
    AND INDEX_NAME   = 'idx_unlocks_date'
);
SET @sql := IF(@idx_exists = 0,
  'CREATE INDEX idx_unlocks_date ON unlocks (date)',
  'SELECT "idx_unlocks_date already exists" AS info'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
