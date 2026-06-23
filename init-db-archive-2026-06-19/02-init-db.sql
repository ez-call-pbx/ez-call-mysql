USE ezcall;
SET NAMES utf8mb4;

-- Timezone EXPLÍCITO para a sessão que cria os EVENTS abaixo. Sem isto, o MySQL
-- grava `time_zone = SYSTEM` no evento e o âncora `STARTS '... 00:00:00'` é
-- interpretado no fuso do SO do container (UTC) → o clear diário dispararia às
-- 21:00 BRT em vez da meia-noite local. Ancorar em America/Sao_Paulo garante
-- que `clear_events_daily`/`clean_events_grouped` rodem à 00:00 horário local.
SET time_zone = 'America/Sao_Paulo';

-- ----------------------------
-- Function structure for LOGINSTATUS
-- ----------------------------
DROP FUNCTION IF EXISTS `LOGINSTATUS`;
delimiter ;;
CREATE FUNCTION `LOGINSTATUS`(PRAMAL VARCHAR(6))
 RETURNS int
BEGIN
    DECLARE RESULTADO INT;

		-- Verifica o campo auto_login na tabela agents (pode ligar sem logar no sistema)
    SELECT COUNT(*) INTO RESULTADO FROM agents WHERE extension = PRAMAL AND auto_login = TRUE;
    IF RESULTADO > 0 THEN
        RETURN 0; -- Retorna 0 imediatamente se login_active for falso
    END IF;

    -- Continua com as verificações existentes
    SELECT COUNT(*) INTO RESULTADO FROM events_open WHERE extension = PRAMAL AND status="ABERTO" AND alias="LOGIN";
    IF RESULTADO = 1 THEN
    BEGIN
        SELECT COUNT(*) INTO RESULTADO FROM events_open WHERE extension = PRAMAL AND status="ABERTO" AND alias="PAUSA";
        IF RESULTADO = 0 THEN RETURN 0; END IF;
        IF RESULTADO > 0 THEN RETURN 4; END IF;
    END;
    END IF;

    IF RESULTADO = 0 THEN RETURN 1; END IF;
    IF RESULTADO > 1 THEN RETURN 2; END IF;

    RETURN -1; -- Retorno padrão se nenhuma condição for atendida
END
;;
delimiter ;

-- ----------------------------
-- Event structure for clean_events_grouped
-- ----------------------------
DROP EVENT IF EXISTS `clean_events_grouped`;
delimiter ;;
CREATE EVENT `clean_events_grouped`
ON SCHEDULE
EVERY '1' DAY STARTS '2024-08-25 00:00:00'
ON COMPLETION PRESERVE
DO BEGIN
  DELETE FROM `events_grouped`;
END
;;
delimiter ;

-- ----------------------------
-- Event structure for clear_events_daily
-- ----------------------------
DROP EVENT IF EXISTS `clear_events_daily`;
delimiter ;;
CREATE EVENT `clear_events_daily`
ON SCHEDULE
EVERY '1' DAY STARTS '2024-08-25 00:00:00'
ON COMPLETION PRESERVE
DO BEGIN
    DELETE FROM events_daily;
END
;;
delimiter ;

-- ----------------------------
-- Event structure for record_events_grouped
-- ----------------------------
DROP EVENT IF EXISTS `record_events_grouped`;
delimiter ;;
CREATE EVENT `record_events_grouped`
ON SCHEDULE
EVERY '30' SECOND STARTS '2024-08-24 09:21:30'
DO BEGIN
  INSERT INTO `events_grouped` (`alias`, `type`, `total`, `created_at`)
  SELECT `alias`, `type`, COUNT(*) AS `total`, CURRENT_TIMESTAMP AS `created_at`
  FROM `events_open`
  GROUP BY `alias`, `type`;
END
;;
delimiter ;

-- ----------------------------
-- Triggers structure for table events
-- ----------------------------
DROP TRIGGER IF EXISTS `after_insert_events`;
delimiter ;;
CREATE TRIGGER `after_insert_events` AFTER INSERT ON `events` FOR EACH ROW BEGIN
  INSERT INTO events_daily (id, extension, agent_id, alias, type, pause_id, start, end, duration, status, channel_in, channel_out, others, validated, parent_id, project_id, time_in_call, created_at, updated_at, deleted_at)
    VALUES (NEW.id, NEW.extension, NEW.agent_id, NEW.alias, NEW.type, NEW.pause_id, NEW.start, NEW.end, NEW.duration, NEW.status, NEW.channel_in, NEW.channel_out, NEW.others, NEW.validated, NEW.parent_id, NEW.project_id, NEW.time_in_call, NEW.created_at, NEW.updated_at, NEW.deleted_at);

  IF NEW.`status` = 'ABERTO' THEN
    INSERT INTO `events_open` (`id`, `extension`, `agent_id`, `alias`, `type`, `pause_id`, `start`, `end`, `duration`, `status`, `channel_in`, `channel_out`, `others`, `validated`, `parent_id`, `project_id`, `time_in_call`, `created_at`, `updated_at`, `deleted_at`)
    VALUES (NEW.id, NEW.extension, NEW.agent_id, NEW.alias, NEW.type, NEW.pause_id, NEW.start, NEW.end, NEW.duration, NEW.status, NEW.channel_in, NEW.channel_out, NEW.others, NEW.validated, NEW.parent_id, NEW.project_id, NEW.time_in_call, NEW.created_at, NEW.updated_at, NEW.deleted_at);
  END IF;
END
;;
delimiter ;

-- ----------------------------
-- Triggers structure for table events
-- ----------------------------
DROP TRIGGER IF EXISTS `after_update_events`;
delimiter ;;
CREATE TRIGGER `after_update_events` AFTER UPDATE ON `events` FOR EACH ROW BEGIN
  UPDATE events_daily
    SET
        extension = NEW.extension,
        agent_id = NEW.agent_id,
        alias = NEW.alias,
        type = NEW.type,
        pause_id = NEW.pause_id,
        start = NEW.start,
        end = NEW.end,
        duration = NEW.duration,
        status = NEW.status,
        channel_in = NEW.channel_in,
        channel_out = NEW.channel_out,
        others = NEW.others,
        validated = NEW.validated,
        parent_id = NEW.parent_id,
        project_id = NEW.project_id,
        time_in_call = NEW.time_in_call,
        created_at = NEW.created_at,
        updated_at = NEW.updated_at,
        deleted_at = NEW.deleted_at
    WHERE id = NEW.id;
  IF NEW.`status` = 'FECHADO' THEN
    DELETE FROM `events_open` WHERE `id` = NEW.`id`;
  END IF;
END
;;
delimiter ;
