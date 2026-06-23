CREATE DATABASE IF NOT EXISTS `ezcall` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE ezcall;

SET FOREIGN_KEY_CHECKS = 0;

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";

SET time_zone = "+00:00";

SET NAMES utf8mb4;

-- ----------------------------
-- Table structure for agents
-- ----------------------------
CREATE TABLE IF NOT EXISTS `agents` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `active` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `observation` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `profile` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `extension` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `project_id` int DEFAULT NULL,
  `shift` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hiring_date` date DEFAULT NULL,
  `termination_date` date DEFAULT NULL,
  `entry_time` time DEFAULT NULL,
  `break1_time` time DEFAULT NULL,
  `lunch_time` time DEFAULT NULL,
  `break2_time` time DEFAULT NULL,
  `exit_time` time DEFAULT NULL,
  `overtime_start` time DEFAULT NULL,
  `overtime_end` time DEFAULT NULL,
  `agent_login` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `agent_password` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `auto_login` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '0',
  `login_hour_active` char(1) COLLATE utf8mb4_unicode_ci DEFAULT '0',
  `login_lock_active` char(1) COLLATE utf8mb4_unicode_ci DEFAULT '0',
  `phone1` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone2` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `custom_fields` text COLLATE utf8mb4_unicode_ci,
  `account_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `context` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hash` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_project_id` (`project_id`),
  CONSTRAINT `fk_agents_project` FOREIGN KEY (`project_id`) REFERENCES `projects` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ----------------------------
-- Table structure for department_user
-- ----------------------------
CREATE TABLE IF NOT EXISTS `department_user` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `department_id` int NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_unique_user_department` (`user_id`,`department_id`),
  KEY `fk_user_id` (`user_id`),
  KEY `fk_department_id` (`department_id`),
  CONSTRAINT `fk_department_user_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_department_user_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ----------------------------
-- Table structure for departments
-- ----------------------------
CREATE TABLE IF NOT EXISTS `departments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `active` char(1) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of departments
-- ----------------------------
BEGIN;
INSERT INTO `departments` (`id`, `name`, `active`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'Financeiro', '1', '2024-08-22 15:43:07', '2024-08-27 17:41:24', NULL);
INSERT INTO `departments` (`id`, `name`, `active`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'Comercial', '1', '2024-08-22 15:43:17', '2024-08-27 17:41:32', NULL);
INSERT INTO `departments` (`id`, `name`, `active`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'Diretoria', '1', '2024-08-22 17:36:55', '2024-08-22 17:36:55', NULL);
COMMIT;

-- ----------------------------
-- Table structure for events
-- ----------------------------
CREATE TABLE IF NOT EXISTS `events` (
  `id` int NOT NULL AUTO_INCREMENT,
  `agent_id` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pause_id` int DEFAULT NULL,
  `project_id` int DEFAULT NULL,
  `parent_id` int DEFAULT NULL,
  `extension` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `alias` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `start` datetime DEFAULT NULL,
  `end` datetime DEFAULT NULL,
  `duration` int DEFAULT NULL,
  `status` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `channel_in` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `channel_out` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `others` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `validated` char(1) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `time_in_call` int DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_pause_id` (`pause_id`),
  KEY `fk_project_id` (`project_id`),
  CONSTRAINT `fk_events_pause` FOREIGN KEY (`pause_id`) REFERENCES `pauses` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_events_project` FOREIGN KEY (`project_id`) REFERENCES `projects` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ----------------------------
-- Table structure for events_daily
-- ----------------------------
CREATE TABLE IF NOT EXISTS `events_daily` (
  `id` int NOT NULL AUTO_INCREMENT,
  `extension` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `agent_id` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `alias` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pause_id` int DEFAULT NULL,
  `start` datetime DEFAULT NULL,
  `end` datetime DEFAULT NULL,
  `duration` int DEFAULT NULL,
  `status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `channel_in` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `channel_out` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `others` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `validated` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `parent_id` int DEFAULT NULL,
  `project_id` int DEFAULT NULL,
  `time_in_call` int DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_pause_id` (`pause_id`),
  KEY `fk_project_id` (`project_id`),
  CONSTRAINT `events_daily_ibfk_1` FOREIGN KEY (`pause_id`) REFERENCES `pauses` (`id`) ON DELETE SET NULL,
  CONSTRAINT `events_daily_ibfk_2` FOREIGN KEY (`project_id`) REFERENCES `projects` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for events_grouped
-- ----------------------------
CREATE TABLE IF NOT EXISTS `events_grouped` (
  `id` int NOT NULL AUTO_INCREMENT,
  `alias` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `total` int NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for events_open
-- ----------------------------
CREATE TABLE IF NOT EXISTS `events_open` (
  `id` int NOT NULL AUTO_INCREMENT,
  `extension` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `agent_id` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `alias` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pause_id` int DEFAULT NULL,
  `start` datetime DEFAULT NULL,
  `end` datetime DEFAULT NULL,
  `duration` int DEFAULT NULL,
  `status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `channel_in` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `channel_out` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `others` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `validated` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `parent_id` int DEFAULT NULL,
  `project_id` int DEFAULT NULL,
  `time_in_call` int DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_pause_id` (`pause_id`),
  KEY `fk_project_id` (`project_id`),
  CONSTRAINT `events_open_ibfk_1` FOREIGN KEY (`pause_id`) REFERENCES `pauses` (`id`) ON DELETE SET NULL,
  CONSTRAINT `events_open_ibfk_2` FOREIGN KEY (`project_id`) REFERENCES `projects` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for extensions
-- ----------------------------
CREATE TABLE IF NOT EXISTS `extensions` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `extension` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `department_id` int DEFAULT NULL,
  `phone1` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone2` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `skype` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `context` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `account_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_department_id` (`department_id`),
  CONSTRAINT `fk_extension_department_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ----------------------------
-- Table structure for pause_project
-- ----------------------------
CREATE TABLE IF NOT EXISTS `pause_project` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `pause_id` int NOT NULL,
  `project_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `pause_id` (`pause_id`),
  KEY `project_id` (`project_id`),
  CONSTRAINT `pause_project_ibfk_1` FOREIGN KEY (`pause_id`) REFERENCES `pauses` (`id`) ON DELETE CASCADE,
  CONSTRAINT `pause_project_ibfk_2` FOREIGN KEY (`project_id`) REFERENCES `projects` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for pauses
-- ----------------------------
CREATE TABLE IF NOT EXISTS `pauses` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `limit` int DEFAULT NULL,
  `tolerance` int DEFAULT NULL,
  `active` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `isLogin` char(1) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of pauses
-- ----------------------------
BEGIN;
INSERT INTO `pauses` (`id`, `name`, `description`, `type`, `limit`, `tolerance`, `active`, `isLogin`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'LOGIN', 'Login (Nome sugestivo)', 'PRODUTIVO', 600, 60, '1', '1', '2024-08-23 09:36:46', '2024-08-23 09:43:22', NULL);
INSERT INTO `pauses` (`id`, `name`, `description`, `type`, `limit`, `tolerance`, `active`, `isLogin`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'Café da Manhã', 'Café da Manhã', 'IMPRODUTIVO', 600, 60, '1', NULL, '2024-08-23 11:23:34', '2024-08-27 10:14:40', NULL);
INSERT INTO `pauses` (`id`, `name`, `description`, `type`, `limit`, `tolerance`, `active`, `isLogin`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'Café da Tarde', 'Café da Tarde', 'IMPRODUTIVO', 900, 60, '1', NULL, '2024-08-23 15:07:11', '2024-08-27 17:59:45', NULL);
INSERT INTO `pauses` (`id`, `name`, `description`, `type`, `limit`, `tolerance`, `active`, `isLogin`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'Almoço', 'Almoço', 'IMPRODUTIVO', 3600, 600, '1', NULL, '2024-08-23 15:10:50', '2024-08-23 15:10:50', NULL);
COMMIT;

-- ----------------------------
-- Table structure for phone_list
-- ----------------------------
CREATE TABLE IF NOT EXISTS `phone_list` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `extension` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ----------------------------
-- Table structure for project_user
-- ----------------------------
CREATE TABLE IF NOT EXISTS `project_user` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `project_id` int NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_unique_user_project` (`user_id`,`project_id`),
  KEY `fk_user_id` (`user_id`),
  KEY `fk_project_id` (`project_id`),
  CONSTRAINT `fk_project_user_project` FOREIGN KEY (`project_id`) REFERENCES `projects` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_project_user_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ----------------------------
-- Table structure for projects
-- ----------------------------
CREATE TABLE IF NOT EXISTS `projects` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `active` char(1) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of projects
-- ----------------------------
BEGIN;
INSERT INTO `projects` (`id`, `name`, `active`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'Suporte', '1', '2024-08-22 10:39:29', '2024-08-22 10:39:31', NULL);
INSERT INTO `projects` (`id`, `name`, `active`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'Cobrança', '1', '2024-08-22 16:13:02', '2024-08-22 16:13:02', NULL);
COMMIT;

-- ----------------------------
-- Records of pause_project (vínculo pausa <-> projeto)
-- Disponibiliza todas as pausas SELECIONÁVEIS para todos os projetos criados
-- acima. A pausa LOGIN (isLogin = '1') é de sistema e fica de fora — o painel
-- do operador (AgentPanelController::pauseList) já a filtra em runtime, então
-- vinculá-la seria uma linha morta. CROSS JOIN em vez de IDs fixos: resiliente
-- a novas pausas/projetos no seed sem precisar reescrever IDs.
-- ----------------------------
BEGIN;
INSERT INTO `pause_project` (`pause_id`, `project_id`)
SELECT `pauses`.`id`, `projects`.`id`
FROM `pauses`
CROSS JOIN `projects`
WHERE `pauses`.`isLogin` IS NULL OR `pauses`.`isLogin` <> '1';
COMMIT;

-- ----------------------------
-- Table structure for roles
-- ----------------------------
CREATE TABLE IF NOT EXISTS `roles` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `alias` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `active` char(1) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of roles
-- ----------------------------
BEGIN;
INSERT INTO `roles` (`id`, `name`, `alias`, `active`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'Administrador', 'ADMIN', '1', '2024-08-22 10:09:24', '2024-08-22 10:09:27', NULL);
INSERT INTO `roles` (`id`, `name`, `alias`, `active`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'Gerente', 'MANAGER', '1', '2024-08-22 10:09:24', '2024-08-22 10:09:27', NULL);
INSERT INTO `roles` (`id`, `name`, `alias`, `active`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'Coordenador', 'COORDINATOR', '1', '2024-08-22 10:09:24', '2024-08-22 10:09:27', NULL);
COMMIT;

-- ----------------------------
-- Table structure for settings
-- ----------------------------
CREATE TABLE IF NOT EXISTS `settings` (
  `id` int NOT NULL AUTO_INCREMENT,
  `prefix` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `required` varchar(1) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `max_length` int NOT NULL,
  `position` int NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of settings
-- ----------------------------
BEGIN;
-- NOTA: textos sem acento por enquanto. A conexão `default` em Bootstrap.php
-- usa charset=utf8 (utf8mb3), o que double-encoda multi-byte UTF-8 ao
-- entregar via JSON. Quando o charset for migrado para utf8mb4 globalmente
-- (com migração das tabelas legadas Latin-1), restaurar acentos aqui.

-- Modulos do sistema (feature flags) -- controlam quais areas aparecem na sidebar.
INSERT INTO `settings` (`id`, `prefix`, `name`, `content`, `title`, `type`, `required`, `description`, `max_length`, `position`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'module', 'callcenter', 'true', 'Call Center', 'Boolean', '1', 'Habilita o modulo de Call Center (agentes, projetos, pausas).', -1, 0, '2024-08-22 10:30:51', '2024-08-22 10:30:54', NULL);
INSERT INTO `settings` (`id`, `prefix`, `name`, `content`, `title`, `type`, `required`, `description`, `max_length`, `position`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'module', 'pbx', 'true', 'PBX', 'Boolean', '1', 'Habilita o modulo de PBX (ramais, departamentos).', -1, 1, '2024-08-22 10:30:56', '2024-08-22 10:30:59', NULL);
INSERT INTO `settings` (`id`, `prefix`, `name`, `content`, `title`, `type`, `required`, `description`, `max_length`, `position`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'module', 'dialer', 'true', 'Discador', 'Boolean', '1', 'Habilita o modulo de Discador (campanhas, mailing, tabulacao).', -1, 2, '2024-08-22 10:31:02', '2024-08-22 10:31:04', NULL);

-- Configuracoes gerais da plataforma.
INSERT INTO `settings` (`id`, `prefix`, `name`, `content`, `title`, `type`, `required`, `description`, `max_length`, `position`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'general', 'app_name', 'EzCall', 'Nome da plataforma', 'String', '1', 'Nome exibido no cabecalho e em e-mails enviados ao usuario.', 50, 0, NOW(), NOW(), NULL);
INSERT INTO `settings` (`id`, `prefix`, `name`, `content`, `title`, `type`, `required`, `description`, `max_length`, `position`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'general', 'timezone', 'America/Sao_Paulo', 'Fuso horario padrao', 'String', '1', 'Identificador IANA usado para exibir datas e horarios (ex.: America/Sao_Paulo).', 50, 1, NOW(), NOW(), NULL);
INSERT INTO `settings` (`id`, `prefix`, `name`, `content`, `title`, `type`, `required`, `description`, `max_length`, `position`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'general', 'support_email', 'suporte@ezsoft.com.br', 'E-mail de suporte', 'String', '0', 'Endereco exibido para o usuario em telas de erro e ajuda.', 100, 2, NOW(), NOW(), NULL);

-- Defaults operacionais (numeros).
INSERT INTO `settings` (`id`, `prefix`, `name`, `content`, `title`, `type`, `required`, `description`, `max_length`, `position`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'pause', 'default_tolerance_minutes', '5', 'Tolerancia padrao de pausa (min)', 'Number', '1', 'Tolerancia sugerida ao criar uma nova pausa, em minutos.', -1, 0, NOW(), NOW(), NULL);
INSERT INTO `settings` (`id`, `prefix`, `name`, `content`, `title`, `type`, `required`, `description`, `max_length`, `position`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'pause', 'default_limit_minutes', '15', 'Limite padrao de pausa (min)', 'Number', '1', 'Limite sugerido ao criar uma nova pausa, em minutos.', -1, 1, NOW(), NOW(), NULL);
-- Discador (config tecnica global; trunk_prefix/did sairam do modal da campanha URA).
INSERT INTO `settings` (`id`, `prefix`, `name`, `content`, `title`, `type`, `required`, `description`, `max_length`, `position`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'dialer', 'trunk_prefix', '', 'Prefixo do tronco (operadora)', 'String', '1', 'Prefixo discado no tronco antes do numero (operadora). Obrigatorio para campanhas URA: sem ele a URA nao disca.', 40, 0, NOW(), NOW(), NULL);
INSERT INTO `settings` (`id`, `prefix`, `name`, `content`, `title`, `type`, `required`, `description`, `max_length`, `position`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'dialer', 'did', '', 'DID de saida padrao', 'String', '0', 'DID carimbado nas chamadas de URA (paridade de relatorio com entrada). Opcional.', 40, 1, NOW(), NOW(), NULL);
INSERT INTO `settings` (`id`, `prefix`, `name`, `content`, `title`, `type`, `required`, `description`, `max_length`, `position`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'dialer', 'ura_min_answer_seconds', '2', 'Tempo minimo de atendimento da URA (s)', 'Number', '1', 'Atendimentos de URA mais curtos que isto sao tratados como answer falso da operadora (nao contam como contato; o lead volta a ser discavel). 0 desliga.', 4, 2, NOW(), NOW(), NULL);
COMMIT;

-- ----------------------------
-- Table structure for unlocks
-- ----------------------------
CREATE TABLE IF NOT EXISTS `unlocks` (
  `id` int NOT NULL AUTO_INCREMENT,
  `agent_id` int DEFAULT NULL,
  `supervisor_id` int DEFAULT NULL,
  `date` datetime DEFAULT NULL,
  `reason` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pause_id` int DEFAULT NULL,
  `event_id` int DEFAULT NULL,
  `pause_start` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_agent_id` (`agent_id`),
  KEY `fk_supervisor_id` (`supervisor_id`),
  KEY `fk_pause_id` (`pause_id`),
  KEY `fk_event_id` (`event_id`),
  CONSTRAINT `fk_unlocks_agent` FOREIGN KEY (`agent_id`) REFERENCES `agents` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_unlocks_event` FOREIGN KEY (`event_id`) REFERENCES `events` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_unlocks_pause` FOREIGN KEY (`pause_id`) REFERENCES `pauses` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_unlocks_supervisor` FOREIGN KEY (`supervisor_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for users
-- ----------------------------
CREATE TABLE IF NOT EXISTS `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `role_id` int DEFAULT NULL,
  `active` char(1) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_role_id` (`role_id`),
  CONSTRAINT `fk_users_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of users
-- ----------------------------
-- Senha do admin: 'admin' (bcrypt). Login limpo via App\Util\Password.
-- O hash pode ser regerado com:
--   php -r "echo password_hash('admin', PASSWORD_BCRYPT) . PHP_EOL;"
BEGIN;
INSERT INTO `users` (`id`, `username`, `name`, `email`, `password`, `role_id`, `active`, `created_at`, `updated_at`, `deleted_at`) VALUES (NULL, 'admin', 'Administrador', 'carlos@ezsoft.com.br', '$2y$10$vxETnJnjNNp0vFEPTLtV3.h5QqgY3fSXr/UZu.lBpysoE8/NKm9EO', 1, '1', '2024-08-22 10:08:52', '2024-08-22 18:06:39', NULL);
COMMIT;

SET FOREIGN_KEY_CHECKS = 1;
