-- Script 04: Vistas de negocio e índices secundarios (TecnoGestión)
USE SupremeDatabase;

-- ==========================================
-- 1. VISTAS DE NEGOCIO (INDEPENDIENTES)
-- ==========================================

-- Vista 1: Reporte de desempeño, carga de trabajo y calidad por técnico
CREATE OR REPLACE VIEW v_desempeno_tecnicos AS
SELECT t.id_tecnico,
       t.codigo_tecnico,
       t.nombre AS tecnico,
       t.especialidad,
       COALESCE(sup.nombre, 'Sin supervisor directo') AS supervisor,
       COUNT(DISTINCT a.id_solicitud_mantenimiento) AS solicitudes_atendidas,
       COALESCE(SUM(a.horas_trabajadas), 0.00) AS total_horas_asignadas,
       COUNT(DISTINCT rev.id_supervision) AS total_supervisiones,
       ROUND(AVG(ev.calificacion), 2) AS calificacion_promedio_clientes
FROM tecnico t
LEFT JOIN tecnico sup
    ON t.id_supervisor = sup.id_tecnico
LEFT JOIN asignacion a
    ON t.id_tecnico = a.id_tecnico
LEFT JOIN supervision rev
    ON a.id_asignacion = rev.id_asignacion
LEFT JOIN evaluacion_servicio ev
    ON a.id_solicitud_mantenimiento = ev.id_solicitud_mantenimiento
GROUP BY t.id_tecnico,
         t.codigo_tecnico,
         t.nombre,
         t.especialidad,
         sup.nombre;

-- Vista 2: Catálogo unificado de clientes (particulares/organizaciones) y sus equipos
CREATE OR REPLACE VIEW v_directorio_equipos_clientes AS
SELECT c.id_cliente,
       c.codigo_cliente,
       CASE
           WHEN cp.id_cliente IS NOT NULL THEN 'Particular'
           ELSE 'Organización'
       END AS tipo_cliente,
       COALESCE(cp.nombre_completo, o.razon_social) AS nombre_o_razon_social,
       COALESCE(cp.curp, o.rfc) AS curp_o_rfc,
       c.telefono,
       c.correo_electronico,
       e.id_equipo,
       e.codigo_equipo,
       e.numero_serie,
       CASE
           WHEN comp.id_equipo IS NOT NULL THEN 'Computadora'
           WHEN imp.id_equipo IS NOT NULL THEN 'Impresora'
           ELSE 'Dispositivo de red'
       END AS categoria_equipo,
       e.marca,
       e.modelo,
       e.estado_actual,
       CASE
           WHEN comp.id_equipo IS NOT NULL THEN CONCAT(comp.procesador, ' | ', comp.memoria_ram_gb, ' GB RAM | ', comp.capacidad_almacenamiento_gb, ' GB')
           WHEN imp.id_equipo IS NOT NULL THEN CONCAT(imp.tecnologia_impresion, ' (', imp.tipo_conexion, ')')
           ELSE CONCAT(dr.numero_puertos, ' puertos | ', dr.velocidad_maxima_mbps, ' Mbps')
       END AS especificaciones
FROM cliente c
LEFT JOIN cliente_particular cp
    ON c.id_cliente = cp.id_cliente
LEFT JOIN organizacion o
    ON c.id_cliente = o.id_cliente
INNER JOIN equipo e
    ON c.id_cliente = e.id_cliente
LEFT JOIN computadora comp
    ON e.id_equipo = comp.id_equipo
LEFT JOIN impresora imp
    ON e.id_equipo = imp.id_equipo
LEFT JOIN dispositivo_red dr
    ON e.id_equipo = dr.id_equipo;

-- Vista 3: Estado financiero de facturas emitidas (subtotal, total, abonos y estatus real)
CREATE OR REPLACE VIEW v_estado_cuenta_facturas AS
SELECT f.id_factura,
       f.folio_unico,
       f.fecha_emision,
       s.codigo_solicitud,
       COALESCE(cp.nombre_completo, o.razon_social) AS cliente,
       COALESCE(conc.subtotal, 0.00) AS subtotal,
       f.impuestos,
       COALESCE(conc.subtotal, 0.00) + f.impuestos AS total_facturado,
       COALESCE(pag.total_pagado, 0.00) AS total_pagado,
       (COALESCE(conc.subtotal, 0.00) + f.impuestos) - COALESCE(pag.total_pagado, 0.00) AS saldo_pendiente,
       CASE
           WHEN COALESCE(pag.total_pagado, 0.00) = 0 THEN 'Pendiente'
           WHEN COALESCE(pag.total_pagado, 0.00) < (COALESCE(conc.subtotal, 0.00) + f.impuestos) THEN 'Parcialmente pagada'
           ELSE 'Liquidada'
       END AS estado_pago
FROM factura f
INNER JOIN solicitud_mantenimiento s
    ON f.id_solicitud_mantenimiento = s.id_solicitud_mantenimiento
INNER JOIN equipo e
    ON s.id_equipo = e.id_equipo
INNER JOIN cliente c
    ON e.id_cliente = c.id_cliente
LEFT JOIN cliente_particular cp
    ON c.id_cliente = cp.id_cliente
LEFT JOIN organizacion o
    ON c.id_cliente = o.id_cliente
LEFT JOIN (
    SELECT id_factura,
           SUM(cantidad * precio_unitario) AS subtotal
    FROM concepto_cobrado
    GROUP BY id_factura
) conc ON f.id_factura = conc.id_factura
LEFT JOIN (
    SELECT id_factura,
           SUM(importe) AS total_pagado
    FROM pago
    GROUP BY id_factura
) pag ON f.id_factura = pag.id_factura;

-- ==========================================
-- 2. ÍNDICES SECUNDARIOS
-- ==========================================

-- Índice 1: Optimiza el filtrado de solicitudes abiertas por estado y nivel de prioridad
CREATE INDEX idx_solicitud_estado_prioridad
    ON solicitud_mantenimiento (estado, prioridad);

-- Índice 2: Acelera los cortes financieros e ingresos agrupados por fecha de pago
CREATE INDEX idx_pago_fecha
    ON pago (fecha_pago);

-- Índice 3: Acelera las búsquedas de equipos activos o en mantenimiento por marca
CREATE INDEX idx_equipo_estado_marca
    ON equipo (estado_actual, marca);

-- ==========================================
-- 3. DEMOSTRACIÓN DE LAS VISTAS
-- ==========================================

SELECT * FROM v_desempeno_tecnicos;
SELECT * FROM v_directorio_equipos_clientes;
SELECT * FROM v_estado_cuenta_facturas;