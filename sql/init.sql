-- CS2职业电竞赛事管理系统 数据库初始化脚本
-- 字符集：utf8mb4
-- 说明：本脚本用于课程设计演示，初始化战队、选手和比赛数据。

CREATE DATABASE IF NOT EXISTS cs2_management DEFAULT CHARSET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cs2_management;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS `match_stats`;
DROP TABLE IF EXISTS `players`;
DROP TABLE IF EXISTS `teams`;
SET FOREIGN_KEY_CHECKS = 1;

-- =============================================
-- 1. 战队表
-- =============================================
CREATE TABLE `teams` (
  `team_id`    INT          NOT NULL AUTO_INCREMENT COMMENT '战队ID（主键）',
  `team_name`  VARCHAR(50)  NOT NULL                COMMENT '战队名称，如 Falcon',
  `region`     VARCHAR(30)  NOT NULL                COMMENT '所属赛区：欧洲/美洲/亚太/CIS',
  `world_rank` INT          DEFAULT NULL            COMMENT 'HLTV世界排名',
  `logo_url`   VARCHAR(255) DEFAULT NULL            COMMENT '战队Logo链接（可选）',
  `created_at` DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`team_id`),
  UNIQUE KEY `uk_team_name` (`team_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='职业战队表';

-- =============================================
-- 2. 选手表
-- =============================================
CREATE TABLE `players` (
  `player_id`       INT          NOT NULL AUTO_INCREMENT COMMENT '选手ID（主键）',
  `team_id`         INT          DEFAULT NULL            COMMENT '所属战队ID（外键，NULL表示自由人）',
  `nickname`        VARCHAR(50)  NOT NULL                COMMENT '游戏ID，如 NiKo',
  `real_name`       VARCHAR(80)  DEFAULT NULL            COMMENT '真实姓名',
  `nationality`     VARCHAR(30)  DEFAULT NULL            COMMENT '国籍，如 波斯尼亚',
  `role`            VARCHAR(20)  NOT NULL                COMMENT '队内位置：突破手/狙击手/指挥/辅助/二号位',
  `transfer_status` TINYINT      NOT NULL DEFAULT 1      COMMENT '转会状态：1现役 2挂牌 3自由人 4退役',
  `age`             INT          DEFAULT NULL            COMMENT '年龄',
  `created_at`      DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at`      DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`player_id`),
  KEY `idx_team_id` (`team_id`),
  CONSTRAINT `fk_player_team` FOREIGN KEY (`team_id`) REFERENCES `teams` (`team_id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='职业选手表';

-- =============================================
-- 3. 比赛数据统计表
-- =============================================
CREATE TABLE `match_stats` (
  `match_id`     INT           NOT NULL AUTO_INCREMENT COMMENT '记录ID（主键）',
  `team_a_id`    INT           NOT NULL                COMMENT '己方战队ID（外键）',
  `team_b_id`    INT           NOT NULL                COMMENT '对方战队ID（外键）',
  `player_id`    INT           NOT NULL                COMMENT '选手ID（外键）',
  `match_date`   DATE          NOT NULL                COMMENT '比赛日期',
  `tournament`   VARCHAR(100)  DEFAULT NULL            COMMENT '赛事名称',
  `map_name`     VARCHAR(30)   NOT NULL                COMMENT '地图名称',
  `kills`        INT           NOT NULL DEFAULT 0      COMMENT '击杀数',
  `deaths`       INT           NOT NULL DEFAULT 0      COMMENT '死亡数',
  `assists`      INT           NOT NULL DEFAULT 0      COMMENT '助攻数',
  `rating`       DECIMAL(4,2)  DEFAULT NULL            COMMENT 'HLTV Rating 2.0',
  `adr`          DECIMAL(6,2)  DEFAULT NULL            COMMENT '回合平均伤害',
  `headshot_pct` DECIMAL(5,2)  DEFAULT NULL            COMMENT '爆头率（百分比）',
  `created_at`   DATETIME      DEFAULT CURRENT_TIMESTAMP COMMENT '录入时间',
  PRIMARY KEY (`match_id`),
  KEY `idx_player_id`  (`player_id`),
  KEY `idx_team_a_id`  (`team_a_id`),
  KEY `idx_team_b_id`  (`team_b_id`),
  KEY `idx_match_date` (`match_date`),
  KEY `idx_map_name`   (`map_name`),
  CONSTRAINT `fk_stat_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`player_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_stat_team_a` FOREIGN KEY (`team_a_id`) REFERENCES `teams` (`team_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_stat_team_b` FOREIGN KEY (`team_b_id`) REFERENCES `teams` (`team_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='比赛数据统计表';

-- =============================================
-- 初始数据：战队
-- =============================================
INSERT INTO `teams` (`team_name`, `region`, `world_rank`) VALUES
('Falcon',          '欧洲',  1),
('Natus Vincere',   'CIS',   2),
('FaZe Clan',       '欧洲',  3),
('Team Vitality',   '欧洲',  4),
('G2 Esports',      '欧洲',  5),
('Team Liquid',     '美洲',  6),
('MOUZ',            '欧洲',  7),
('Spirit',          'CIS',   8),
('Astralis',        '欧洲',  9),
('Cloud9',          'CIS',  10);

-- =============================================
-- 初始数据：选手
-- =============================================
INSERT INTO `players` (`team_id`, `nickname`, `real_name`, `nationality`, `role`, `transfer_status`, `age`) VALUES
(1, 'NiKo',       'Nikola Kovac',          '波斯尼亚', '突破手', 1, 27),
(1, 'm0NESY',     'Ilya Osipov',           '俄罗斯',   '狙击手', 1, 19),
(1, 'HeavyGod',   'Ahmad Alhakim',         '叙利亚',   '辅助',   1, 22),
(1, 'nexa',       'Nemanja Isakovic',      '塞尔维亚', '指挥',   1, 29),
(1, 'frozen',     'Ladislav Kovacs',       '斯洛伐克', '二号位', 1, 23),
(2, 's1mple',     'Oleksandr Kostyliev',   '乌克兰',   '狙击手', 1, 27),
(2, 'b1t',        'Valentin Vakhovskiy',   '乌克兰',   '突破手', 1, 22),
(2, 'jL',         'Jimi Jarvinen',         '芬兰',     '指挥',   1, 21),
(2, 'iM',         'Danil Shelepov',        '俄罗斯',   '辅助',   1, 20),
(2, 'w0nderful',  'Konstantin Statiev',    '俄罗斯',   '二号位', 1, 22),
(3, 'karrigan',   'Finn Andersen',         '丹麦',     '指挥',   1, 34),
(3, 'rain',       'Havard Nygaard',        '挪威',     '突破手', 1, 31),
(3, 'ropz',       'Robin Kool',            '爱沙尼亚', '二号位', 1, 24),
(3, 'broky',      'Helvijs Saukants',      '拉脱维亚', '突破手', 1, 22),
(3, 'EliGE',      'Jonathan Jablonowski',  '美国',     '突破手', 1, 26),
(NULL, 'ZywOo',   'Mathieu Herbaut',       '法国',     '狙击手', 2, 23),
(NULL, 'device',  'Nicolai Reedtz',        '丹麦',     '狙击手', 3, 29);

-- =============================================
-- 初始数据：比赛数据
-- m0NESY + Mirage 共 5 条：
-- Rating 平均值：(1.87 + 1.91 + 1.83 + 1.88 + 1.89) / 5 = 1.87
-- ADR 平均值：(118.2 + 121.4 + 114.8 + 119.6 + 117.0) / 5 = 118.2
-- =============================================
INSERT INTO `match_stats` (`team_a_id`, `team_b_id`, `player_id`, `match_date`, `tournament`, `map_name`, `kills`, `deaths`, `assists`, `rating`, `adr`, `headshot_pct`) VALUES
-- NiKo
(1, 2, 1, '2024-03-15', 'ESL Pro League Season 19',   'Mirage',  28, 14, 5, 1.42,  98.3, 52.3),
(1, 2, 1, '2024-03-15', 'ESL Pro League Season 19',   'Dust2',   22, 18, 3, 1.15,  82.1, 48.7),
(1, 3, 1, '2024-04-02', 'IEM Katowice 2024',          'Mirage',  31, 12, 7, 1.68, 112.5, 61.2),
(1, 3, 1, '2024-04-02', 'IEM Katowice 2024',          'Inferno', 19, 16, 4, 1.08,  76.4, 44.8),

-- m0NESY：答辩核心演示数据
(1, 2, 2, '2024-03-15', 'ESL Pro League Season 19',   'Mirage',  33, 11, 2, 1.87, 118.2, 38.4),
(1, 3, 2, '2024-04-02', 'IEM Katowice 2024',          'Mirage',  34, 12, 3, 1.91, 121.4, 39.6),
(1, 4, 2, '2024-05-10', 'BLAST Premier Spring 2024',  'Mirage',  31, 13, 4, 1.83, 114.8, 41.2),
(1, 5, 2, '2024-06-01', 'IEM Cologne 2024',           'Mirage',  35, 10, 4, 1.88, 119.6, 44.1),
(1, 7, 2, '2024-06-12', 'Esports World Cup 2024',     'Mirage',  32, 12, 5, 1.89, 117.0, 40.5),
(1, 2, 2, '2024-03-15', 'ESL Pro League Season 19',   'Dust2',   27, 15, 1, 1.52,  95.8, 35.1),
(1, 4, 2, '2024-05-10', 'BLAST Premier Spring 2024',  'Ancient', 24, 17, 2, 1.28,  88.3, 33.7),

-- s1mple
(2, 1, 6, '2024-03-15', 'ESL Pro League Season 19',   'Mirage',  25, 19, 3, 1.22,  84.6, 31.5),
(2, 3, 6, '2024-04-20', 'ESL One Cologne 2024',       'Nuke',    30, 14, 5, 1.55, 102.3, 28.9),
(2, 3, 6, '2024-04-20', 'ESL One Cologne 2024',       'Dust2',   21, 20, 6, 1.01,  71.2, 25.4),

-- FaZe
(3, 2, 11, '2024-04-20', 'ESL One Cologne 2024',      'Nuke',    18, 22, 8, 0.94,  65.3, 38.7),
(3, 2, 13, '2024-04-20', 'ESL One Cologne 2024',      'Nuke',    26, 16, 4, 1.38,  91.5, 55.2),
(3, 1, 12, '2024-04-02', 'IEM Katowice 2024',         'Inferno', 20, 18, 6, 1.05,  73.8, 47.1);

