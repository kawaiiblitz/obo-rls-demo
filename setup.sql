-- ============================================================
-- OBO + RLS Demo - Embotelladora
-- Ejecutar en el SQL Warehouse del workspace
-- ============================================================

-- 1. Catálogo y esquemas
CREATE CATALOG IF NOT EXISTS obo_demo;
USE CATALOG obo_demo;
CREATE SCHEMA IF NOT EXISTS nba;
CREATE SCHEMA IF NOT EXISTS lealtad;
CREATE SCHEMA IF NOT EXISTS seguridad;

-- ============================================================
-- ESQUEMA: seguridad - Tabla de permisos por región
-- ============================================================
USE SCHEMA seguridad;

CREATE OR REPLACE TABLE permisos_region (
  user_email STRING,
  region STRING
);

-- Ajustar emails a usuarios reales del workspace
INSERT INTO permisos_region VALUES
  -- Admin: ve todo
  ('raquel.pena@databricks.com', 'Bajio'),
  ('raquel.pena@databricks.com', 'Metro'),
  ('raquel.pena@databricks.com', 'Pacifico'),
  ('raquel.pena@databricks.com', 'Norte'),
  -- Gerente regional: solo su zona
  ('gerente_bajio@embotelladora.com', 'Bajio'),
  ('gerente_metro@embotelladora.com', 'Metro'),
  ('gerente_pacifico@embotelladora.com', 'Pacifico'),
  ('gerente_norte@embotelladora.com', 'Norte');

-- ============================================================
-- ESQUEMA: nba (Next Best Action)
-- ============================================================
USE SCHEMA nba;

-- Tabla de clientes (puntos de venta)
CREATE OR REPLACE TABLE clientes (
  cliente_id BIGINT GENERATED ALWAYS AS IDENTITY,
  nombre_comercial STRING,
  canal STRING COMMENT 'Tradicional, Hogar, Moderno',
  region STRING COMMENT 'Bajio, Metro, Pacifico, Norte',
  ciudad STRING,
  segmento STRING COMMENT 'Oro, Plata, Bronce'
);

INSERT INTO clientes (nombre_comercial, canal, region, ciudad, segmento) VALUES
  -- Bajío
  ('Abarrotes Don Luis', 'Tradicional', 'Bajio', 'León', 'Oro'),
  ('Miscelánea La Esperanza', 'Tradicional', 'Bajio', 'Querétaro', 'Plata'),
  ('Super Bajío Express', 'Moderno', 'Bajio', 'Aguascalientes', 'Oro'),
  ('Depósito Familia García', 'Hogar', 'Bajio', 'León', 'Bronce'),
  ('Tiendita El Sol', 'Tradicional', 'Bajio', 'Celaya', 'Plata'),
  -- Metro
  ('Oxxo Reforma 245', 'Moderno', 'Metro', 'CDMX', 'Oro'),
  ('Abarrotes Doña Mary', 'Tradicional', 'Metro', 'CDMX', 'Plata'),
  ('Walmart Coapa', 'Moderno', 'Metro', 'CDMX', 'Oro'),
  ('Miscelánea El Rincón', 'Tradicional', 'Metro', 'Toluca', 'Bronce'),
  ('Depósito Hernández', 'Hogar', 'Metro', 'CDMX', 'Plata'),
  -- Pacífico
  ('Tienda Don Pepe', 'Tradicional', 'Pacifico', 'Guadalajara', 'Oro'),
  ('Super del Pacífico', 'Moderno', 'Pacifico', 'Culiacán', 'Plata'),
  ('Abarrotes Marina', 'Tradicional', 'Pacifico', 'Mazatlán', 'Bronce'),
  ('Depósito Costa Azul', 'Hogar', 'Pacifico', 'Puerto Vallarta', 'Plata'),
  ('7-Eleven Zapopan 12', 'Moderno', 'Pacifico', 'Guadalajara', 'Oro'),
  -- Norte
  ('Oxxo Industrial MTY', 'Moderno', 'Norte', 'Monterrey', 'Oro'),
  ('Abarrotes El Norteño', 'Tradicional', 'Norte', 'Monterrey', 'Plata'),
  ('Miscelánea Frontera', 'Tradicional', 'Norte', 'Juárez', 'Bronce'),
  ('HEB Cumbres', 'Moderno', 'Norte', 'Monterrey', 'Oro'),
  ('Depósito La Sultana', 'Hogar', 'Norte', 'Saltillo', 'Plata');

-- Enfriadores (coolers) por cliente
CREATE OR REPLACE TABLE enfriadores (
  enfriador_id BIGINT GENERATED ALWAYS AS IDENTITY,
  cliente_id BIGINT,
  modelo STRING,
  capacidad_cajas INT,
  temperatura_actual DECIMAL(4,1),
  estado STRING COMMENT 'Activo, Mantenimiento, Inactivo',
  ultima_lectura TIMESTAMP,
  pureza_pct DECIMAL(5,2) COMMENT 'Porcentaje de producto propio vs competencia'
);

INSERT INTO enfriadores (cliente_id, modelo, capacidad_cajas, temperatura_actual, estado, ultima_lectura, pureza_pct) VALUES
  (1, 'Imbera VR-12', 12, 3.2, 'Activo', '2025-03-10 08:30:00', 95.0),
  (2, 'Imbera VR-08', 8, 4.1, 'Activo', '2025-03-10 09:15:00', 80.5),
  (3, 'Imbera VR-20', 20, 2.8, 'Activo', '2025-03-10 07:45:00', 100.0),
  (4, 'Imbera VR-08', 8, 7.5, 'Mantenimiento', '2025-03-08 14:00:00', 60.0),
  (5, 'Imbera VR-12', 12, 3.5, 'Activo', '2025-03-10 10:00:00', 88.0),
  (6, 'Imbera VR-20', 20, 2.5, 'Activo', '2025-03-10 06:30:00', 100.0),
  (7, 'Imbera VR-08', 8, 5.0, 'Activo', '2025-03-09 16:00:00', 70.0),
  (8, 'Imbera VR-25', 25, 2.2, 'Activo', '2025-03-10 07:00:00', 100.0),
  (9, 'Imbera VR-08', 8, 8.1, 'Inactivo', '2025-03-05 11:00:00', 45.0),
  (10, 'Imbera VR-12', 12, 3.8, 'Activo', '2025-03-10 08:00:00', 90.0),
  (11, 'Imbera VR-12', 12, 3.0, 'Activo', '2025-03-10 09:30:00', 92.0),
  (12, 'Imbera VR-20', 20, 2.9, 'Activo', '2025-03-10 08:15:00', 85.0),
  (13, 'Imbera VR-08', 8, 6.2, 'Mantenimiento', '2025-03-07 13:00:00', 55.0),
  (14, 'Imbera VR-08', 8, 4.0, 'Activo', '2025-03-10 10:30:00', 78.0),
  (15, 'Imbera VR-20', 20, 2.4, 'Activo', '2025-03-10 07:30:00', 98.0),
  (16, 'Imbera VR-25', 25, 2.1, 'Activo', '2025-03-10 06:00:00', 100.0),
  (17, 'Imbera VR-12', 12, 3.6, 'Activo', '2025-03-10 09:00:00', 82.0),
  (18, 'Imbera VR-08', 8, 9.0, 'Inactivo', '2025-03-03 10:00:00', 30.0),
  (19, 'Imbera VR-25', 25, 2.3, 'Activo', '2025-03-10 07:15:00', 100.0),
  (20, 'Imbera VR-12', 12, 4.2, 'Activo', '2025-03-10 08:45:00', 75.0);

-- Visitas del preventista y cumplimiento de misión
CREATE OR REPLACE TABLE visitas_preventista (
  visita_id BIGINT GENERATED ALWAYS AS IDENTITY,
  cliente_id BIGINT,
  preventista STRING,
  fecha_visita DATE,
  mision_cumplida BOOLEAN COMMENT 'true si cumplió la misión del día',
  pedido_levantado BOOLEAN,
  cajas_pedidas INT,
  foto_enfriador BOOLEAN COMMENT 'Tomó foto del enfriador',
  observaciones STRING
);

INSERT INTO visitas_preventista (cliente_id, preventista, fecha_visita, mision_cumplida, pedido_levantado, cajas_pedidas, foto_enfriador, observaciones) VALUES
  -- Bajío
  (1, 'Roberto Juárez', '2025-03-10', true, true, 15, true, 'Cliente pidió más producto sabor limón'),
  (2, 'Roberto Juárez', '2025-03-10', false, true, 5, false, 'No se tomó foto, enfriador tapado'),
  (3, 'Sofía Ríos', '2025-03-10', true, true, 30, true, 'Buen acomodo en anaquel'),
  (4, 'Roberto Juárez', '2025-03-09', false, false, 0, true, 'Cliente cerrado, enfriador necesita servicio'),
  (5, 'Sofía Ríos', '2025-03-10', true, true, 10, true, NULL),
  -- Metro
  (6, 'Miguel Ángel Paz', '2025-03-10', true, true, 50, true, 'Reposición completa'),
  (7, 'Miguel Ángel Paz', '2025-03-10', true, true, 8, true, NULL),
  (8, 'Diana Herrera', '2025-03-10', true, true, 80, true, 'Negociación de cabecera'),
  (9, 'Miguel Ángel Paz', '2025-03-09', false, false, 0, false, 'Punto de venta inaccesible'),
  (10, 'Diana Herrera', '2025-03-10', true, true, 12, true, 'Pureza baja, se habló con dueño'),
  -- Pacífico
  (11, 'Fernando Castro', '2025-03-10', true, true, 18, true, NULL),
  (12, 'Fernando Castro', '2025-03-10', true, true, 25, true, 'Promoción 2x1 activa'),
  (13, 'Laura Navarro', '2025-03-09', false, false, 0, true, 'Enfriador con falla, se levantó ticket'),
  (14, 'Laura Navarro', '2025-03-10', true, true, 8, true, NULL),
  (15, 'Fernando Castro', '2025-03-10', true, true, 40, true, 'Excelente ejecución'),
  -- Norte
  (16, 'Andrés Mora', '2025-03-10', true, true, 60, true, 'Tienda de alto volumen'),
  (17, 'Andrés Mora', '2025-03-10', true, true, 12, true, NULL),
  (18, 'Karla Fuentes', '2025-03-09', false, false, 0, false, 'Enfriador desconectado, competencia presente'),
  (19, 'Karla Fuentes', '2025-03-10', true, true, 70, true, 'Gran ejecución en autoservicio'),
  (20, 'Andrés Mora', '2025-03-10', false, true, 6, true, 'Pureza baja, producto de competencia');

-- ============================================================
-- ESQUEMA: lealtad
-- ============================================================
USE SCHEMA lealtad;

CREATE OR REPLACE TABLE programa_lealtad (
  cliente_id BIGINT,
  nivel STRING COMMENT 'Diamante, Oro, Plata, Bronce',
  puntos_acumulados INT,
  compras_ultimo_mes INT,
  volumen_cajas_mes INT,
  fecha_ingreso DATE,
  activo BOOLEAN,
  region STRING
);

INSERT INTO programa_lealtad VALUES
  (1, 'Oro', 12500, 8, 120, '2023-01-15', true, 'Bajio'),
  (2, 'Plata', 6200, 4, 45, '2023-06-20', true, 'Bajio'),
  (3, 'Diamante', 28000, 12, 300, '2022-03-01', true, 'Bajio'),
  (4, 'Bronce', 1500, 2, 15, '2024-01-10', true, 'Bajio'),
  (5, 'Plata', 7800, 5, 60, '2023-08-05', true, 'Bajio'),
  (6, 'Diamante', 35000, 15, 500, '2021-11-01', true, 'Metro'),
  (7, 'Plata', 5500, 4, 40, '2023-09-12', true, 'Metro'),
  (8, 'Diamante', 42000, 20, 800, '2021-06-15', true, 'Metro'),
  (9, 'Bronce', 800, 1, 8, '2024-05-20', false, 'Metro'),
  (10, 'Oro', 11000, 6, 95, '2023-02-28', true, 'Metro'),
  (11, 'Oro', 13500, 7, 110, '2022-12-01', true, 'Pacifico'),
  (12, 'Plata', 8200, 5, 70, '2023-04-15', true, 'Pacifico'),
  (13, 'Bronce', 2000, 2, 18, '2024-02-10', true, 'Pacifico'),
  (14, 'Plata', 6800, 4, 50, '2023-07-22', true, 'Pacifico'),
  (15, 'Diamante', 30000, 14, 400, '2022-01-05', true, 'Pacifico'),
  (16, 'Diamante', 38000, 18, 600, '2021-08-20', true, 'Norte'),
  (17, 'Oro', 10500, 6, 85, '2023-03-10', true, 'Norte'),
  (18, 'Bronce', 500, 1, 5, '2024-06-01', false, 'Norte'),
  (19, 'Diamante', 40000, 16, 700, '2021-09-15', true, 'Norte'),
  (20, 'Plata', 7000, 4, 55, '2023-05-18', true, 'Norte');

-- ============================================================
-- VISTAS SEGURAS (Dynamic Views con RLS)
-- ============================================================

-- Vista segura: Clientes NBA
CREATE OR REPLACE VIEW obo_demo.nba.v_clientes AS
SELECT c.*
FROM obo_demo.nba.clientes c
INNER JOIN obo_demo.seguridad.permisos_region p
  ON c.region = p.region AND p.user_email = current_user();

-- Vista segura: Enfriadores
CREATE OR REPLACE VIEW obo_demo.nba.v_enfriadores AS
SELECT e.*, c.nombre_comercial, c.canal, c.region, c.ciudad
FROM obo_demo.nba.enfriadores e
INNER JOIN obo_demo.nba.clientes c ON e.cliente_id = c.cliente_id
INNER JOIN obo_demo.seguridad.permisos_region p
  ON c.region = p.region AND p.user_email = current_user();

-- Vista segura: Visitas preventista
CREATE OR REPLACE VIEW obo_demo.nba.v_visitas AS
SELECT vp.*, c.nombre_comercial, c.canal, c.region, c.ciudad
FROM obo_demo.nba.visitas_preventista vp
INNER JOIN obo_demo.nba.clientes c ON vp.cliente_id = c.cliente_id
INNER JOIN obo_demo.seguridad.permisos_region p
  ON c.region = p.region AND p.user_email = current_user();

-- Vista segura: Lealtad
CREATE OR REPLACE VIEW obo_demo.lealtad.v_programa AS
SELECT l.*, c.nombre_comercial, c.canal, c.ciudad
FROM obo_demo.lealtad.programa_lealtad l
INNER JOIN obo_demo.nba.clientes c ON l.cliente_id = c.cliente_id
INNER JOIN obo_demo.seguridad.permisos_region p
  ON l.region = p.region AND p.user_email = current_user();

-- ============================================================
-- Verificación
-- ============================================================
SELECT current_user() AS usuario_actual;
SELECT 'NBA - Clientes' AS vista, COUNT(*) AS registros FROM obo_demo.nba.v_clientes
UNION ALL
SELECT 'NBA - Enfriadores', COUNT(*) FROM obo_demo.nba.v_enfriadores
UNION ALL
SELECT 'NBA - Visitas', COUNT(*) FROM obo_demo.nba.v_visitas
UNION ALL
SELECT 'Lealtad', COUNT(*) FROM obo_demo.lealtad.v_programa;
