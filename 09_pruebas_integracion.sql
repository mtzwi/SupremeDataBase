-- TecnoGestion - Pruebas de integracion
-- Ejecutar como administrador despues de 01, 02, 04, 05 (corregido) y 06.
-- El historial debe registrarse solo mediante trg_auditoria_estado_solicitud.
-- Las pruebas PI-02 y PI-03 detectan registros duplicados o ausentes.
-- Usar una BD de pruebas y una sesion nueva, sin transacciones pendientes.
-- Los procedimientos tienen COMMIT propio: no envolver las llamadas en una transaccion.
-- Se crean datos de prueba y se eliminan al final en orden de dependencias.
-- Los AUTO_INCREMENT pueden avanzar aun despues de la limpieza.
USE SupremeDatabase;

-- ============================================================
-- PI-01. Cliente + equipo + procedimiento registrarSolicitud.
-- Datos iniciales: equipo E01, tecnico T01 y actividad A01 (ID 1).
-- ============================================================
CALL registrarSolicitud(1, 'PI: solicitud de integracion', 'Alta', @pi_solicitud);

SELECT 'PI-01 Registro' AS prueba, s.id_solicitud_mantenimiento, s.estado,
       e.codigo_equipo, c.codigo_cliente,
       IF(s.estado = 'Registrada' AND e.id_equipo = 1 AND c.id_cliente = 1,
          'CORRECTO', 'FALLO') AS resultado
FROM solicitud_mantenimiento s
INNER JOIN equipo e ON s.id_equipo = e.id_equipo
INNER JOIN cliente c ON e.id_cliente = c.id_cliente
WHERE s.id_solicitud_mantenimiento = @pi_solicitud;

-- ============================================================
-- PI-02. Asignacion + cambio de estado + auditoria.
-- Esperado: estado Asignada y exactamente UN registro de historial.
-- ============================================================
CALL asignarTecnico(@pi_solicitud, 1, 'Responsable', @pi_asignacion);

SELECT 'PI-02 Asignacion' AS prueba, a.id_asignacion, a.id_tecnico, s.estado,
       IF(a.id_tecnico = 1 AND s.estado = 'Asignada' AND a.horas_trabajadas = 0,
          'CORRECTO', 'FALLO') AS resultado
FROM asignacion a INNER JOIN solicitud_mantenimiento s
    ON a.id_solicitud_mantenimiento = s.id_solicitud_mantenimiento
WHERE a.id_asignacion = @pi_asignacion AND s.id_solicitud_mantenimiento = @pi_solicitud;

SELECT 'PI-02 Historial Registrada a Asignada' AS prueba, COUNT(*) AS registros,
       IF(COUNT(*) = 1, 'CORRECTO', 'FALLO') AS resultado
FROM cambio_estado_solicitud
WHERE id_solicitud_mantenimiento = @pi_solicitud
  AND estado_anterior = 'Registrada' AND estado_nuevo = 'Asignada';

-- ============================================================
-- PI-03. Actividad + horas trabajadas + historial.
-- Esperado: 1.50 horas, costo de 250 y estado En proceso.
-- ============================================================
CALL registrarActividad(@pi_solicitud, @pi_asignacion, 1, 1.50, 250.00,
                        'PI: diagnostico', @pi_ejecucion);

SELECT 'PI-03 Actividad' AS prueba, ex.id_ejecucion_actividad, ex.tiempo_empleado,
       ex.costo_aplicado, a.horas_trabajadas, s.estado,
       IF(ex.tiempo_empleado = 1.50 AND ex.costo_aplicado = 250.00
          AND a.horas_trabajadas = 1.50 AND s.estado = 'En proceso',
          'CORRECTO', 'FALLO') AS resultado
FROM ejecucion_actividad ex INNER JOIN asignacion a ON ex.id_asignacion = a.id_asignacion
INNER JOIN solicitud_mantenimiento s ON a.id_solicitud_mantenimiento = s.id_solicitud_mantenimiento
WHERE ex.id_ejecucion_actividad = @pi_ejecucion AND s.id_solicitud_mantenimiento = @pi_solicitud;

SELECT 'PI-03 Historial Asignada a En proceso' AS prueba, COUNT(*) AS registros,
       IF(COUNT(*) = 1, 'CORRECTO', 'FALLO') AS resultado
FROM cambio_estado_solicitud
WHERE id_solicitud_mantenimiento = @pi_solicitud
  AND estado_anterior = 'Asignada' AND estado_nuevo = 'En proceso';

-- ============================================================
-- PI-04. Entrada + consumo de refaccion + inventario.
-- Refaccion propia: inicial 5 + entrada 2 - consumo 1 = 6.
-- ============================================================
SET @pi_refaccion = CONCAT('PI', LEFT(REPLACE(UUID(), '-', ''), 13));
INSERT INTO refaccion (codigo_refaccion, descripcion, precio_unitario_vigente,
                       existencia_inicial, existencia_minima)
VALUES (@pi_refaccion, 'PI: refaccion de prueba', 100.00, 5, 1);

START TRANSACTION;
INSERT INTO movimiento_refaccion (fecha_movimiento, cantidad_movimiento, codigo_refaccion)
VALUES (CURDATE(), 2, @pi_refaccion);
SET @pi_mov_entrada = LAST_INSERT_ID();
INSERT INTO entrada (motivo, id_movimiento_refaccion)
VALUES ('PI: reposicion', @pi_mov_entrada);
SET @pi_entrada = LAST_INSERT_ID();
COMMIT;

CALL consumirRefaccion(@pi_solicitud, @pi_refaccion, 1, @pi_consumo);
SET @pi_mov_consumo = (SELECT id_movimiento_refaccion FROM consumo_refaccion
                      WHERE id_consumo_refaccion = @pi_consumo);

SELECT 'PI-04 Consumo' AS prueba, c.id_consumo_refaccion, m.codigo_refaccion,
       m.cantidad_movimiento, c.precio_unitario_aplicado,
       IF(m.codigo_refaccion = @pi_refaccion AND m.cantidad_movimiento = 1
          AND c.precio_unitario_aplicado = 100.00 AND c.id_solicitud_mantenimiento = @pi_solicitud,
          'CORRECTO', 'FALLO') AS resultado
FROM consumo_refaccion c INNER JOIN movimiento_refaccion m
    ON c.id_movimiento_refaccion = m.id_movimiento_refaccion
WHERE c.id_consumo_refaccion = @pi_consumo;

SELECT r.existencia_inicial
       + COALESCE((SELECT SUM(m.cantidad_movimiento) FROM movimiento_refaccion m
                   INNER JOIN entrada e ON m.id_movimiento_refaccion = e.id_movimiento_refaccion
                   WHERE m.codigo_refaccion = r.codigo_refaccion AND m.fecha_movimiento <= CURDATE()), 0)
       - COALESCE((SELECT SUM(m.cantidad_movimiento) FROM movimiento_refaccion m
                   INNER JOIN consumo_refaccion c ON m.id_movimiento_refaccion = c.id_movimiento_refaccion
                   WHERE m.codigo_refaccion = r.codigo_refaccion AND m.fecha_movimiento <= CURDATE()), 0)
INTO @pi_existencia FROM refaccion r WHERE r.codigo_refaccion = @pi_refaccion;
SELECT 'PI-04 Inventario' AS prueba, @pi_existencia AS existencia,
       IF(@pi_existencia = 6, 'CORRECTO', 'FALLO') AS resultado;

-- ============================================================
-- PI-05. Cierre de solicitud + trigger de auditoria.
-- Este cambio se hace directamente porque no existe procedimiento de cierre.
-- ============================================================
UPDATE solicitud_mantenimiento SET estado = 'Finalizada'
WHERE id_solicitud_mantenimiento = @pi_solicitud;

SELECT 'PI-05 Auditoria de cierre' AS prueba, COUNT(*) AS registros,
       IF(COUNT(*) = 1, 'CORRECTO', 'FALLO') AS resultado
FROM cambio_estado_solicitud
WHERE id_solicitud_mantenimiento = @pi_solicitud
  AND estado_anterior = 'En proceso' AND estado_nuevo = 'Finalizada';

SELECT * FROM cambio_estado_solicitud WHERE id_solicitud_mantenimiento = @pi_solicitud
ORDER BY id_cambio_estado_solicitud;

-- ============================================================
-- PI-06. Factura + conceptos + actividad y refaccion cobradas.
-- Subtotal 350, impuestos 56, total 406.
-- ============================================================
START TRANSACTION;
SET @pi_folio = CONCAT('PI-', LEFT(REPLACE(UUID(), '-', ''), 24));
INSERT INTO factura (folio_unico, fecha_emision, impuestos, id_solicitud_mantenimiento)
VALUES (@pi_folio, CURDATE(), 56.00, @pi_solicitud);
SET @pi_factura = LAST_INSERT_ID();

INSERT INTO concepto_cobrado (id_factura, numero_concepto, descripcion, cantidad, precio_unitario)
VALUES (@pi_factura, 1, 'PI: diagnostico', 1, 250.00),
       (@pi_factura, 2, 'PI: refaccion', 1, 100.00);
INSERT INTO cobro_actividad (id_factura, numero_concepto, id_ejecucion_actividad)
VALUES (@pi_factura, 1, @pi_ejecucion);
INSERT INTO cobro_refaccion (id_factura, numero_concepto, id_consumo_refaccion)
VALUES (@pi_factura, 2, @pi_consumo);
COMMIT;

SELECT 'PI-06 Facturacion' AS prueba, v.subtotal, v.impuestos, v.total_facturado,
       IF(v.subtotal = 350 AND v.impuestos = 56 AND v.total_facturado = 406
          AND v.saldo_pendiente = 406 AND v.estado_pago = 'Pendiente'
          AND EXISTS (SELECT 1 FROM cobro_actividad WHERE id_factura = @pi_factura AND id_ejecucion_actividad = @pi_ejecucion)
          AND EXISTS (SELECT 1 FROM cobro_refaccion WHERE id_factura = @pi_factura AND id_consumo_refaccion = @pi_consumo),
          'CORRECTO', 'FALLO') AS resultado
FROM v_estado_cuenta_facturas v WHERE v.id_factura = @pi_factura;

-- ============================================================
-- PI-07. Procedimiento registrarPago + vista financiera.
-- Primer abono 100: saldo 306. Segundo abono 306: saldo 0.
-- ============================================================
CALL registrarPago(@pi_factura, 100.00, 'Efectivo', 'PI-PAGO-1', @pi_pago1);
SELECT 'PI-07 Pago parcial' AS prueba, total_pagado, saldo_pendiente, estado_pago,
       IF(total_pagado = 100 AND saldo_pendiente = 306 AND estado_pago = 'Parcialmente pagada',
          'CORRECTO', 'FALLO') AS resultado
FROM v_estado_cuenta_facturas WHERE id_factura = @pi_factura;

CALL registrarPago(@pi_factura, 306.00, 'Transferencia', 'PI-PAGO-2', @pi_pago2);
SELECT 'PI-07 Liquidacion' AS prueba, total_pagado, saldo_pendiente, estado_pago,
       IF(total_pagado = 406 AND saldo_pendiente = 0 AND estado_pago = 'Liquidada',
          'CORRECTO', 'FALLO') AS resultado
FROM v_estado_cuenta_facturas WHERE id_factura = @pi_factura;

-- ============================================================
-- PI-08. Consultar las otras vistas existentes.
-- ============================================================
SELECT * FROM v_directorio_equipos_clientes WHERE id_equipo = 1;
SELECT * FROM v_desempeno_tecnicos WHERE id_tecnico = 1;
SELECT 'PI-08 Vistas' AS prueba,
       IF(EXISTS (SELECT 1 FROM v_directorio_equipos_clientes WHERE id_equipo = 1 AND id_cliente = 1)
          AND EXISTS (SELECT 1 FROM v_desempeno_tecnicos WHERE id_tecnico = 1),
          'CORRECTO', 'FALLO') AS resultado;

-- ============================================================
-- Limpieza: solo datos generados por esta ejecucion.
-- No se revierten los COMMIT de procedimientos; se eliminan sus filas.
-- ============================================================
START TRANSACTION;
DELETE FROM pago WHERE id_factura = @pi_factura;
DELETE FROM cobro_actividad WHERE id_factura = @pi_factura;
DELETE FROM cobro_refaccion WHERE id_factura = @pi_factura;
DELETE FROM concepto_cobrado WHERE id_factura = @pi_factura;
DELETE FROM factura WHERE id_factura = @pi_factura;
DELETE FROM consumo_refaccion WHERE id_consumo_refaccion = @pi_consumo;
DELETE FROM entrada WHERE id_entrada = @pi_entrada;
DELETE FROM movimiento_refaccion WHERE id_movimiento_refaccion IN (@pi_mov_entrada, @pi_mov_consumo);
DELETE FROM refaccion WHERE codigo_refaccion = @pi_refaccion;
DELETE FROM ejecucion_actividad WHERE id_ejecucion_actividad = @pi_ejecucion;
DELETE FROM asignacion WHERE id_asignacion = @pi_asignacion;
DELETE FROM cambio_estado_solicitud WHERE id_solicitud_mantenimiento = @pi_solicitud;
DELETE FROM solicitud_mantenimiento WHERE id_solicitud_mantenimiento = @pi_solicitud;
COMMIT;

-- ============================================================
-- PI-09. Pruebas negativas (ejecutar manualmente, una por una).
-- Se usan registros iniciales, por lo que funcionan despues de la limpieza.
-- Para los INSERT/UPDATE directos ejecutar START TRANSACTION y ROLLBACK
-- en la misma sesion, incluso si no se produce el error esperado.
-- ============================================================

-- PI-09a. Autosupervision: ERROR 1644 (45000).
-- START TRANSACTION;
-- UPDATE tecnico SET id_supervisor = id_tecnico WHERE id_tecnico = 1;
-- ROLLBACK;

-- PI-09b. Autorevision: ERROR 1644 (45000).
-- START TRANSACTION;
-- INSERT INTO supervision (fecha_supervision, resultado, id_asignacion, id_tecnico_revisor)
-- VALUES (CURDATE(), 'PI: autorevision', 1, 1);
-- ROLLBACK;

-- PI-09c. Actividad en solicitud finalizada S01: ERROR 1644 (45000).
-- START TRANSACTION;
-- INSERT INTO ejecucion_actividad (fecha, tiempo_empleado, costo_aplicado, id_actividad, id_asignacion)
-- VALUES (CURDATE(), 1, 250, 1, 1);
-- ROLLBACK;

-- PI-09d. Consumo en solicitud finalizada S01: ERROR 1644 (45000).
-- START TRANSACTION;
-- INSERT INTO movimiento_refaccion (fecha_movimiento, cantidad_movimiento, codigo_refaccion)
-- VALUES (CURDATE(), 1, 'R01');
-- SET @pi_neg_mov = LAST_INSERT_ID();
-- INSERT INTO consumo_refaccion (precio_unitario_aplicado, id_solicitud_mantenimiento, id_movimiento_refaccion)
-- VALUES (420, 1, @pi_neg_mov);
-- ROLLBACK;

-- PI-09e. FK inexistente: ERROR 1452 (si no existe el equipo 999999).
-- START TRANSACTION;
-- INSERT INTO solicitud_mantenimiento (fecha, descripcion_problema, prioridad, id_equipo)
-- VALUES (CURDATE(), 'PI: FK invalida', 'Alta', 999999);
-- ROLLBACK;

-- PI-09f. CHECK: ERROR 3819 (MySQL 8.0.16 o posterior).
-- START TRANSACTION;
-- INSERT INTO actividad (nombre, descripcion, costo_referencia)
-- VALUES ('PI: costo invalido', 'Prueba CHECK', -1);
-- ROLLBACK;

-- PI-09g. Procedimiento: pago cero, ERROR 1644 (45000).
-- CALL registrarPago(5, 0, 'Efectivo', 'PI-ERROR', @pi_error_pago);



-- ============================================================
-- Etapa 5. Demostracion de procedimientos almacenados
-- Ejecutar una vez sobre los datos iniciales (agrega registros).
-- Las pruebas negativas quedan comentadas: ejecutarlas por separado.
-- ============================================================
USE SupremeDatabase;

-- Listar procedimientos creados.
SHOW PROCEDURE STATUS WHERE Db = 'SupremeDatabase';

-- 1. Registrar solicitud para equipo E01.
CALL registrarSolicitud(1, 'El equipo presenta fallas al iniciar', 'Alta', @id_solicitud);
SELECT * FROM solicitud_mantenimiento WHERE id_solicitud_mantenimiento = @id_solicitud;

-- 2. Asignar tecnico T01 a la solicitud recien creada.
CALL asignarTecnico(@id_solicitud, 1, 'Responsable', @id_asignacion);
SELECT * FROM asignacion WHERE id_asignacion = @id_asignacion;

-- 3. Registrar diagnostico A01 en la asignacion anterior.
CALL registrarActividad(@id_solicitud, @id_asignacion, 1, 1.50, 250.00,
    'Diagnostico inicial del equipo', @id_ejecucion);
SELECT * FROM ejecucion_actividad WHERE id_ejecucion_actividad = @id_ejecucion;
SELECT estado FROM solicitud_mantenimiento WHERE id_solicitud_mantenimiento = @id_solicitud;
SELECT * FROM cambio_estado_solicitud WHERE id_solicitud_mantenimiento = @id_solicitud;

-- 4. Consumir una unidad de R01 (existencia inicial de prueba: 9 disponibles).
CALL consumirRefaccion(@id_solicitud, 'R01', 1, @id_consumo);
SELECT c.*, m.cantidad_movimiento, m.codigo_refaccion
FROM consumo_refaccion c
INNER JOIN movimiento_refaccion m ON c.id_movimiento_refaccion = m.id_movimiento_refaccion
WHERE c.id_consumo_refaccion = @id_consumo;

-- 5. Abonar 100 pesos a F05 (saldo inicial: 1392).
CALL registrarPago(5, 100.00, 'Efectivo', 'PRUEBA-ETAPA5', @id_pago);
SELECT * FROM pago WHERE id_pago = @id_pago;

-- ============================================================
-- Pruebas negativas: copiar y ejecutar una por una en MySQL.
-- Resultado esperado: ERROR 1644 (45000) con mensaje de validacion.
-- ============================================================
-- Equipo inexistente:
-- CALL registrarSolicitud(999999, 'Falla de equipo', 'Alta', @error_id);
-- Prioridad invalida:
-- CALL registrarSolicitud(1, 'Falla de equipo', 'Urgente', @error_id);
-- Tecnico inexistente:
-- CALL asignarTecnico(@id_solicitud, 999999, 'Apoyo', @error_id);
-- Tecnico duplicado:
-- CALL asignarTecnico(@id_solicitud, 1, 'Responsable', @error_id);
-- Asignacion que no corresponde a la solicitud nueva:
-- CALL registrarActividad(@id_solicitud, 1, 1, 1.00, 250.00, NULL, @error_id);
-- Solicitud finalizada (S01):
-- CALL registrarActividad(1, 1, 1, 1.00, 250.00, NULL, @error_id);
-- Existencia insuficiente:
-- CALL consumirRefaccion(@id_solicitud, 'R01', 999999, @error_id);
-- Pago mayor al saldo pendiente:
-- CALL registrarPago(5, 999999.00, 'Efectivo', 'PRUEBA-ERROR', @error_id);
-- Importe invalido:
-- CALL registrarPago(5, 0, 'Efectivo', 'PRUEBA-ERROR', @error_id);
