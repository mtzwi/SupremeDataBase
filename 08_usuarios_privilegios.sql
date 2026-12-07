USE SupremeDatabase;

-- 1. CREACION DE USUARIOS

CREATE USER IF NOT EXISTS 'operador'@'localhost'
IDENTIFIED BY 'contraseña';

CREATE USER IF NOT EXISTS 'consulta'@'localhost'
IDENTIFIED BY 'contraseña';

-- 2. PRIVILEGIOS DEL USUARIO OPERADOR

GRANT SELECT, INSERT
ON SupremeDatabase.*
TO 'operador'@'localhost';

-- 3. PRIVILEGIOS DEL USUARIO DE CONSULTA


GRANT SELECT
ON SupremeDatabase.v_desempeno_tecnicos
TO 'consulta'@'localhost';

GRANT SELECT
ON SupremeDatabase.v_estado_cuenta_facturas
TO 'consulta'@'localhost';

-- 4. VERIFICACION DE PRIVILEGIOS
SHOW GRANTS FOR 'operador'@'localhost';

SHOW GRANTS FOR 'consulta'@'localhost';
