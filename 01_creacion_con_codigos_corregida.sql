-- Script 01: Creación de la base de datos y tablas (TecnoGestión)

DROP DATABASE IF EXISTS SupremeDatabase;
CREATE DATABASE SupremeDatabase;
USE SupremeDatabase;

-- ==========================================
-- 1. CLIENTES Y EQUIPOS
-- ==========================================

-- Tabla principal de clientes
CREATE TABLE cliente (
    id_cliente INT UNSIGNED AUTO_INCREMENT,
    codigo_cliente VARCHAR(10) NULL,
    telefono VARCHAR(20) NOT NULL,
    fecha_registro DATE NOT NULL,
    domicilio VARCHAR(200) NOT NULL,
    correo_electronico VARCHAR(100) NOT NULL,
    CONSTRAINT pk_cliente PRIMARY KEY (id_cliente),
    CONSTRAINT uq_cliente_codigo UNIQUE (codigo_cliente),
    CONSTRAINT uq_cliente_correo UNIQUE (correo_electronico)
) ENGINE=InnoDB;

-- Datos extra si el cliente es persona física
CREATE TABLE cliente_particular (
    id_cliente INT UNSIGNED NOT NULL,
    nombre_completo VARCHAR(150) NOT NULL,
    curp CHAR(18) NOT NULL,
    CONSTRAINT pk_cliente_particular PRIMARY KEY (id_cliente),
    CONSTRAINT uq_particular_curp UNIQUE (curp),
    CONSTRAINT fk_particular_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Datos extra si el cliente es empresa o institución
CREATE TABLE organizacion (
    id_cliente INT UNSIGNED NOT NULL,
    razon_social VARCHAR(150) NOT NULL,
    rfc VARCHAR(13) NOT NULL,
    nombre_representante VARCHAR(150) NOT NULL,
    CONSTRAINT pk_organizacion PRIMARY KEY (id_cliente),
    CONSTRAINT uq_organizacion_rfc UNIQUE (rfc),
    CONSTRAINT fk_organizacion_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Tabla principal de equipos
CREATE TABLE equipo (
    id_equipo INT UNSIGNED AUTO_INCREMENT,
    codigo_equipo VARCHAR(10) NULL,
    numero_serie VARCHAR(50) NOT NULL,
    marca VARCHAR(60) NOT NULL,
    modelo VARCHAR(60) NOT NULL,
    fecha_adquisicion DATE NULL,
    estado_actual ENUM('Activo', 'En mantenimiento', 'Inactivo', 'De baja') NOT NULL DEFAULT 'Activo',
    id_cliente INT UNSIGNED NOT NULL,
    CONSTRAINT pk_equipo PRIMARY KEY (id_equipo),
    CONSTRAINT uq_equipo_codigo UNIQUE (codigo_equipo),
    CONSTRAINT uq_equipo_serie UNIQUE (numero_serie),
    CONSTRAINT fk_equipo_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Especificaciones si el equipo es computadora
CREATE TABLE computadora (
    id_equipo INT UNSIGNED NOT NULL,
    procesador VARCHAR(80) NOT NULL,
    memoria_ram_gb INT UNSIGNED NOT NULL,
    capacidad_almacenamiento_gb INT UNSIGNED NOT NULL,
    CONSTRAINT pk_computadora PRIMARY KEY (id_equipo),
    CONSTRAINT chk_comp_ram CHECK (memoria_ram_gb > 0),
    CONSTRAINT chk_comp_alm CHECK (capacidad_almacenamiento_gb > 0),
    CONSTRAINT fk_computadora_equipo FOREIGN KEY (id_equipo)
        REFERENCES equipo (id_equipo)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Especificaciones si el equipo es impresora
CREATE TABLE impresora (
    id_equipo INT UNSIGNED NOT NULL,
    tecnologia_impresion VARCHAR(50) NOT NULL,
    tipo_conexion VARCHAR(50) NOT NULL,
    CONSTRAINT pk_impresora PRIMARY KEY (id_equipo),
    CONSTRAINT fk_impresora_equipo FOREIGN KEY (id_equipo)
        REFERENCES equipo (id_equipo)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Especificaciones si el equipo es dispositivo de red
CREATE TABLE dispositivo_red (
    id_equipo INT UNSIGNED NOT NULL,
    numero_puertos INT UNSIGNED NOT NULL,
    velocidad_maxima_mbps INT UNSIGNED NOT NULL,
    CONSTRAINT pk_dispositivo_red PRIMARY KEY (id_equipo),
    CONSTRAINT chk_red_puertos CHECK (numero_puertos > 0),
    CONSTRAINT chk_red_velocidad CHECK (velocidad_maxima_mbps > 0),
    CONSTRAINT fk_red_equipo FOREIGN KEY (id_equipo)
        REFERENCES equipo (id_equipo)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ==========================================
-- 2. SOLICITUDES, TÉCNICOS Y ACTIVIDADES
-- ==========================================

-- Solicitudes de servicio levantadas por los clientes
CREATE TABLE solicitud_mantenimiento (
    id_solicitud_mantenimiento INT UNSIGNED AUTO_INCREMENT,
    codigo_solicitud VARCHAR(10) NULL,
    fecha DATE NOT NULL,
    descripcion_problema TEXT NOT NULL,
    prioridad ENUM('Baja', 'Media', 'Alta') NOT NULL,
    estado ENUM('Registrada', 'Asignada', 'En proceso', 'Finalizada', 'Cancelada') NOT NULL DEFAULT 'Registrada',
    id_equipo INT UNSIGNED NOT NULL,
    CONSTRAINT pk_solicitud PRIMARY KEY (id_solicitud_mantenimiento),
    CONSTRAINT uq_solicitud_codigo UNIQUE (codigo_solicitud),
    CONSTRAINT fk_solicitud_equipo FOREIGN KEY (id_equipo)
        REFERENCES equipo (id_equipo)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Historial automático de cambios de estado de una solicitud
CREATE TABLE cambio_estado_solicitud (
    id_cambio_estado_solicitud INT UNSIGNED AUTO_INCREMENT,
    estado_anterior ENUM('Registrada', 'Asignada', 'En proceso', 'Finalizada', 'Cancelada') NOT NULL,
    estado_nuevo ENUM('Registrada', 'Asignada', 'En proceso', 'Finalizada', 'Cancelada') NOT NULL,
    fecha_cambio DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_solicitud_mantenimiento INT UNSIGNED NOT NULL,
    CONSTRAINT pk_cambio_estado PRIMARY KEY (id_cambio_estado_solicitud),
    CONSTRAINT chk_estados_distintos CHECK (estado_anterior <> estado_nuevo),
    CONSTRAINT fk_cambio_solicitud FOREIGN KEY (id_solicitud_mantenimiento)
        REFERENCES solicitud_mantenimiento (id_solicitud_mantenimiento)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Personal técnico y su supervisor directo
CREATE TABLE tecnico (
    id_tecnico INT UNSIGNED AUTO_INCREMENT,
    codigo_tecnico VARCHAR(10) NULL,
    nombre VARCHAR(150) NOT NULL,
    especialidad ENUM('Hardware', 'Software', 'Redes') NOT NULL,
    fecha_contratacion DATE NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    correo_electronico VARCHAR(100) NOT NULL,
    id_supervisor INT UNSIGNED NULL,
    CONSTRAINT pk_tecnico PRIMARY KEY (id_tecnico),
    CONSTRAINT uq_tecnico_codigo UNIQUE (codigo_tecnico),
    CONSTRAINT uq_tecnico_correo UNIQUE (correo_electronico),
    CONSTRAINT fk_tecnico_supervisor FOREIGN KEY (id_supervisor)
        REFERENCES tecnico (id_tecnico)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Técnicos asignados a cada solicitud
CREATE TABLE asignacion (
    id_asignacion INT UNSIGNED AUTO_INCREMENT,
    codigo_asignacion VARCHAR(10) NULL,
    responsabilidad VARCHAR(60) NOT NULL,
    horas_trabajadas DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    fecha_asignacion DATE NOT NULL,
    id_solicitud_mantenimiento INT UNSIGNED NOT NULL,
    id_tecnico INT UNSIGNED NOT NULL,
    CONSTRAINT pk_asignacion PRIMARY KEY (id_asignacion),
    CONSTRAINT uq_asignacion_codigo UNIQUE (codigo_asignacion),
    CONSTRAINT chk_horas_trabajadas CHECK (horas_trabajadas >= 0),
    CONSTRAINT fk_asignacion_solicitud FOREIGN KEY (id_solicitud_mantenimiento)
        REFERENCES solicitud_mantenimiento (id_solicitud_mantenimiento)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_asignacion_tecnico FOREIGN KEY (id_tecnico)
        REFERENCES tecnico (id_tecnico)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Revisiones hechas por un supervisor sobre una asignación
CREATE TABLE supervision (
    id_supervision INT UNSIGNED AUTO_INCREMENT,
    codigo_supervision VARCHAR(10) NULL,
    fecha_supervision DATE NOT NULL,
    resultado VARCHAR(100) NOT NULL,
    id_asignacion INT UNSIGNED NOT NULL,
    id_tecnico_revisor INT UNSIGNED NOT NULL,
    CONSTRAINT pk_supervision PRIMARY KEY (id_supervision),
    CONSTRAINT uq_supervision_codigo UNIQUE (codigo_supervision),
    CONSTRAINT fk_supervision_asignacion FOREIGN KEY (id_asignacion)
        REFERENCES asignacion (id_asignacion)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_supervision_revisor FOREIGN KEY (id_tecnico_revisor)
        REFERENCES tecnico (id_tecnico)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Catálogo de tipos de trabajo disponibles
CREATE TABLE actividad (
    id_actividad INT UNSIGNED AUTO_INCREMENT,
    codigo_actividad VARCHAR(10) NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT NOT NULL,
    costo_referencia DECIMAL(10,2) NOT NULL,
    CONSTRAINT pk_actividad PRIMARY KEY (id_actividad),
    CONSTRAINT uq_actividad_codigo UNIQUE (codigo_actividad),
    CONSTRAINT chk_actividad_costo CHECK (costo_referencia >= 0)
) ENGINE=InnoDB;

-- Trabajos específicos realizados dentro de una asignación
CREATE TABLE ejecucion_actividad (
    id_ejecucion_actividad INT UNSIGNED AUTO_INCREMENT,
    codigo_ejecucion VARCHAR(10) NULL,
    fecha DATE NOT NULL,
    observaciones TEXT NULL,
    tiempo_empleado DECIMAL(5,2) NOT NULL,
    costo_aplicado DECIMAL(10,2) NOT NULL,
    id_actividad INT UNSIGNED NOT NULL,
    id_asignacion INT UNSIGNED NOT NULL,
    CONSTRAINT pk_ejecucion_actividad PRIMARY KEY (id_ejecucion_actividad),
    CONSTRAINT uq_ejecucion_codigo UNIQUE (codigo_ejecucion),
    CONSTRAINT chk_ejecucion_tiempo CHECK (tiempo_empleado > 0),
    CONSTRAINT chk_ejecucion_costo CHECK (costo_aplicado >= 0),
    CONSTRAINT fk_ejecucion_actividad FOREIGN KEY (id_actividad)
        REFERENCES actividad (id_actividad)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ejecucion_asignacion FOREIGN KEY (id_asignacion)
        REFERENCES asignacion (id_asignacion)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Calificación del cliente al finalizar el servicio
CREATE TABLE evaluacion_servicio (
    id_evaluacion_servicio INT UNSIGNED AUTO_INCREMENT,
    codigo_evaluacion VARCHAR(10) NULL,
    fecha_evaluacion DATE NOT NULL,
    comentario TEXT NULL,
    calificacion TINYINT UNSIGNED NOT NULL,
    id_solicitud_mantenimiento INT UNSIGNED NOT NULL,
    CONSTRAINT pk_evaluacion PRIMARY KEY (id_evaluacion_servicio),
    CONSTRAINT uq_evaluacion_codigo UNIQUE (codigo_evaluacion),
    CONSTRAINT uq_evaluacion_solicitud UNIQUE (id_solicitud_mantenimiento),
    CONSTRAINT chk_calificacion_rango CHECK (calificacion BETWEEN 1 AND 5),
    CONSTRAINT fk_evaluacion_solicitud FOREIGN KEY (id_solicitud_mantenimiento)
        REFERENCES solicitud_mantenimiento (id_solicitud_mantenimiento)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ==========================================
-- 3. INVENTARIO DE REFACCIONES
-- ==========================================

-- Catálogo de piezas y refacciones
CREATE TABLE refaccion (
    codigo_refaccion VARCHAR(15) NOT NULL,
    descripcion VARCHAR(150) NOT NULL,
    precio_unitario_vigente DECIMAL(10,2) NOT NULL,
    existencia_inicial INT UNSIGNED NOT NULL DEFAULT 0,
    existencia_minima INT UNSIGNED NOT NULL DEFAULT 0,
    CONSTRAINT pk_refaccion PRIMARY KEY (codigo_refaccion),
    CONSTRAINT chk_refaccion_precio CHECK (precio_unitario_vigente >= 0)
) ENGINE=InnoDB;

-- Registro general de movimientos de inventario (entradas y salidas)
CREATE TABLE movimiento_refaccion (
    id_movimiento_refaccion INT UNSIGNED AUTO_INCREMENT,
    codigo_movimiento VARCHAR(10) NULL,
    fecha_movimiento DATE NOT NULL,
    cantidad_movimiento INT UNSIGNED NOT NULL,
    codigo_refaccion VARCHAR(15) NOT NULL,
    CONSTRAINT pk_movimiento_refaccion PRIMARY KEY (id_movimiento_refaccion),
    CONSTRAINT uq_movimiento_codigo UNIQUE (codigo_movimiento),
    CONSTRAINT chk_movimiento_cantidad CHECK (cantidad_movimiento > 0),
    CONSTRAINT fk_movimiento_refaccion FOREIGN KEY (codigo_refaccion)
        REFERENCES refaccion (codigo_refaccion)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Detalle cuando el movimiento es una compra o reposición de stock
CREATE TABLE entrada (
    id_entrada INT UNSIGNED AUTO_INCREMENT,
    motivo VARCHAR(150) NOT NULL,
    id_movimiento_refaccion INT UNSIGNED NOT NULL,
    CONSTRAINT pk_entrada PRIMARY KEY (id_entrada),
    CONSTRAINT uq_entrada_movimiento UNIQUE (id_movimiento_refaccion),
    CONSTRAINT fk_entrada_movimiento FOREIGN KEY (id_movimiento_refaccion)
        REFERENCES movimiento_refaccion (id_movimiento_refaccion)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Detalle cuando el movimiento es el uso de una pieza en una solicitud
CREATE TABLE consumo_refaccion (
    id_consumo_refaccion INT UNSIGNED AUTO_INCREMENT,
    codigo_consumo VARCHAR(10) NULL,
    precio_unitario_aplicado DECIMAL(10,2) NOT NULL,
    id_solicitud_mantenimiento INT UNSIGNED NOT NULL,
    id_movimiento_refaccion INT UNSIGNED NOT NULL,
    CONSTRAINT pk_consumo_refaccion PRIMARY KEY (id_consumo_refaccion),
    CONSTRAINT uq_consumo_codigo UNIQUE (codigo_consumo),
    CONSTRAINT uq_consumo_movimiento UNIQUE (id_movimiento_refaccion),
    CONSTRAINT chk_consumo_precio CHECK (precio_unitario_aplicado >= 0),
    CONSTRAINT fk_consumo_solicitud FOREIGN KEY (id_solicitud_mantenimiento)
        REFERENCES solicitud_mantenimiento (id_solicitud_mantenimiento)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_consumo_movimiento FOREIGN KEY (id_movimiento_refaccion)
        REFERENCES movimiento_refaccion (id_movimiento_refaccion)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ==========================================
-- 4. FACTURACIÓN Y PAGOS
-- ==========================================

-- Factura emitida por una solicitud terminada
CREATE TABLE factura (
    id_factura INT UNSIGNED AUTO_INCREMENT,
    codigo_factura VARCHAR(10) NULL,
    folio_unico VARCHAR(30) NOT NULL,
    fecha_emision DATE NOT NULL,
    impuestos DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    id_solicitud_mantenimiento INT UNSIGNED NOT NULL,
    CONSTRAINT pk_factura PRIMARY KEY (id_factura),
    CONSTRAINT uq_factura_codigo UNIQUE (codigo_factura),
    CONSTRAINT uq_factura_folio UNIQUE (folio_unico),
    CONSTRAINT uq_factura_solicitud UNIQUE (id_solicitud_mantenimiento),
    CONSTRAINT chk_factura_impuestos CHECK (impuestos >= 0),
    CONSTRAINT fk_factura_solicitud FOREIGN KEY (id_solicitud_mantenimiento)
        REFERENCES solicitud_mantenimiento (id_solicitud_mantenimiento)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Renglones o conceptos individuales de cada factura
CREATE TABLE concepto_cobrado (
    id_factura INT UNSIGNED NOT NULL,
    numero_concepto INT UNSIGNED NOT NULL,
    descripcion VARCHAR(200) NOT NULL,
    cantidad INT UNSIGNED NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    CONSTRAINT pk_concepto_cobrado PRIMARY KEY (id_factura, numero_concepto),
    CONSTRAINT chk_concepto_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_concepto_precio CHECK (precio_unitario >= 0),
    CONSTRAINT fk_concepto_factura FOREIGN KEY (id_factura)
        REFERENCES factura (id_factura)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Vincula un renglón de factura con la actividad realizada
CREATE TABLE cobro_actividad (
    id_cobro_actividad INT UNSIGNED AUTO_INCREMENT,
    id_factura INT UNSIGNED NOT NULL,
    numero_concepto INT UNSIGNED NOT NULL,
    id_ejecucion_actividad INT UNSIGNED NOT NULL,
    CONSTRAINT pk_cobro_actividad PRIMARY KEY (id_cobro_actividad),
    CONSTRAINT uq_cobro_act_concepto UNIQUE (id_factura, numero_concepto),
    CONSTRAINT uq_cobro_act_ejecucion UNIQUE (id_ejecucion_actividad),
    CONSTRAINT fk_cobro_act_concepto FOREIGN KEY (id_factura, numero_concepto)
        REFERENCES concepto_cobrado (id_factura, numero_concepto)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_cobro_act_ejecucion FOREIGN KEY (id_ejecucion_actividad)
        REFERENCES ejecucion_actividad (id_ejecucion_actividad)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Vincula un renglón de factura con la refacción consumida
CREATE TABLE cobro_refaccion (
    id_cobro_refaccion INT UNSIGNED AUTO_INCREMENT,
    id_factura INT UNSIGNED NOT NULL,
    numero_concepto INT UNSIGNED NOT NULL,
    id_consumo_refaccion INT UNSIGNED NOT NULL,
    CONSTRAINT pk_cobro_refaccion PRIMARY KEY (id_cobro_refaccion),
    CONSTRAINT uq_cobro_ref_concepto UNIQUE (id_factura, numero_concepto),
    CONSTRAINT uq_cobro_ref_consumo UNIQUE (id_consumo_refaccion),
    CONSTRAINT fk_cobro_ref_concepto FOREIGN KEY (id_factura, numero_concepto)
        REFERENCES concepto_cobrado (id_factura, numero_concepto)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_cobro_ref_consumo FOREIGN KEY (id_consumo_refaccion)
        REFERENCES consumo_refaccion (id_consumo_refaccion)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Vincula un renglón de factura con un cargo extra justificado
CREATE TABLE cargo_adicional (
    id_cargo_adicional INT UNSIGNED AUTO_INCREMENT,
    justificacion TEXT NOT NULL,
    id_factura INT UNSIGNED NOT NULL,
    numero_concepto INT UNSIGNED NOT NULL,
    CONSTRAINT pk_cargo_adicional PRIMARY KEY (id_cargo_adicional),
    CONSTRAINT uq_cargo_concepto UNIQUE (id_factura, numero_concepto),
    CONSTRAINT fk_cargo_concepto FOREIGN KEY (id_factura, numero_concepto)
        REFERENCES concepto_cobrado (id_factura, numero_concepto)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Pagos o abonos realizados por el cliente a una factura
CREATE TABLE pago (
    id_pago INT UNSIGNED AUTO_INCREMENT,
    codigo_pago VARCHAR(10) NULL,
    fecha_pago DATE NOT NULL,
    importe DECIMAL(10,2) NOT NULL,
    metodo_pago ENUM('Efectivo', 'Transferencia', 'Tarjeta') NOT NULL,
    referencia VARCHAR(50) NOT NULL,
    id_factura INT UNSIGNED NOT NULL,
    CONSTRAINT pk_pago PRIMARY KEY (id_pago),
    CONSTRAINT uq_pago_codigo UNIQUE (codigo_pago),
    CONSTRAINT chk_pago_importe CHECK (importe > 0),
    CONSTRAINT fk_pago_factura FOREIGN KEY (id_factura)
        REFERENCES factura (id_factura)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

DELIMITER $$
CREATE TRIGGER tecnico_validar_supervisor_insert
AFTER INSERT ON tecnico FOR EACH ROW
BEGIN
    IF NEW.id_supervisor = NEW.id_tecnico THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un técnico no puede supervisarse a sí mismo';
    END IF;
END$$

CREATE TRIGGER tecnico_validar_supervisor_update
BEFORE UPDATE ON tecnico FOR EACH ROW
BEGIN
    IF NEW.id_supervisor = NEW.id_tecnico THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un técnico no puede supervisarse a sí mismo';
    END IF;
END$$
DELIMITER ;
