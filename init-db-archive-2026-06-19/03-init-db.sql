-- 03-init-db.sql
-- (sem evento) O evento `purge_old_logs` foi REMOVIDO daqui (2026-06-08): apagava
-- cdr_logs/cdr_recents, que NÃO existem no banco local `reports`
-- (este container só tem call_processed + report_*). O purge real do CDR vive no schema do
-- servidor Asterisk REMOTO (ez-call-api/App/Config/Schemas/install/asteriskcdrdb.sql).
-- call_processed/report_* são purgados por processo operacional manual, não por evento.
USE reports;
SET NAMES utf8mb4;
