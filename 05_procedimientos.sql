-- ============================================================
-- TecnoGestion - SupremeDatabase
-- Etapa 5. Procedimientos almacenados
-- Ejecutar despues de los scripts de creacion e insercion.
-- No requiere vistas ni disparadores.
-- ============================================================
USE SupremeDatabase;

DROP PROCEDURE IF EXISTS registrarSolicitud;
DROP PROCEDURE IF EXISTS asignarTecnico;
DROP PROCEDURE IF EXISTS registrarActividad;
DROP PROCEDURE IF EXISTS consumirRefaccion;
DROP PROCEDURE IF EXISTS registrarPago;

DELIMITER $$

-- ============================================================
-- Procedimiento 1. Registro de solicitudes
-- Registra una solicitud con estado inicial Registrada.
-- ============================================================
CREATE PROCEDURE registrarSolicitud(
    IN p_id_equipo INT,
    IN p_descripcion_problema TEXT,
    IN p_prioridad VARCHAR(20),
    OUT p_id_solicitud INT UNSIGNED
)
BEGIN
    DECLARE v_equipo INT UNSIGNED DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_id_solicitud = NULL;
        RESIGNAL;
    END;

    SET p_id_solicitud = NULL;
    START TRANSACTION;

    IF p_id_equipo IS NULL OR p_id_equipo <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Identificador de equipo invalido';
    END IF;

    IF p_descripcion_problema IS NULL OR TRIM(p_descripcion_problema) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La descripcion del problema es obligatoria';
    END IF;

    IF p_prioridad IS NULL OR p_prioridad NOT IN ('Baja', 'Media', 'Alta') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Prioridad invalida';
    END IF;

    SELECT id_equipo INTO v_equipo
    FROM equipo
    WHERE id_equipo = p_id_equipo
    FOR UPDATE;

    IF v_equipo IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El equipo no existe';
    END IF;

    INSERT INTO solicitud_mantenimiento
        (fecha, descripcion_problema, prioridad, estado, id_equipo)
    VALUES
        (CURDATE(), TRIM(p_descripcion_problema), p_prioridad, 'Registrada', p_id_equipo);

    SET p_id_solicitud = LAST_INSERT_ID();
    COMMIT;

    SELECT 'Solicitud registrada correctamente' AS mensaje,
           p_id_solicitud AS id_solicitud_mantenimiento,
           'Registrada' AS estado;
END$$

-- ============================================================
-- Procedimiento 2. Asignacion de tecnicos
-- No admite solicitudes cerradas ni duplicidad tecnico-solicitud.
-- La primera asignacion cambia el estado a Asignada.
-- ============================================================
CREATE PROCEDURE asignarTecnico(
    IN p_id_solicitud INT,
    IN p_id_tecnico INT,
    IN p_responsabilidad VARCHAR(255),
    OUT p_id_asignacion INT UNSIGNED
)
BEGIN
    DECLARE v_estado VARCHAR(20) DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_id_asignacion = NULL;
        RESIGNAL;
    END;

    SET p_id_asignacion = NULL;
    START TRANSACTION;

    IF p_responsabilidad IS NULL OR TRIM(p_responsabilidad) = ''
       OR CHAR_LENGTH(TRIM(p_responsabilidad)) > 60 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Responsabilidad invalida';
    END IF;

    SELECT estado INTO v_estado
    FROM solicitud_mantenimiento
    WHERE id_solicitud_mantenimiento = p_id_solicitud
    FOR UPDATE;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La solicitud no existe';
    END IF;

    IF v_estado NOT IN ('Registrada', 'Asignada', 'En proceso') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La solicitud no admite asignaciones';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM tecnico WHERE id_tecnico = p_id_tecnico) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tecnico no existe';
    END IF;

    IF EXISTS (
        SELECT 1 FROM asignacion
        WHERE id_solicitud_mantenimiento = p_id_solicitud
          AND id_tecnico = p_id_tecnico
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tecnico ya esta asignado a la solicitud';
    END IF;

    INSERT INTO asignacion
        (responsabilidad, horas_trabajadas, fecha_asignacion,
         id_solicitud_mantenimiento, id_tecnico)
    VALUES
        (TRIM(p_responsabilidad), 0, CURDATE(), p_id_solicitud, p_id_tecnico);

    SET p_id_asignacion = LAST_INSERT_ID();

    IF v_estado = 'Registrada' THEN
        UPDATE solicitud_mantenimiento
        SET estado = 'Asignada'
        WHERE id_solicitud_mantenimiento = p_id_solicitud;

        INSERT INTO cambio_estado_solicitud
            (estado_anterior, estado_nuevo, id_solicitud_mantenimiento)
        VALUES ('Registrada', 'Asignada', p_id_solicitud);

        SET v_estado = 'Asignada';
    END IF;

    COMMIT;

    SELECT 'Tecnico asignado correctamente' AS mensaje,
           p_id_asignacion AS id_asignacion,
           v_estado AS estado;
END$$

-- ============================================================
-- Procedimiento 3. Registro de actividades
-- La asignacion identifica al tecnico y debe pertenecer a la solicitud.
-- La primera actividad cambia Asignada a En proceso.
-- ============================================================
CREATE PROCEDURE registrarActividad(
    IN p_id_solicitud INT,
    IN p_id_asignacion INT,
    IN p_id_actividad INT,
    IN p_tiempo_empleado DECIMAL(5,2),
    IN p_costo_aplicado DECIMAL(10,2),
    IN p_observaciones TEXT,
    OUT p_id_ejecucion INT UNSIGNED
)
BEGIN
    DECLARE v_estado VARCHAR(20) DEFAULT NULL;
    DECLARE v_tecnico INT UNSIGNED DEFAULT NULL;
    DECLARE v_horas DECIMAL(5,2) DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_id_ejecucion = NULL;
        RESIGNAL;
    END;

    SET p_id_ejecucion = NULL;
    START TRANSACTION;

    IF p_tiempo_empleado IS NULL OR p_tiempo_empleado <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tiempo empleado debe ser mayor que cero';
    END IF;

    IF p_costo_aplicado IS NULL OR p_costo_aplicado < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El costo aplicado no puede ser negativo';
    END IF;

    SELECT estado INTO v_estado
    FROM solicitud_mantenimiento
    WHERE id_solicitud_mantenimiento = p_id_solicitud
    FOR UPDATE;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La solicitud no existe';
    END IF;

    IF v_estado NOT IN ('Asignada', 'En proceso') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La solicitud no admite actividades';
    END IF;

    SELECT id_tecnico, horas_trabajadas INTO v_tecnico, v_horas
    FROM asignacion
    WHERE id_asignacion = p_id_asignacion
      AND id_solicitud_mantenimiento = p_id_solicitud
    FOR UPDATE;

    IF v_tecnico IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La asignacion no pertenece a la solicitud';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM actividad WHERE id_actividad = p_id_actividad) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La actividad no existe';
    END IF;

    IF v_horas + p_tiempo_empleado > 999.99 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Se excede el limite de horas de la asignacion';
    END IF;

    INSERT INTO ejecucion_actividad
        (fecha, observaciones, tiempo_empleado, costo_aplicado, id_actividad, id_asignacion)
    VALUES
        (CURDATE(), p_observaciones, p_tiempo_empleado, p_costo_aplicado,
         p_id_actividad, p_id_asignacion);

    SET p_id_ejecucion = LAST_INSERT_ID();

    UPDATE asignacion
    SET horas_trabajadas = horas_trabajadas + p_tiempo_empleado
    WHERE id_asignacion = p_id_asignacion;

    IF v_estado = 'Asignada' THEN
        UPDATE solicitud_mantenimiento
        SET estado = 'En proceso'
        WHERE id_solicitud_mantenimiento = p_id_solicitud;

        INSERT INTO cambio_estado_solicitud
            (estado_anterior, estado_nuevo, id_solicitud_mantenimiento)
        VALUES ('Asignada', 'En proceso', p_id_solicitud);

        SET v_estado = 'En proceso';
    END IF;

    COMMIT;

    SELECT 'Actividad registrada correctamente' AS mensaje,
           p_id_ejecucion AS id_ejecucion_actividad,
           v_tecnico AS id_tecnico,
           v_estado AS estado;
END$$

-- ============================================================
-- Procedimiento 4. Consumo de refacciones
-- Existencia = inicial + entradas - consumos hasta el dia actual.
-- Registra el movimiento y el consumo en una misma transaccion.
-- ============================================================
CREATE PROCEDURE consumirRefaccion(
    IN p_id_solicitud INT,
    IN p_codigo_refaccion VARCHAR(15),
    IN p_cantidad INT,
    OUT p_id_consumo INT UNSIGNED
)
BEGIN
    DECLARE v_estado VARCHAR(20) DEFAULT NULL;
    DECLARE v_existencia_inicial DECIMAL(30,0) DEFAULT NULL;
    DECLARE v_entradas DECIMAL(30,0) DEFAULT 0;
    DECLARE v_consumos DECIMAL(30,0) DEFAULT 0;
    DECLARE v_disponible DECIMAL(30,0);
    DECLARE v_precio DECIMAL(10,2);
    DECLARE v_id_movimiento INT UNSIGNED;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_id_consumo = NULL;
        RESIGNAL;
    END;

    SET p_id_consumo = NULL;
    START TRANSACTION;

    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad debe ser mayor que cero';
    END IF;

    SELECT estado INTO v_estado
    FROM solicitud_mantenimiento
    WHERE id_solicitud_mantenimiento = p_id_solicitud
    FOR UPDATE;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La solicitud no existe';
    END IF;

    IF v_estado NOT IN ('Asignada', 'En proceso') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La solicitud no admite consumos';
    END IF;

    -- Bloqueo de la refaccion para serializar consumos concurrentes.
    SELECT existencia_inicial, precio_unitario_vigente
    INTO v_existencia_inicial, v_precio
    FROM refaccion
    WHERE codigo_refaccion = p_codigo_refaccion
    FOR UPDATE;

    IF v_existencia_inicial IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La refaccion no existe';
    END IF;

    SELECT IFNULL(SUM(m.cantidad_movimiento), 0) INTO v_entradas
    FROM movimiento_refaccion m
    INNER JOIN entrada e ON m.id_movimiento_refaccion = e.id_movimiento_refaccion
    WHERE m.codigo_refaccion = p_codigo_refaccion
      AND m.fecha_movimiento <= CURDATE();

    SELECT IFNULL(SUM(m.cantidad_movimiento), 0) INTO v_consumos
    FROM movimiento_refaccion m
    INNER JOIN consumo_refaccion c ON m.id_movimiento_refaccion = c.id_movimiento_refaccion
    WHERE m.codigo_refaccion = p_codigo_refaccion
      AND m.fecha_movimiento <= CURDATE();

    SET v_disponible = v_existencia_inicial + v_entradas - v_consumos;

    IF p_cantidad > v_disponible THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Existencia insuficiente de la refaccion';
    END IF;

    INSERT INTO movimiento_refaccion
        (fecha_movimiento, cantidad_movimiento, codigo_refaccion)
    VALUES (CURDATE(), p_cantidad, p_codigo_refaccion);

    SET v_id_movimiento = LAST_INSERT_ID();

    INSERT INTO consumo_refaccion
        (precio_unitario_aplicado, id_solicitud_mantenimiento, id_movimiento_refaccion)
    VALUES (v_precio, p_id_solicitud, v_id_movimiento);

    SET p_id_consumo = LAST_INSERT_ID();
    COMMIT;

    SELECT 'Consumo registrado correctamente' AS mensaje,
           p_id_consumo AS id_consumo_refaccion,
           v_id_movimiento AS id_movimiento_refaccion,
           v_disponible - p_cantidad AS existencia_disponible;
END$$

-- ============================================================
-- Procedimiento 5. Registro de pagos
-- Total = subtotal de conceptos + impuestos.
-- Saldo = total - pagos acumulados.
-- ============================================================
CREATE PROCEDURE registrarPago(
    IN p_id_factura INT,
    IN p_importe DECIMAL(10,2),
    IN p_metodo_pago VARCHAR(20),
    IN p_referencia VARCHAR(255),
    OUT p_id_pago INT UNSIGNED
)
BEGIN
    DECLARE v_impuestos DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_subtotal DECIMAL(30,2);
    DECLARE v_pagos DECIMAL(30,2);
    DECLARE v_saldo DECIMAL(30,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_id_pago = NULL;
        RESIGNAL;
    END;

    SET p_id_pago = NULL;
    START TRANSACTION;

    IF p_importe IS NULL OR p_importe <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El importe debe ser mayor que cero';
    END IF;

    IF p_metodo_pago IS NULL OR p_metodo_pago NOT IN ('Efectivo', 'Transferencia', 'Tarjeta') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Metodo de pago invalido';
    END IF;

    IF p_referencia IS NULL OR TRIM(p_referencia) = ''
       OR CHAR_LENGTH(TRIM(p_referencia)) > 50 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Referencia de pago invalida';
    END IF;

    -- Bloqueo de la factura para serializar pagos concurrentes.
    SELECT impuestos INTO v_impuestos
    FROM factura
    WHERE id_factura = p_id_factura
    FOR UPDATE;

    IF v_impuestos IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La factura no existe';
    END IF;

    SELECT IFNULL(SUM(cantidad * precio_unitario), 0) INTO v_subtotal
    FROM concepto_cobrado
    WHERE id_factura = p_id_factura;

    SELECT IFNULL(SUM(importe), 0) INTO v_pagos
    FROM pago
    WHERE id_factura = p_id_factura;

    SET v_saldo = v_subtotal + v_impuestos - v_pagos;

    IF v_saldo <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La factura no tiene saldo pendiente';
    END IF;

    IF p_importe > v_saldo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El importe excede el saldo pendiente';
    END IF;

    INSERT INTO pago (fecha_pago, importe, metodo_pago, referencia, id_factura)
    VALUES (CURDATE(), p_importe, p_metodo_pago, TRIM(p_referencia), p_id_factura);

    SET p_id_pago = LAST_INSERT_ID();
    COMMIT;

    SELECT 'Pago registrado correctamente' AS mensaje,
           p_id_pago AS id_pago,
           v_saldo - p_importe AS saldo_pendiente;
END$$

DELIMITER ;
