-- Script 06: Disparadores de auditoría y reglas de integridad (TecnoGestión)
USE SupremeDatabase;

DELIMITER $$

-- 1. Auditoría obligatoria: registra historial cada vez que cambia el estado de una solicitud
CREATE TRIGGER trg_auditoria_estado_solicitud
AFTER UPDATE ON solicitud_mantenimiento
FOR EACH ROW
BEGIN
    IF OLD.estado <> NEW.estado THEN
        INSERT INTO cambio_estado_solicitud (
            estado_anterior,
            estado_nuevo,
            fecha_cambio,
            id_solicitud_mantenimiento
        )
        VALUES (
            OLD.estado,
            NEW.estado,
            NOW(),
            NEW.id_solicitud_mantenimiento
        );
    END IF;
END$$

-- 2. Regla de negocio: impide que un técnico sea su propio supervisor (en INSERT y UPDATE)
CREATE TRIGGER trg_tecnico_no_autosupervision_insert
AFTER INSERT ON tecnico
FOR EACH ROW
BEGIN
    IF NEW.id_supervisor IS NOT NULL AND NEW.id_supervisor = NEW.id_tecnico THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Un técnico no puede supervisarse a sí mismo';
    END IF;
END$$

CREATE TRIGGER trg_tecnico_no_autosupervision_update
BEFORE UPDATE ON tecnico
FOR EACH ROW
BEGIN
    IF NEW.id_supervisor IS NOT NULL AND NEW.id_supervisor = NEW.id_tecnico THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Un técnico no puede supervisarse a sí mismo';
    END IF;
END$$

-- 3. Regla de negocio: un técnico no puede supervisar su propia asignación
CREATE TRIGGER trg_supervision_no_autorevision
BEFORE INSERT ON supervision
FOR EACH ROW
BEGIN
    DECLARE v_tecnico_asignado INT UNSIGNED;

    SELECT id_tecnico INTO v_tecnico_asignado
    FROM asignacion
    WHERE id_asignacion = NEW.id_asignacion;

    IF v_tecnico_asignado = NEW.id_tecnico_revisor THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El técnico revisor no puede supervisar su propia asignación';
    END IF;
END$$

-- 4. Regla de negocio: impide registrar actividades o consumos en solicitudes cerradas
CREATE TRIGGER trg_validar_actividad_solicitud
BEFORE INSERT ON ejecucion_actividad
FOR EACH ROW
BEGIN
    DECLARE v_estado VARCHAR(20);

    SELECT s.estado INTO v_estado
    FROM asignacion a
    INNER JOIN solicitud_mantenimiento s
        ON a.id_solicitud_mantenimiento = s.id_solicitud_mantenimiento
    WHERE a.id_asignacion = NEW.id_asignacion;

    IF v_estado IN ('Finalizada', 'Cancelada') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No se pueden registrar actividades en una solicitud finalizada o cancelada';
    END IF;
END$$

CREATE TRIGGER trg_validar_consumo_solicitud
BEFORE INSERT ON consumo_refaccion
FOR EACH ROW
BEGIN
    DECLARE v_estado VARCHAR(20);

    SELECT estado INTO v_estado
    FROM solicitud_mantenimiento
    WHERE id_solicitud_mantenimiento = NEW.id_solicitud_mantenimiento;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La solicitud indicada no existe';
    END IF;

    IF v_estado IN ('Finalizada', 'Cancelada') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No se pueden consumir refacciones en una solicitud finalizada o cancelada';
    END IF;
END$$

DELIMITER ;