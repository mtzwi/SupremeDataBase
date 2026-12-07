-- TecnoGestion - Etapa de transacciones
-- Ejecutar como administrador despues de 01 y 02.
-- Usar una sesion nueva, sin transacciones pendientes, y una BD de pruebas.
-- Se eliminan los registros de prueba al terminar; los AUTO_INCREMENT pueden avanzar.
USE SupremeDatabase;

-- ============================================================
-- PT-01. COMMIT: registrar una solicitud y su asignacion.
-- Esperado: ambas filas permanecen despues del COMMIT.
-- ============================================================
START TRANSACTION;

INSERT INTO solicitud_mantenimiento (fecha, descripcion_problema, prioridad, id_equipo)
VALUES (CURDATE(), 'PT-01: solicitud de prueba', 'Media', 1);
SET @pt_solicitud = LAST_INSERT_ID();

INSERT INTO asignacion (responsabilidad, fecha_asignacion, id_solicitud_mantenimiento, id_tecnico)
VALUES ('Responsable', CURDATE(), @pt_solicitud, 1);
SET @pt_asignacion = LAST_INSERT_ID();

COMMIT;

SELECT 'PT-01 COMMIT' AS prueba,
       IF(COUNT(*) = 1, 'CORRECTO', 'FALLO') AS resultado
FROM solicitud_mantenimiento s INNER JOIN asignacion a
    ON s.id_solicitud_mantenimiento = a.id_solicitud_mantenimiento
WHERE s.id_solicitud_mantenimiento = @pt_solicitud
  AND a.id_asignacion = @pt_asignacion AND a.id_tecnico = 1;

-- ============================================================
-- PT-02. ROLLBACK: revertir la entrada de una refaccion.
-- Esperado: no queda ni el movimiento ni la entrada.
-- ============================================================
START TRANSACTION;

INSERT INTO movimiento_refaccion (fecha_movimiento, cantidad_movimiento, codigo_refaccion)
VALUES (CURDATE(), 3, 'R01');
SET @pt_movimiento = LAST_INSERT_ID();

INSERT INTO entrada (motivo, id_movimiento_refaccion)
VALUES ('PT-02: reposicion de prueba', @pt_movimiento);
SET @pt_entrada = LAST_INSERT_ID();

SELECT m.id_movimiento_refaccion, e.id_entrada, m.cantidad_movimiento
FROM movimiento_refaccion m INNER JOIN entrada e
    ON m.id_movimiento_refaccion = e.id_movimiento_refaccion
WHERE m.id_movimiento_refaccion = @pt_movimiento;

ROLLBACK;

SELECT 'PT-02 ROLLBACK' AS prueba,
       IF(NOT EXISTS (SELECT 1 FROM movimiento_refaccion WHERE id_movimiento_refaccion = @pt_movimiento)
          AND NOT EXISTS (SELECT 1 FROM entrada WHERE id_entrada = @pt_entrada),
          'CORRECTO', 'FALLO') AS resultado;

-- ============================================================
-- PT-03. SAVEPOINT: conservar una modificacion y deshacer otra.
-- Esperado: 2 horas, no 5. Se trabaja sobre la asignacion de PT-01.
-- ============================================================
START TRANSACTION;

UPDATE asignacion SET horas_trabajadas = 2 WHERE id_asignacion = @pt_asignacion;
SAVEPOINT horas_registradas;

UPDATE asignacion SET horas_trabajadas = 5 WHERE id_asignacion = @pt_asignacion;
ROLLBACK TO SAVEPOINT horas_registradas;
COMMIT;

SELECT 'PT-03 SAVEPOINT' AS prueba, horas_trabajadas,
       IF(horas_trabajadas = 2, 'CORRECTO', 'FALLO') AS resultado
FROM asignacion WHERE id_asignacion = @pt_asignacion;

-- Limpieza de PT-01 y PT-03 (primero la tabla hija).
START TRANSACTION;
DELETE FROM asignacion WHERE id_asignacion = @pt_asignacion;
DELETE FROM solicitud_mantenimiento WHERE id_solicitud_mantenimiento = @pt_solicitud;
COMMIT;

-- ============================================================
-- PT-04. ERROR Y ROLLBACK (ejecutar manualmente, linea por linea).
-- Descomentar/copiar todo este bloque en una misma sesion.
-- El segundo INSERT repite una PK: debe producir ERROR 1062.
-- MySQL no revierte necesariamente toda la transaccion por ese error;
-- se ejecuta ROLLBACK explicitamente para deshacer el primer INSERT.
-- ============================================================
-- START TRANSACTION;
-- INSERT INTO movimiento_refaccion (fecha_movimiento, cantidad_movimiento, codigo_refaccion)
-- VALUES (CURDATE(), 2, 'R01');
-- SET @pt_error_mov = LAST_INSERT_ID();
-- INSERT INTO movimiento_refaccion (id_movimiento_refaccion, fecha_movimiento, cantidad_movimiento, codigo_refaccion)
-- VALUES (@pt_error_mov, CURDATE(), 1, 'R01');
-- ROLLBACK;
-- SELECT 'PT-04 ERROR Y ROLLBACK' AS prueba,
--        IF(NOT EXISTS (SELECT 1 FROM movimiento_refaccion WHERE id_movimiento_refaccion = @pt_error_mov),
--           'CORRECTO', 'FALLO') AS resultado;
