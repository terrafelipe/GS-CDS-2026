-- ============================================================
--  CHALLENGE GLOBAL 2026 - COGNITIVE DATA SCIENCE
--  AgriTech Smart Farm - dbsmartfarm
--  Autor: FIAP 1TIAPY | Prof. Dr. Fernando T. Fernandes
--  Modelo normalizado até 3FN
-- ============================================================

-- ------------------------------------------------------------
-- 1. CRIAÇÃO DO BANCO
-- ------------------------------------------------------------
DROP DATABASE IF EXISTS dbsmartfarm;
CREATE DATABASE dbsmartfarm
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE dbsmartfarm;

-- ------------------------------------------------------------
-- 2. MODELO CONCEITUAL / LÓGICO (3FN)
--
--  Dono (id_dono, nome, cpf, telefone)
--  Fazenda (id_fazenda, nome, localizacao, tamanho_ha, id_dono)
--  Sensor (id_sensor, identificador, modelo, status, nivel_bateria, id_fazenda)
--  Leitura (id_leitura, id_sensor, dt_medicao, temperatura, umidade, ph_solo, vento)
--
--  Relacionamentos:
--    Dono  1 ---< Fazenda  (um dono possui várias fazendas)
--    Fazenda 1 ---< Sensor  (uma fazenda possui vários sensores)
--    Sensor  1 ---< Leitura (um sensor realiza várias leituras)
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- 3. TABELAS
-- ------------------------------------------------------------

CREATE TABLE Dono (
    id_dono     INT          NOT NULL AUTO_INCREMENT,
    nome        VARCHAR(100) NOT NULL,
    cpf         CHAR(11)     NOT NULL UNIQUE,
    telefone    VARCHAR(20),
    CONSTRAINT pk_dono PRIMARY KEY (id_dono)
);

CREATE TABLE Fazenda (
    id_fazenda  INT            NOT NULL AUTO_INCREMENT,
    nome        VARCHAR(100)   NOT NULL,
    localizacao VARCHAR(150)   NOT NULL,
    tamanho_ha  DECIMAL(10,2)  NOT NULL,
    id_dono     INT            NOT NULL,
    CONSTRAINT pk_fazenda  PRIMARY KEY (id_fazenda),
    CONSTRAINT fk_faz_dono FOREIGN KEY (id_dono) REFERENCES Dono(id_dono)
);

CREATE TABLE Sensor (
    id_sensor      INT          NOT NULL AUTO_INCREMENT,
    identificador  VARCHAR(50)  NOT NULL UNIQUE,
    modelo         VARCHAR(80)  NOT NULL,
    status         ENUM('ativo','inativo') NOT NULL DEFAULT 'ativo',
    nivel_bateria  TINYINT      NOT NULL COMMENT 'Percentual 0-100',
    id_fazenda     INT          NOT NULL,
    CONSTRAINT pk_sensor      PRIMARY KEY (id_sensor),
    CONSTRAINT fk_sen_fazenda FOREIGN KEY (id_fazenda) REFERENCES Fazenda(id_fazenda)
);

CREATE TABLE Leitura (
    id_leitura   INT            NOT NULL AUTO_INCREMENT,
    id_sensor    INT            NOT NULL,
    dt_medicao   DATETIME       NOT NULL,
    temperatura  DECIMAL(5,2)   NOT NULL COMMENT 'Graus Celsius',
    umidade      DECIMAL(5,2)   NOT NULL COMMENT 'Percentual %',
    ph_solo      DECIMAL(4,2)   NOT NULL COMMENT 'pH do solo (0-14)',
    vento        DECIMAL(5,2)   NOT NULL COMMENT 'km/h',
    CONSTRAINT pk_leitura      PRIMARY KEY (id_leitura),
    CONSTRAINT fk_lei_sensor   FOREIGN KEY (id_sensor) REFERENCES Sensor(id_sensor)
);

-- ------------------------------------------------------------
-- 4. DADOS FICTÍCIOS
-- ------------------------------------------------------------

-- 4.1 Donos
INSERT INTO Dono (nome, cpf, telefone) VALUES
    ('Carlos Andrade',    '12345678901', '(11) 99001-1111'),
    ('Mariana Souza',     '23456789012', '(14) 99002-2222'),
    ('Roberto Lima',      '34567890123', '(17) 99003-3333'),
    ('Fernanda Costa',    '45678901234', '(19) 99004-4444'),
    ('Paulo Henrique',    '56789012345', '(18) 99005-5555');

-- 4.2 Fazendas (5 fazendas fictícias)
INSERT INTO Fazenda (nome, localizacao, tamanho_ha, id_dono) VALUES
    ('Fazenda Boa Safra',      'Ribeirão Preto - SP',  320.50, 1),
    ('Campo Verde',            'Uberlândia - MG',      510.00, 2),
    ('Sítio Amanhecer',        'Barretos - SP',        180.75, 3),
    ('Fazenda Terra Fértil',   'Sorriso - MT',         850.00, 4),
    ('Rancho Bela Vista',      'Presidente Prudente - SP', 240.30, 5);

-- 4.3 Sensores (10 sensores distribuídos nas 5 fazendas)
INSERT INTO Sensor (identificador, modelo, status, nivel_bateria, id_fazenda) VALUES
    ('SNS-001', 'Bosch BME280',      'ativo',   92, 1),
    ('SNS-002', 'Davis 6410',        'ativo',   78, 1),
    ('SNS-003', 'Sensirion SHT31',   'ativo',   85, 2),
    ('SNS-004', 'Texas CC2650',      'inativo', 15, 2),
    ('SNS-005', 'Bosch BME680',      'ativo',   60, 3),
    ('SNS-006', 'Davis 7911',        'ativo',   95, 3),
    ('SNS-007', 'Sensirion SHT40',   'ativo',   88, 4),
    ('SNS-008', 'Arduino MKR ENV',   'ativo',   74, 4),
    ('SNS-009', 'Bosch BME280',      'ativo',   53, 5),
    ('SNS-010', 'Raspberry Sense HAT','inativo', 8, 5);

-- 4.4 Leituras (3+ leituras por sensor = 30 registros)
INSERT INTO Leitura (id_sensor, dt_medicao, temperatura, umidade, ph_solo, vento) VALUES
-- SNS-001
(1,  '2026-06-01 08:00:00', 24.3, 68.5, 6.40,  8.2),
(1,  '2026-06-01 10:00:00', 27.1, 64.2, 6.35, 10.5),
(1,  '2026-06-01 14:00:00', 31.8, 55.0, 6.28, 14.3),
-- SNS-002
(2,  '2026-06-01 08:00:00', 23.9, 70.1, 6.55,  7.8),
(2,  '2026-06-01 11:00:00', 28.4, 62.3, 6.50, 11.2),
(2,  '2026-06-01 16:00:00', 30.0, 57.5, 6.42, 13.0),
-- SNS-003
(3,  '2026-06-01 09:00:00', 22.7, 75.0, 5.80,  5.5),
(3,  '2026-06-01 12:00:00', 26.5, 66.8, 5.75,  9.0),
(3,  '2026-06-01 15:00:00', 29.3, 60.2, 5.70, 12.4),
-- SNS-004
(4,  '2026-06-01 08:00:00', 21.5, 80.0, 6.10,  4.0),
(4,  '2026-06-01 10:00:00', 24.0, 76.5, 6.05,  6.3),
(4,  '2026-06-01 13:00:00', 27.2, 69.0, 6.00,  8.9),
-- SNS-005
(5,  '2026-06-01 08:00:00', 25.6, 63.4, 7.10,  9.5),
(5,  '2026-06-01 11:00:00', 29.8, 58.7, 7.05, 13.1),
(5,  '2026-06-01 17:00:00', 33.2, 50.1, 6.98, 16.8),
-- SNS-006
(6,  '2026-06-01 08:00:00', 26.0, 61.0, 6.70, 10.0),
(6,  '2026-06-01 12:00:00', 30.5, 54.5, 6.65, 14.7),
(6,  '2026-06-01 16:00:00', 32.1, 49.8, 6.60, 17.2),
-- SNS-007
(7,  '2026-06-01 08:00:00', 28.9, 55.2, 5.40, 11.5),
(7,  '2026-06-01 10:00:00', 31.4, 50.0, 5.35, 15.3),
(7,  '2026-06-01 14:00:00', 35.7, 43.6, 5.30, 19.0),
-- SNS-008
(8,  '2026-06-01 09:00:00', 27.3, 57.8, 7.40, 10.8),
(8,  '2026-06-01 13:00:00', 32.0, 48.3, 7.32, 16.4),
(8,  '2026-06-01 17:00:00', 34.5, 42.1, 7.25, 20.5),
-- SNS-009
(9,  '2026-06-01 08:00:00', 23.1, 72.4, 6.20,  6.7),
(9,  '2026-06-01 11:00:00', 26.8, 65.9, 6.15,  9.8),
(9,  '2026-06-01 15:00:00', 29.6, 59.3, 6.10, 12.9),
-- SNS-010
(10, '2026-06-01 08:00:00', 22.4, 74.6, 5.95,  5.9),
(10, '2026-06-01 12:00:00', 25.7, 67.3, 5.90,  8.5),
(10, '2026-06-01 16:00:00', 28.3, 61.0, 5.85, 11.7);

-- ------------------------------------------------------------
-- 5. CONSULTAS SIMPLES
-- ------------------------------------------------------------

-- 5.1 Quantidade total de sensores cadastrados
SELECT COUNT(*) AS total_sensores
FROM Sensor;

-- 5.2 Total de sensores por fazenda
SELECT
    f.nome          AS fazenda,
    COUNT(s.id_sensor) AS total_sensores
FROM Fazenda f
LEFT JOIN Sensor s ON s.id_fazenda = f.id_fazenda
GROUP BY f.id_fazenda, f.nome
ORDER BY total_sensores DESC;

-- 5.3 Valor médio de temperatura por fazenda
SELECT
    f.nome               AS fazenda,
    ROUND(AVG(l.temperatura), 2) AS media_temperatura_c
FROM Fazenda f
JOIN Sensor  s ON s.id_fazenda = f.id_fazenda
JOIN Leitura l ON l.id_sensor  = s.id_sensor
GROUP BY f.id_fazenda, f.nome
ORDER BY media_temperatura_c DESC;

-- ------------------------------------------------------------
-- 6. FUNÇÃO - Temperatura máxima por sensor em um determinado dia
-- ------------------------------------------------------------
DELIMITER $$

CREATE FUNCTION fn_temp_max_sensor_dia(
    p_id_sensor INT,
    p_data      DATE
)
RETURNS DECIMAL(5,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_temp_max DECIMAL(5,2);

    SELECT MAX(temperatura)
    INTO   v_temp_max
    FROM   Leitura
    WHERE  id_sensor   = p_id_sensor
      AND  DATE(dt_medicao) = p_data;

    RETURN IFNULL(v_temp_max, 0.00);
END$$

DELIMITER ;

-- Exemplo de uso:
-- SELECT fn_temp_max_sensor_dia(1, '2026-06-01') AS temp_max;

-- ------------------------------------------------------------
-- 7. PROCEDURE - Relatório de fazenda e seus sensores
-- ------------------------------------------------------------
DELIMITER $$

CREATE PROCEDURE sp_relatorio_fazenda(
    IN p_id_fazenda INT
)
BEGIN
    -- Cabeçalho: dados da fazenda
    SELECT
        f.id_fazenda,
        f.nome        AS fazenda,
        f.localizacao,
        f.tamanho_ha,
        d.nome        AS dono
    FROM Fazenda f
    JOIN Dono    d ON d.id_dono = f.id_dono
    WHERE f.id_fazenda = p_id_fazenda;

    -- Detalhe: sensores da fazenda
    SELECT
        s.id_sensor,
        s.identificador,
        s.modelo,
        s.status,
        s.nivel_bateria AS bateria_pct
    FROM Sensor s
    WHERE s.id_fazenda = p_id_fazenda
    ORDER BY s.id_sensor;
END$$

DELIMITER ;

-- Exemplo de uso:
-- CALL sp_relatorio_fazenda(1);

-- ============================================================
-- FIM DO SCRIPT
-- ============================================================
