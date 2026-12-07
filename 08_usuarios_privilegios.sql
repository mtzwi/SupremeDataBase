USE SupremeDatabase;

-- 1. CREACION DE USUARIOS

CREATE USER 'operador'@'localhost'
IDENTIFIED BY 'contraseña';

CREATE USER 'consulta'@'localhost'
IDENTIFIED BY 'contraseña';

-- 2. PRIVILEGIOS DEL USUARIO OPERADOR

GRANT SELECT, INSERT
ON SupremeDatabase.*
TO 'operador'@'localhost';

-- 3. PRIVILEGIOS DEL USUARIO DE CONSULTA


GRANT SELECT
ON SupremeDatabase.vista_solicitudes
TO 'consulta'@'localhost';

GRANT SELECT
ON SupremeDatabase.vista_inventario
TO 'consulta'@'localhost';


-- 4. VERIFICACION DE PRIVILEGIOS
SHOW GRANTS FOR 'operador'@'localhost';

SHOW GRANTS FOR 'consulta'@'localhost';