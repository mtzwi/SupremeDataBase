USE SupremeDatabase;

INSERT INTO cliente (id_cliente, codigo_cliente, telefono, fecha_registro, domicilio, correo_electronico) VALUES
    (1, 'C01', '2281000001', '2026-08-03', 'Colonia Centro 12, Xalapa', 'cliente1@ejemplo.mx'),
    (2, 'C02', '2281000002', '2026-08-04', 'Colonia Centro 24, Xalapa', 'cliente2@ejemplo.mx'),
    (3, 'C03', '2281000003', '2026-08-05', 'Colonia Centro 36, Xalapa', 'cliente3@ejemplo.mx'),
    (4, 'C04', '2281000004', '2026-08-06', 'Colonia Centro 48, Xalapa', 'cliente4@ejemplo.mx'),
    (5, 'C05', '2281000005', '2026-08-07', 'Colonia Centro 60, Xalapa', 'cliente5@ejemplo.mx'),
    (6, 'C06', '2281000006', '2026-08-08', 'Colonia Centro 72, Xalapa', 'cliente6@ejemplo.mx'),
    (7, 'C07', '2281000007', '2026-08-09', 'Colonia Centro 84, Xalapa', 'cliente7@ejemplo.mx'),
    (8, 'C08', '2281000008', '2026-08-10', 'Colonia Centro 96, Xalapa', 'cliente8@ejemplo.mx'),
    (9, 'C09', '2281000009', '2026-08-11', 'Colonia Centro 108, Xalapa', 'cliente9@ejemplo.mx'),
    (10, 'C10', '2281000010', '2026-08-12', 'Colonia Centro 120, Xalapa', 'cliente10@ejemplo.mx');

INSERT INTO cliente_particular (id_cliente, nombre_completo, curp) VALUES
    (1, 'Ana López Cruz', 'LOCA900101MVZPRN01'),
    (2, 'Luis Pérez Mora', 'PEML920315HVZRRS02'),
    (4, 'María Soto Ruiz', 'SORM880711MVZTZR03'),
    (6, 'Jorge Díaz Lara', 'DILJ950420HVZZRR04'),
    (8, 'Elena Torres Vega', 'TOVE930908MVZRRN05'),
    (10, 'Raúl García Solís', 'GASR870112HVZRLL06');

INSERT INTO organizacion (id_cliente, razon_social, rfc, nombre_representante) VALUES
    (3, 'Instituto Horizonte', 'IHO190201AB1', 'Representante 3'),
    (5, 'Comercial Delta', 'CDE210510CD2', 'Representante 5'),
    (7, 'Biblioteca Central', 'BCE180920EF3', 'Representante 7'),
    (9, 'Consultora Norte', 'CNO200603GH4', 'Representante 9');

INSERT INTO equipo (id_equipo, codigo_equipo, numero_serie, marca, modelo, fecha_adquisicion, estado_actual, id_cliente) VALUES
    (1, 'E01', 'SN-TG-0001', 'Dell', 'Modelo-01', '2022-03-12', 'Activo', 1),
    (2, 'E02', 'SN-TG-0002', 'HP', 'Modelo-02', '2023-03-12', 'Activo', 2),
    (3, 'E03', 'SN-TG-0003', 'Cisco', 'Modelo-03', '2024-03-12', 'Activo', 3),
    (4, 'E04', 'SN-TG-0004', 'Lenovo', 'Modelo-04', '2021-03-12', 'Activo', 4),
    (5, 'E05', 'SN-TG-0005', 'Epson', 'Modelo-05', '2022-03-12', 'Activo', 5),
    (6, 'E06', 'SN-TG-0006', 'Dell', 'Modelo-06', '2023-03-12', 'Activo', 6),
    (7, 'E07', 'SN-TG-0007', 'HP', 'Modelo-07', '2024-03-12', 'Activo', 7),
    (8, 'E08', 'SN-TG-0008', 'Cisco', 'Modelo-08', '2021-03-12', 'Activo', 8),
    (9, 'E09', 'SN-TG-0009', 'Lenovo', 'Modelo-09', '2022-03-12', 'Activo', 9),
    (10, 'E10', 'SN-TG-0010', 'Epson', 'Modelo-10', '2023-03-12', 'Activo', 10),
    (11, 'E11', 'SN-TG-0011', 'Dell', 'Modelo-11', '2024-03-12', 'Activo', 1),
    (12, 'E12', 'SN-TG-0012', 'HP', 'Modelo-12', '2021-03-12', 'Activo', 2),
    (13, 'E13', 'SN-TG-0013', 'Cisco', 'Modelo-13', '2022-03-12', 'Activo', 3),
    (14, 'E14', 'SN-TG-0014', 'Lenovo', 'Modelo-14', '2023-03-12', 'Activo', 4),
    (15, 'E15', 'SN-TG-0015', 'Epson', 'Modelo-15', '2024-03-12', 'Activo', 5);

INSERT INTO computadora (id_equipo, procesador, memoria_ram_gb, capacidad_almacenamiento_gb) VALUES
    (1, 'Intel Core i5', 16, 512),
    (4, 'Intel Core i7', 16, 512),
    (7, 'Intel Core i5', 16, 512),
    (10, 'Intel Core i7', 16, 512),
    (13, 'Intel Core i5', 16, 512);

INSERT INTO impresora (id_equipo, tecnologia_impresion, tipo_conexion) VALUES
    (2, 'Láser', 'USB/WiFi'),
    (5, 'Láser', 'USB/WiFi'),
    (8, 'Láser', 'USB/WiFi'),
    (11, 'Láser', 'USB/WiFi'),
    (14, 'Láser', 'USB/WiFi');

INSERT INTO dispositivo_red (id_equipo, numero_puertos, velocidad_maxima_mbps) VALUES
    (3, 8, 1000),
    (6, 16, 100),
    (9, 8, 1000),
    (12, 16, 100),
    (15, 8, 1000);

INSERT INTO tecnico (id_tecnico, codigo_tecnico, nombre, especialidad, fecha_contratacion, telefono, correo_electronico, id_supervisor) VALUES
    (1, 'T01', 'Sofía Ramírez', 'Software', '2024-02-15', '2282000001', 'tecnico1@ejemplo.mx', NULL),
    (2, 'T02', 'Carlos Méndez', 'Redes', '2024-03-15', '2282000002', 'tecnico2@ejemplo.mx', NULL),
    (3, 'T03', 'Daniela Ortiz', 'Hardware', '2024-04-15', '2282000003', 'tecnico3@ejemplo.mx', 1),
    (4, 'T04', 'Pablo Herrera', 'Software', '2024-05-15', '2282000004', 'tecnico4@ejemplo.mx', 1),
    (5, 'T05', 'Lucía Castro', 'Redes', '2024-06-15', '2282000005', 'tecnico5@ejemplo.mx', 1),
    (6, 'T06', 'Miguel Fuentes', 'Hardware', '2024-07-15', '2282000006', 'tecnico6@ejemplo.mx', 1);

INSERT INTO actividad (id_actividad, codigo_actividad, nombre, descripcion, costo_referencia) VALUES
    (1, 'A01', 'Diagnóstico', 'Inspección inicial', 250),
    (2, 'A02', 'Limpieza', 'Limpieza preventiva', 180),
    (3, 'A03', 'Cambio de componente', 'Sustitución de piezas', 350),
    (4, 'A04', 'Instalación de software', 'Configuración de programas', 300),
    (5, 'A05', 'Configuración de red', 'Configuración de conectividad', 420),
    (6, 'A06', 'Pruebas finales', 'Validación de funcionamiento', 150);

INSERT INTO solicitud_mantenimiento (id_solicitud_mantenimiento, codigo_solicitud, fecha, descripcion_problema, prioridad, estado, id_equipo) VALUES
    (1, 'S01', '2026-09-02', 'Incidencia técnica 1', 'Media', 'Finalizada', 1),
    (2, 'S02', '2026-09-03', 'Incidencia técnica 2', 'Alta', 'Finalizada', 2),
    (3, 'S03', '2026-09-04', 'Incidencia técnica 3', 'Baja', 'Finalizada', 3),
    (4, 'S04', '2026-09-05', 'Incidencia técnica 4', 'Media', 'Finalizada', 4),
    (5, 'S05', '2026-09-06', 'Incidencia técnica 5', 'Alta', 'Finalizada', 5),
    (6, 'S06', '2026-09-07', 'Incidencia técnica 6', 'Baja', 'Finalizada', 6),
    (7, 'S07', '2026-09-08', 'Incidencia técnica 7', 'Media', 'Finalizada', 7),
    (8, 'S08', '2026-09-09', 'Incidencia técnica 8', 'Alta', 'Finalizada', 8),
    (9, 'S09', '2026-09-10', 'Incidencia técnica 9', 'Baja', 'Finalizada', 9),
    (10, 'S10', '2026-09-11', 'Incidencia técnica 10', 'Media', 'Finalizada', 10),
    (11, 'S11', '2026-09-12', 'Incidencia técnica 11', 'Alta', 'Finalizada', 11),
    (12, 'S12', '2026-09-13', 'Incidencia técnica 12', 'Baja', 'Finalizada', 12),
    (13, 'S13', '2026-09-14', 'Incidencia técnica 13', 'Media', 'En proceso', 13),
    (14, 'S14', '2026-09-15', 'Incidencia técnica 14', 'Alta', 'En proceso', 14),
    (15, 'S15', '2026-09-16', 'Incidencia técnica 15', 'Baja', 'En proceso', 1),
    (16, 'S16', '2026-09-17', 'Incidencia técnica 16', 'Media', 'En proceso', 2),
    (17, 'S17', '2026-09-18', 'Incidencia técnica 17', 'Alta', 'Asignada', 3),
    (18, 'S18', '2026-09-19', 'Incidencia técnica 18', 'Baja', 'Asignada', 4),
    (19, 'S19', '2026-09-20', 'Incidencia técnica 19', 'Media', 'Registrada', 5),
    (20, 'S20', '2026-09-21', 'Incidencia técnica 20', 'Alta', 'Cancelada', 6);

INSERT INTO asignacion (id_asignacion, codigo_asignacion, responsabilidad, horas_trabajadas, fecha_asignacion, id_solicitud_mantenimiento, id_tecnico) VALUES
    (1, 'AS01', 'Responsable', 1.5, '2026-09-03', 1, 1),
    (2, 'AS02', 'Responsable', 2, '2026-09-04', 2, 2),
    (3, 'AS03', 'Responsable', 2.5, '2026-09-05', 3, 3),
    (4, 'AS04', 'Responsable', 3, '2026-09-06', 4, 4),
    (5, 'AS05', 'Responsable', 1, '2026-09-07', 5, 5),
    (6, 'AS06', 'Responsable', 1.5, '2026-09-08', 6, 6),
    (7, 'AS07', 'Responsable', 2, '2026-09-09', 7, 1),
    (8, 'AS08', 'Responsable', 2.5, '2026-09-10', 8, 2),
    (9, 'AS09', 'Responsable', 3, '2026-09-11', 9, 3),
    (10, 'AS10', 'Responsable', 1, '2026-09-12', 10, 4),
    (11, 'AS11', 'Responsable', 1.5, '2026-09-13', 11, 5),
    (12, 'AS12', 'Responsable', 2, '2026-09-14', 12, 6),
    (13, 'AS13', 'Responsable', 2.5, '2026-09-15', 13, 1),
    (14, 'AS14', 'Responsable', 3, '2026-09-16', 14, 2),
    (15, 'AS15', 'Responsable', 1, '2026-09-17', 15, 3),
    (16, 'AS16', 'Responsable', 1.5, '2026-09-18', 16, 4),
    (17, 'AS17', 'Responsable', 2, '2026-09-19', 17, 5),
    (18, 'AS18', 'Responsable', 2.5, '2026-09-20', 18, 6),
    (19, 'AS19', 'Apoyo', 3, '2026-09-03', 1, 1),
    (20, 'AS20', 'Apoyo', 1, '2026-09-04', 2, 2),
    (21, 'AS21', 'Apoyo', 1.5, '2026-09-05', 3, 3),
    (22, 'AS22', 'Apoyo', 2, '2026-09-06', 4, 4),
    (23, 'AS23', 'Apoyo', 2.5, '2026-09-07', 5, 5),
    (24, 'AS24', 'Apoyo', 3, '2026-09-08', 6, 6),
    (25, 'AS25', 'Apoyo', 1, '2026-09-09', 7, 1);

INSERT INTO ejecucion_actividad (id_ejecucion_actividad, codigo_ejecucion, fecha, observaciones, tiempo_empleado, costo_aplicado, id_actividad, id_asignacion) VALUES
    (1, 'EX01', '2026-10-02', 'Actividad documentada 1', 1, 250, 1, 1),
    (2, 'EX02', '2026-10-03', 'Actividad documentada 2', 1.5, 180, 2, 2),
    (3, 'EX03', '2026-10-04', 'Actividad documentada 3', 2, 350, 3, 3),
    (4, 'EX04', '2026-10-05', 'Actividad documentada 4', 0.5, 300, 4, 4),
    (5, 'EX05', '2026-10-06', 'Actividad documentada 5', 1, 420, 5, 5),
    (6, 'EX06', '2026-10-07', 'Actividad documentada 6', 1.5, 150, 6, 6),
    (7, 'EX07', '2026-10-08', 'Actividad documentada 7', 2, 250, 1, 7),
    (8, 'EX08', '2026-10-09', 'Actividad documentada 8', 0.5, 180, 2, 8),
    (9, 'EX09', '2026-10-02', 'Actividad documentada 9', 1, 350, 3, 9),
    (10, 'EX10', '2026-10-03', 'Actividad documentada 10', 1.5, 300, 4, 10),
    (11, 'EX11', '2026-10-04', 'Actividad documentada 11', 2, 420, 5, 11),
    (12, 'EX12', '2026-10-05', 'Actividad documentada 12', 0.5, 150, 6, 12),
    (13, 'EX13', '2026-10-14', 'Actividad documentada 13', 1, 250, 1, 13),
    (14, 'EX14', '2026-10-15', 'Actividad documentada 14', 1.5, 180, 2, 14),
    (15, 'EX15', '2026-10-16', 'Actividad documentada 15', 2, 350, 3, 15),
    (16, 'EX16', '2026-10-17', 'Actividad documentada 16', 0.5, 300, 4, 16),
    (17, 'EX17', '2026-10-18', 'Actividad documentada 17', 1, 420, 5, 13),
    (18, 'EX18', '2026-10-19', 'Actividad documentada 18', 1.5, 150, 6, 14),
    (19, 'EX19', '2026-10-04', 'Actividad documentada 19', 2, 250, 1, 19),
    (20, 'EX20', '2026-10-05', 'Actividad documentada 20', 0.5, 180, 2, 20),
    (21, 'EX21', '2026-10-06', 'Actividad documentada 21', 1, 350, 3, 21),
    (22, 'EX22', '2026-10-07', 'Actividad documentada 22', 1.5, 300, 4, 22),
    (23, 'EX23', '2026-10-08', 'Actividad documentada 23', 2, 420, 5, 23),
    (24, 'EX24', '2026-10-09', 'Actividad documentada 24', 0.5, 150, 6, 24),
    (25, 'EX25', '2026-10-02', 'Actividad documentada 25', 1, 250, 1, 25),
    (26, 'EX26', '2026-10-03', 'Actividad documentada 26', 1.5, 180, 2, 1),
    (27, 'EX27', '2026-10-04', 'Actividad documentada 27', 2, 350, 3, 2),
    (28, 'EX28', '2026-10-05', 'Actividad documentada 28', 0.5, 300, 4, 3),
    (29, 'EX29', '2026-10-06', 'Actividad documentada 29', 1, 420, 5, 4),
    (30, 'EX30', '2026-10-07', 'Actividad documentada 30', 1.5, 150, 6, 5);

INSERT INTO supervision (id_supervision, codigo_supervision, fecha_supervision, resultado, id_asignacion, id_tecnico_revisor) VALUES
    (1, 'RV01', '2026-10-27', 'Aprobada', 1, 2),
    (2, 'RV02', '2026-10-27', 'Corrección solicitada', 3, 1),
    (3, 'RV03', '2026-10-27', 'Aprobada', 3, 2),
    (4, 'RV04', '2026-10-27', 'Aprobada', 5, 1);

INSERT INTO evaluacion_servicio (id_evaluacion_servicio, codigo_evaluacion, fecha_evaluacion, comentario, calificacion, id_solicitud_mantenimiento) VALUES
    (1, 'EV01', '2026-10-26', 'Opinión del servicio 1', 2, 1),
    (2, 'EV02', '2026-10-26', 'Opinión del servicio 2', 3, 2),
    (3, 'EV03', '2026-10-26', 'Opinión del servicio 3', 4, 3),
    (4, 'EV04', '2026-10-26', 'Opinión del servicio 4', 5, 4),
    (5, 'EV05', '2026-10-26', 'Opinión del servicio 5', 1, 5),
    (6, 'EV06', '2026-10-26', 'Opinión del servicio 6', 2, 6),
    (7, 'EV07', '2026-10-26', 'Opinión del servicio 7', 3, 7),
    (8, 'EV08', '2026-10-26', 'Opinión del servicio 8', 4, 8);

INSERT INTO refaccion (codigo_refaccion, descripcion, precio_unitario_vigente, existencia_inicial, existencia_minima) VALUES
    ('R01', 'Memoria RAM 8GB', 420, 8, 3),
    ('R02', 'SSD 480GB', 780, 4, 5),
    ('R03', 'Fuente ATX', 620, 7, 3),
    ('R04', 'Cable UTP', 35, 25, 10),
    ('R05', 'Tóner negro', 960, 2, 4),
    ('R06', 'Rodillo impresora', 340, 6, 3),
    ('R07', 'Ventilador CPU', 240, 9, 4),
    ('R08', 'Tarjeta red', 390, 5, 3),
    ('R09', 'Switch 8 puertos', 950, 3, 4),
    ('R10', 'Conector RJ45', 12, 40, 15),
    ('R11', 'Teclado USB', 170, 10, 5),
    ('R12', 'Adaptador WiFi', 310, 6, 4);

INSERT INTO movimiento_refaccion (id_movimiento_refaccion, codigo_movimiento, fecha_movimiento, cantidad_movimiento, codigo_refaccion) VALUES
    (1, 'M01', '2026-09-02', 2, 'R01'),
    (2, 'M02', '2026-09-03', 2, 'R02'),
    (3, 'M03', '2026-09-04', 2, 'R03'),
    (4, 'M04', '2026-09-05', 2, 'R04'),
    (5, 'M05', '2026-09-06', 2, 'R05'),
    (6, 'M06', '2026-09-07', 2, 'R06'),
    (7, 'M07', '2026-09-08', 2, 'R07'),
    (8, 'M08', '2026-09-09', 2, 'R08'),
    (9, 'M09', '2026-09-10', 2, 'R09'),
    (10, 'M10', '2026-09-11', 2, 'R10'),
    (11, 'M11', '2026-09-12', 2, 'R11'),
    (12, 'M12', '2026-09-13', 2, 'R12'),
    (13, 'M13', '2026-10-02', 1, 'R01'),
    (14, 'M14', '2026-10-03', 1, 'R02'),
    (15, 'M15', '2026-10-04', 1, 'R03'),
    (16, 'M16', '2026-10-05', 1, 'R04'),
    (17, 'M17', '2026-10-06', 1, 'R05'),
    (18, 'M18', '2026-10-07', 1, 'R06'),
    (19, 'M19', '2026-10-08', 1, 'R07'),
    (20, 'M20', '2026-10-09', 1, 'R08');

INSERT INTO entrada (id_entrada, motivo, id_movimiento_refaccion) VALUES
    (1, 'Reposición', 1),
    (2, 'Reposición', 2),
    (3, 'Reposición', 3),
    (4, 'Reposición', 4),
    (5, 'Reposición', 5),
    (6, 'Reposición', 6),
    (7, 'Reposición', 7),
    (8, 'Reposición', 8),
    (9, 'Reposición', 9),
    (10, 'Reposición', 10),
    (11, 'Reposición', 11),
    (12, 'Reposición', 12);

INSERT INTO consumo_refaccion (id_consumo_refaccion, codigo_consumo, precio_unitario_aplicado, id_solicitud_mantenimiento, id_movimiento_refaccion) VALUES
    (1, 'U01', 420, 1, 13),
    (2, 'U02', 780, 2, 14),
    (3, 'U03', 620, 3, 15),
    (4, 'U04', 35, 4, 16),
    (5, 'U05', 960, 5, 17),
    (6, 'U06', 340, 6, 18),
    (7, 'U07', 240, 7, 19),
    (8, 'U08', 390, 8, 20);

INSERT INTO factura (id_factura, codigo_factura, folio_unico, fecha_emision, impuestos, id_solicitud_mantenimiento) VALUES
    (1, 'F01', 'TG-2026-0001', '2026-10-26', 176, 1),
    (2, 'F02', 'TG-2026-0002', '2026-10-27', 238.4, 2),
    (3, 'F03', 'TG-2026-0003', '2026-10-28', 259.2, 3),
    (4, 'F04', 'TG-2026-0004', '2026-10-29', 224, 4),
    (5, 'F05', 'TG-2026-0005', '2026-11-01', 312, 5),
    (6, 'F06', 'TG-2026-0006', '2026-11-02', 256, 6),
    (7, 'F07', 'TG-2026-0007', '2026-11-03', 272, 7),
    (8, 'F08', 'TG-2026-0008', '2026-11-04', 288, 8),
    (9, 'F09', 'TG-2026-0009', '2026-11-05', 304, 9),
    (10, 'F10', 'TG-2026-0010', '2026-11-06', 320, 10);

INSERT INTO concepto_cobrado (id_factura, numero_concepto, descripcion, cantidad, precio_unitario) VALUES
    (1, 1, 'A01 / EX01', 1, 250),
    (1, 2, 'A01 / EX19', 1, 250),
    (1, 3, 'A02 / EX26', 1, 180),
    (1, 4, 'R01 / U01', 1, 420),
    (2, 5, 'A02 / EX02', 1, 180),
    (2, 6, 'A02 / EX20', 1, 180),
    (2, 7, 'A03 / EX27', 1, 350),
    (2, 8, 'R02 / U02', 1, 780),
    (3, 9, 'A03 / EX03', 1, 350),
    (3, 10, 'A03 / EX21', 1, 350),
    (3, 11, 'A04 / EX28', 1, 300),
    (3, 12, 'R03 / U03', 1, 620),
    (4, 13, 'A04 / EX04', 1, 300),
    (4, 14, 'A04 / EX22', 1, 300),
    (4, 15, 'A05 / EX29', 1, 420),
    (4, 16, 'R04 / U04', 1, 35),
    (4, 17, 'Diagnóstico administrativo autorizado', 1, 345),
    (5, 18, 'A05 / EX05', 1, 420),
    (5, 19, 'A05 / EX23', 1, 420),
    (5, 20, 'A06 / EX30', 1, 150),
    (5, 21, 'R05 / U05', 1, 960),
    (6, 22, 'A06 / EX06', 1, 150),
    (6, 23, 'A06 / EX24', 1, 150),
    (6, 24, 'R06 / U06', 1, 340),
    (6, 25, 'Diagnóstico administrativo autorizado', 1, 960),
    (7, 26, 'A01 / EX07', 1, 250),
    (7, 27, 'A01 / EX25', 1, 250),
    (7, 28, 'R07 / U07', 1, 240),
    (7, 29, 'Diagnóstico administrativo autorizado', 1, 960),
    (8, 30, 'A02 / EX08', 1, 180),
    (8, 31, 'R08 / U08', 1, 390),
    (8, 32, 'Diagnóstico administrativo autorizado', 1, 1230),
    (9, 33, 'A03 / EX09', 1, 350),
    (9, 34, 'Diagnóstico administrativo autorizado', 1, 1550),
    (10, 35, 'A04 / EX10', 1, 300),
    (10, 36, 'Diagnóstico administrativo autorizado', 1, 1700);

INSERT INTO cobro_actividad (id_cobro_actividad, id_factura, numero_concepto, id_ejecucion_actividad) VALUES
    (1, 1, 1, 1),
    (2, 1, 2, 19),
    (3, 1, 3, 26),
    (5, 2, 5, 2),
    (6, 2, 6, 20),
    (7, 2, 7, 27),
    (9, 3, 9, 3),
    (10, 3, 10, 21),
    (11, 3, 11, 28),
    (13, 4, 13, 4),
    (14, 4, 14, 22),
    (15, 4, 15, 29),
    (18, 5, 18, 5),
    (19, 5, 19, 23),
    (20, 5, 20, 30),
    (22, 6, 22, 6),
    (23, 6, 23, 24),
    (26, 7, 26, 7),
    (27, 7, 27, 25),
    (30, 8, 30, 8),
    (33, 9, 33, 9),
    (35, 10, 35, 10);

INSERT INTO cobro_refaccion (id_cobro_refaccion, id_factura, numero_concepto, id_consumo_refaccion) VALUES
    (4, 1, 4, 1),
    (8, 2, 8, 2),
    (12, 3, 12, 3),
    (16, 4, 16, 4),
    (21, 5, 21, 5),
    (24, 6, 24, 6),
    (28, 7, 28, 7),
    (31, 8, 31, 8);

INSERT INTO cargo_adicional (id_cargo_adicional, justificacion, id_factura, numero_concepto) VALUES
    (17, 'Cargo adicional autorizado', 4, 17),
    (25, 'Cargo adicional autorizado', 6, 25),
    (29, 'Cargo adicional autorizado', 7, 29),
    (32, 'Cargo adicional autorizado', 8, 32),
    (34, 'Cargo adicional autorizado', 9, 34),
    (36, 'Cargo adicional autorizado', 10, 36);

INSERT INTO pago (id_pago, codigo_pago, fecha_pago, importe, metodo_pago, referencia, id_factura) VALUES
    (1, 'P01', '2026-10-27', 638, 'Transferencia', 'TRF-1-A', 1),
    (2, 'P02', '2026-10-28', 319, 'Tarjeta', 'TAR-1-B', 1),
    (3, 'P03', '2026-10-28', 696, 'Transferencia', 'TRF-2-A', 2),
    (4, 'P04', '2026-10-29', 348, 'Tarjeta', 'TAR-2-B', 2),
    (5, 'P05', '2026-10-29', 754, 'Transferencia', 'TRF-3-A', 3),
    (6, 'P06', '2026-10-30', 377, 'Tarjeta', 'TAR-3-B', 3),
    (7, 'P07', '2026-10-30', 812, 'Transferencia', 'TRF-4-A', 4),
    (8, 'P08', '2026-10-30', 406, 'Tarjeta', 'TAR-4-B', 4),
    (9, 'P09', '2026-11-09', 870, 'Efectivo', 'EF-5', 5),
    (10, 'P10', '2026-11-10', 928, 'Efectivo', 'EF-6', 6),
    (11, 'P11', '2026-11-11', 986, 'Efectivo', 'EF-7', 7),
    (12, 'P12', '2026-10-29', 319, 'Transferencia', 'EXTRA-1', 1),
    (13, 'P13', '2026-10-30', 684.4, 'Transferencia', 'EXTRA-2', 2),
    (14, 'P14', '2026-10-30', 748.2, 'Transferencia', 'EXTRA-3', 3),
    (15, 'P15', '2026-10-30', 406, 'Transferencia', 'EXTRA-4', 4);
