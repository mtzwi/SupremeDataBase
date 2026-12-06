-- ============================================================
-- TecnoGestion - SupremeDatabase
-- Script 03: Consultas SQL
-- ============================================================

USE SupremeDatabase;

-- ============================================================
-- Consulta 1. Clientes y equipos
-- Mostrar los clientes y los equipos que tienen registrados.
-- ============================================================

SELECT id_cliente, codigo_cliente, id_equipo, codigo_equipo,
       marca, modelo, fecha_adquisicion
FROM equipo
NATURAL JOIN cliente;

-- ============================================================
-- Consulta 2. Solicitudes de mantenimiento activas
-- Mostrar las solicitudes registradas, asignadas o en proceso.
-- ============================================================

SELECT *
FROM solicitud_mantenimiento
WHERE estado = 'Registrada'
   OR estado = 'Asignada'
   OR estado = 'En proceso';

-- ============================================================
-- Consulta 3. Asignaciones de tecnicos
-- Identificar los tecnicos que tienen solicitudes asignadas y
-- mostrar la cantidad de solicitudes distintas en que participan.
-- ============================================================

SELECT tecnico.id_tecnico, tecnico.nombre,
       COUNT(DISTINCT asignacion.id_solicitud_mantenimiento) AS cantidad_solicitudes
FROM tecnico
INNER JOIN asignacion
    ON tecnico.id_tecnico = asignacion.id_tecnico
GROUP BY tecnico.id_tecnico, tecnico.nombre;

-- ============================================================
-- Consulta 4. Historial de mantenimiento
-- Obtener el historial de un equipo, incluyendo solicitudes,
-- actividades realizadas, fechas y tecnicos participantes.
-- Equipo de ejemplo: id_equipo = 1.
-- ============================================================

SELECT s.codigo_solicitud, s.fecha, s.descripcion_problema,
       a.nombre AS actividad,
       ea.fecha AS fecha_actividad,
       t.nombre AS tecnico
FROM solicitud_mantenimiento s
LEFT JOIN asignacion asi
    ON s.id_solicitud_mantenimiento = asi.id_solicitud_mantenimiento
LEFT JOIN tecnico t
    ON asi.id_tecnico = t.id_tecnico
LEFT JOIN ejecucion_actividad ea
    ON asi.id_asignacion = ea.id_asignacion
LEFT JOIN actividad a
    ON ea.id_actividad = a.id_actividad
WHERE s.id_equipo = 1;

-- ============================================================
-- Consulta 5. Existencias de refacciones
-- Identificar las refacciones con existencias disponibles
-- inferiores al minimo recomendado.
-- Fecha de corte: fecha actual (CURDATE()).
-- ============================================================

SELECT r.codigo_refaccion,
       r.descripcion,
       r.existencia_minima,
       r.existencia_inicial
       + SUM(IF(e.id_entrada IS NOT NULL, m.cantidad_movimiento, 0))
       - SUM(IF(c.id_consumo_refaccion IS NOT NULL, m.cantidad_movimiento, 0))
       AS existencia_disponible
FROM refaccion r
LEFT JOIN movimiento_refaccion m
    ON r.codigo_refaccion = m.codigo_refaccion
    AND m.fecha_movimiento <= CURDATE()
LEFT JOIN entrada e
    ON m.id_movimiento_refaccion = e.id_movimiento_refaccion
LEFT JOIN consumo_refaccion c
    ON m.id_movimiento_refaccion = c.id_movimiento_refaccion
GROUP BY r.codigo_refaccion, r.descripcion,
         r.existencia_inicial, r.existencia_minima
HAVING existencia_disponible < r.existencia_minima;

-- ============================================================
-- Consulta 6. Costos de mantenimiento
-- Calcular por solicitud los costos acumulados de actividades
-- y refacciones consumidas, mostrando ambos conceptos y su suma.
-- ============================================================

SELECT s.id_solicitud_mantenimiento,
       s.codigo_solicitud,
       IFNULL(a.costo_actividades, 0) AS costo_actividades,
       IFNULL(r.costo_refacciones, 0) AS costo_refacciones,
       IFNULL(a.costo_actividades, 0) +
       IFNULL(r.costo_refacciones, 0) AS costo_total
FROM solicitud_mantenimiento s
LEFT JOIN (
    SELECT id_solicitud_mantenimiento,
           SUM(costo_aplicado) AS costo_actividades
    FROM asignacion
    NATURAL JOIN ejecucion_actividad
    GROUP BY id_solicitud_mantenimiento
) a ON s.id_solicitud_mantenimiento = a.id_solicitud_mantenimiento
LEFT JOIN (
    SELECT id_solicitud_mantenimiento,
           SUM(cantidad_movimiento * precio_unitario_aplicado)
           AS costo_refacciones
    FROM consumo_refaccion
    NATURAL JOIN movimiento_refaccion
    GROUP BY id_solicitud_mantenimiento
) r ON s.id_solicitud_mantenimiento = r.id_solicitud_mantenimiento;

-- ============================================================
-- Consulta 7. Clientes con multiples solicitudes
-- Identificar los clientes con mas de dos solicitudes y mostrar
-- la cantidad correspondiente, independientemente de su estado.
-- ============================================================

SELECT id_cliente, codigo_cliente,
       COUNT(id_solicitud_mantenimiento) AS cantidad_solicitudes
FROM cliente
NATURAL JOIN equipo
NATURAL JOIN solicitud_mantenimiento
GROUP BY id_cliente, codigo_cliente
HAVING COUNT(id_solicitud_mantenimiento) > 2;

-- ============================================================
-- Consulta 8. Facturas con saldo pendiente
-- Mostrar el cliente, folio, total facturado, pagos acumulados
-- y saldo pendiente de las facturas no liquidadas.
-- ============================================================

SELECT COALESCE(nombre_completo, razon_social) AS cliente,
       folio_unico,
       subtotal + impuestos AS total_facturado,
       IFNULL(pagos_acumulados, 0) AS pagos_acumulados,
       subtotal + impuestos - IFNULL(pagos_acumulados, 0)
           AS saldo_pendiente
FROM factura
NATURAL JOIN solicitud_mantenimiento
NATURAL JOIN equipo
NATURAL JOIN cliente
NATURAL LEFT JOIN cliente_particular
NATURAL LEFT JOIN organizacion
NATURAL JOIN (
    SELECT id_factura,
           SUM(cantidad * precio_unitario) AS subtotal
    FROM concepto_cobrado
    GROUP BY id_factura
) conceptos
NATURAL LEFT JOIN (
    SELECT id_factura,
           SUM(importe) AS pagos_acumulados
    FROM pago
    GROUP BY id_factura
) pagos
HAVING saldo_pendiente > 0;

-- ============================================================
-- Consulta 9. Equipos sin solicitudes
-- Identificar los equipos registrados que no tienen ninguna
-- solicitud de mantenimiento.
-- ============================================================

SELECT *
FROM equipo
WHERE NOT EXISTS (
    SELECT *
    FROM solicitud_mantenimiento
    WHERE solicitud_mantenimiento.id_equipo = equipo.id_equipo
);

-- ============================================================
-- Consulta 10. Ingresos mensuales
-- Obtener los ingresos agrupados por anio y mes, considerando
-- los pagos registrados y ordenando los resultados por fecha.
-- ============================================================

SELECT YEAR(fecha_pago) AS anio,
       MONTH(fecha_pago) AS mes,
       SUM(importe) AS ingresos_mensuales
FROM pago
GROUP BY YEAR(fecha_pago), MONTH(fecha_pago)
ORDER BY anio, mes;
