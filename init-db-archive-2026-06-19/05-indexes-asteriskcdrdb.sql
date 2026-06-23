-- ============================================================================
-- 05-indexes-reports.sql
-- Índices de performance para o database `reports`.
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
--         < ez-call-mysql/init-db/05-indexes-reports.sql
--
-- ATENÇÃO em prod:
--   Tabelas como `call_processed`, `report_analytical_cc` etc. podem ter
--   milhões de linhas. `CREATE INDEX` em InnoDB usa online DDL por padrão
--   (sem bloqueio leitura/escrita), mas IO sobe enquanto o índice é construído.
--   Rode em janela de baixo tráfego. Tempo estimado: ~1 min por milhão de linhas.
--
-- Histórico:
--   - 2026-05-22 — Criação. Suporte à Fase B-3 do BACKEND_ALIGNMENT.
--     Cobre os 8 callsites de reports da Fase B-2 (ReportController,
--     ReportCallProcessedController, ReportCallCenterController,
--     ReportPbxController, ReportQueueController).
-- ============================================================================

USE reports;
SET NAMES utf8mb4;

-- ----------------------------------------------------------------------------
-- idx_call_processed_calldate
-- Usado por ReportCallProcessedController::getCallProcessed
-- (WHERE calldate range + ORDER BY calldate).
-- IMPORTANTE: só será usado se o WHERE for sargable
-- (calldate >= x AND calldate < y, não DATE(calldate) BETWEEN).
-- A reescrita correspondente é feita na Fase B-3 do código PHP.
-- ----------------------------------------------------------------------------
SET @idx_exists := (
  SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
  WHERE TABLE_SCHEMA = 'reports'
    AND TABLE_NAME   = 'call_processed'
    AND INDEX_NAME   = 'idx_call_processed_calldate'
);
SET @sql := IF(@idx_exists = 0,
  'CREATE INDEX idx_call_processed_calldate ON call_processed (calldate)',
  'SELECT "idx_call_processed_calldate already exists" AS info'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ----------------------------------------------------------------------------
-- idx_report_analytical_cc_calldate
-- Usado por ReportCallCenterController::analytic
-- (WHERE calldate range + ORDER BY calldate, padrão atual).
-- ----------------------------------------------------------------------------
SET @idx_exists := (
  SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
  WHERE TABLE_SCHEMA = 'reports'
    AND TABLE_NAME   = 'report_analytical_cc'
    AND INDEX_NAME   = 'idx_report_analytical_cc_calldate'
);
SET @sql := IF(@idx_exists = 0,
  'CREATE INDEX idx_report_analytical_cc_calldate ON report_analytical_cc (calldate)',
  'SELECT "idx_report_analytical_cc_calldate already exists" AS info'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ----------------------------------------------------------------------------
-- idx_report_analytical_calldate
-- Usado por ReportPbxController::analytic
-- (WHERE calldate range + ORDER BY calldate, padrão atual).
-- ----------------------------------------------------------------------------
SET @idx_exists := (
  SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
  WHERE TABLE_SCHEMA = 'reports'
    AND TABLE_NAME   = 'report_analytical'
    AND INDEX_NAME   = 'idx_report_analytical_calldate'
);
SET @sql := IF(@idx_exists = 0,
  'CREATE INDEX idx_report_analytical_calldate ON report_analytical (calldate)',
  'SELECT "idx_report_analytical_calldate already exists" AS info'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ----------------------------------------------------------------------------
-- idx_report_synthetic_cc_agent_type
-- Usado por ReportCallCenterController::synthetic
-- (GROUP BY agent_id, type + ORDER BY agent_id DESC, CASE..., calldate, type).
-- Composto cobre GROUP BY e elimina "Using temporary" do EXPLAIN.
-- ----------------------------------------------------------------------------
SET @idx_exists := (
  SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
  WHERE TABLE_SCHEMA = 'reports'
    AND TABLE_NAME   = 'report_synthetic_cc'
    AND INDEX_NAME   = 'idx_report_synthetic_cc_agent_type'
);
SET @sql := IF(@idx_exists = 0,
  'CREATE INDEX idx_report_synthetic_cc_agent_type ON report_synthetic_cc (agent_id, type)',
  'SELECT "idx_report_synthetic_cc_agent_type already exists" AS info'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ----------------------------------------------------------------------------
-- idx_report_synthetic_ext_type
-- Usado por ReportPbxController::synthetic
-- (GROUP BY extension, type, ext.email + ORDER BY extension DESC, CASE..., calldate, type).
-- ----------------------------------------------------------------------------
SET @idx_exists := (
  SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
  WHERE TABLE_SCHEMA = 'reports'
    AND TABLE_NAME   = 'report_synthetic'
    AND INDEX_NAME   = 'idx_report_synthetic_ext_type'
);
SET @sql := IF(@idx_exists = 0,
  'CREATE INDEX idx_report_synthetic_ext_type ON report_synthetic (extension, type)',
  'SELECT "idx_report_synthetic_ext_type already exists" AS info'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ----------------------------------------------------------------------------
-- idx_report_sla_queue_reference
-- Usado por ReportQueueController::sla
-- (WHERE reference BETWEEN + GROUP BY queue_id + ORDER BY queue_id).
-- Tabela pequena na maioria dos casos (1 linha por fila/dia); ganho marginal
-- mas mantém consistência com o padrão dos outros reports.
-- ----------------------------------------------------------------------------
SET @idx_exists := (
  SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
  WHERE TABLE_SCHEMA = 'reports'
    AND TABLE_NAME   = 'report_sla'
    AND INDEX_NAME   = 'idx_report_sla_queue_reference'
);
SET @sql := IF(@idx_exists = 0,
  'CREATE INDEX idx_report_sla_queue_reference ON report_sla (queue_id, reference)',
  'SELECT "idx_report_sla_queue_reference already exists" AS info'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ----------------------------------------------------------------------------
-- idx_call_processed_linkedid_calldate
-- Tick near-real-time (2026-06-07): o DELETE por chamada do tick é
-- `WHERE linkedid IN (...) AND calldate >= :today` — precisa de índice em linkedid.
-- Ver ez-call-report-generate/docs/superpowers/specs/2026-06-06-call-processed-near-real-time-design.md
-- ----------------------------------------------------------------------------
SET @idx_exists := (
  SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
  WHERE TABLE_SCHEMA = 'reports'
    AND TABLE_NAME   = 'call_processed'
    AND INDEX_NAME   = 'idx_call_processed_linkedid_calldate'
);
SET @sql := IF(@idx_exists = 0,
  'CREATE INDEX idx_call_processed_linkedid_calldate ON call_processed (linkedid, calldate)',
  'SELECT "idx_call_processed_linkedid_calldate already exists" AS info'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
