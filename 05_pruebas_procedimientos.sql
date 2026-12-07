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
