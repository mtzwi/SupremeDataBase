-- TecnoGestion - Script maestro (cliente mysql)
-- Ejecutar desde la carpeta que contiene todos los scripts.
-- ADVERTENCIA: 01 elimina SupremeDatabase y vuelve a crearla.
-- Ejecutar como administrador, solo en una base de pruebas.

-- Implementacion de la base de datos
SOURCE 01_creacion_con_codigos_corregida.sql
SOURCE 02_insercion_modelo_con_codigos.sql
SOURCE 04_vistas_e_indices.sql
SOURCE 05_procedimientos.sql
SOURCE 06_disparadores.sql
SOURCE 08_usuarios_privilegios.sql

-- Consultas y pruebas (omitir si solo se quiere instalar la BD)
--SOURCE 03_consultas.sql
--SOURCE 05_pruebas_procedimientos.sql
--SOURCE 07_transacciones_pruebas.sql
--SOURCE 09_pruebas_integracion.sql
