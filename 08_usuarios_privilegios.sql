-- Script 08: Seguridad y control de acceso (TecnoGestion)

USE SupremeDatabase;

-- ==========================================
-- 1. CREACION DE USUARIOS
-- ==========================================

CREATE USER IF NOT EXISTS 'operador'@'localhost'
IDENTIFIED BY 'contraseña';

CREATE USER IF NOT EXISTS 'consulta'@'localhost'
IDENTIFIED BY 'contraseña';

-- ==========================================
-- 2. PRIVILEGIOS DEL USUARIO OPERADOR
-- ==========================================

-- Permisos de consulta, insercion y ejecucion de procedimientos
GRANT SELECT, INSERT, EXECUTE
ON SupremeDatabase.*
TO 'operador'@'localhost';

-- ==========================================
-- 3. PRIVILEGIOS DEL USUARIO DE CONSULTA
-- ==========================================

-- Consulta del desempeño de los tecnicos
GRANT SELECT
ON SupremeDatabase.v_desempeno_tecnicos
TO 'consulta'@'localhost';

-- Consulta del estado financiero de facturas
GRANT SELECT
ON SupremeDatabase.v_estado_cuenta_facturas
TO 'consulta'@'localhost';

-- Consulta del historial de mantenimiento
GRANT SELECT
ON SupremeDatabase.v_historial_mantenimiento
TO 'consulta'@'localhost';

-- Consulta de existencias de refacciones
GRANT SELECT
ON SupremeDatabase.v_existencias_refacciones
TO 'consulta'@'localhost';

-- Consulta de costos de mantenimiento
GRANT SELECT
ON SupremeDatabase.v_costos_mantenimiento
TO 'consulta'@'localhost';

-- ==========================================
-- 4. VERIFICACION DE PRIVILEGIOS
-- ==========================================

SHOW GRANTS FOR 'operador'@'localhost';

SHOW GRANTS FOR 'consulta'@'localhost';
