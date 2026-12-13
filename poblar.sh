#!/usr/bin/env bash
set -euo pipefail

# Variables de entorno esperadas (sin contraseñas hardcodeadas):
# PGHOST, PGPORT, PGDATABASE, PGUSER, PGPASSWORD
: "${PGHOST:?Falta definir PGHOST}"
: "${PGPORT:?Falta definir PGPORT}"
: "${PGDATABASE:?Falta definir PGDATABASE}"
: "${PGUSER:?Falta definir PGUSER}"

DATA_DIR="${1:-./datos_limpios}"
INICIO_NS=$(date +%s%N)

psql -v ON_ERROR_STOP=1 <<'SQL'
BEGIN;

-- Tablas temporales para carga masiva con COPY
CREATE TEMP TABLE tmp_aeropuerto (
    codigo_iata CHAR(3),
    nombre      VARCHAR(100),
    ciudad      VARCHAR(80),
    pais        VARCHAR(60)
) ON COMMIT DROP;

CREATE TEMP TABLE tmp_aeronave (
    matricula       VARCHAR(10),
    modelo          VARCHAR(50),
    fabricante      VARCHAR(50),
    capacidad_total SMALLINT
) ON COMMIT DROP;

CREATE TEMP TABLE tmp_ruta (
    codigo_origen  CHAR(3),
    codigo_destino CHAR(3),
    distancia_km   INTEGER
) ON COMMIT DROP;

CREATE TEMP TABLE tmp_vuelo (
    numero_vuelo       VARCHAR(8),
    codigo_origen      CHAR(3),
    codigo_destino     CHAR(3),
    matricula_aeronave VARCHAR(10),
    salida_programada  TIMESTAMP,
    llegada_estimada   TIMESTAMP,
    estado             VARCHAR(12)
) ON COMMIT DROP;

CREATE TEMP TABLE tmp_pasajero (
    nombre           VARCHAR(60),
    apellido_paterno VARCHAR(60),
    apellido_materno VARCHAR(60),
    numero_pasaporte VARCHAR(20),
    fecha_nacimiento DATE,
    nacionalidad     VARCHAR(40)
) ON COMMIT DROP;

CREATE TEMP TABLE tmp_tripulante (
    nombre           VARCHAR(60),
    apellido_paterno VARCHAR(60),
    apellido_materno VARCHAR(60),
    numero_licencia  VARCHAR(20),
    tipo             VARCHAR(10)
) ON COMMIT DROP;
SQL

psql -v ON_ERROR_STOP=1 \
  -c "\copy tmp_aeropuerto FROM '${DATA_DIR}/aeropuertos.csv' WITH (FORMAT csv, HEADER true)" \
  -c "\copy tmp_aeronave FROM '${DATA_DIR}/aeronaves.csv' WITH (FORMAT csv, HEADER true)" \
  -c "\copy tmp_ruta FROM '${DATA_DIR}/rutas.csv' WITH (FORMAT csv, HEADER true)" \
  -c "\copy tmp_vuelo FROM '${DATA_DIR}/vuelos.csv' WITH (FORMAT csv, HEADER true)" \
  -c "\copy tmp_pasajero FROM '${DATA_DIR}/pasajeros.csv' WITH (FORMAT csv, HEADER true)" \
  -c "\copy tmp_tripulante FROM '${DATA_DIR}/tripulantes.csv' WITH (FORMAT csv, HEADER true)"

psql -v ON_ERROR_STOP=1 <<'SQL'
-- 1. Entidades fuertes (padres)
INSERT INTO aeropuerto (codigo_iata, nombre, ciudad, pais)
SELECT codigo_iata, nombre, ciudad, COALESCE(NULLIF(pais, ''), 'México')
FROM tmp_aeropuerto
ON CONFLICT (codigo_iata) DO NOTHING;

INSERT INTO aeronave (matricula, modelo, fabricante, capacidad_total)
SELECT matricula, modelo, fabricante, capacidad_total
FROM tmp_aeronave
ON CONFLICT (matricula) DO NOTHING;

-- 2. Rutas (depende de aeropuerto)
INSERT INTO ruta (codigo_origen, codigo_destino, distancia_km)
SELECT codigo_origen, codigo_destino, distancia_km
FROM tmp_ruta
ON CONFLICT (codigo_origen, codigo_destino) DO NOTHING;

-- 3. Vuelos (depende de ruta y aeronave)
INSERT INTO vuelo (numero_vuelo, id_ruta, matricula_aeronave, salida_programada, llegada_estimada, estado)
SELECT
    tv.numero_vuelo,
    r.id_ruta,
    tv.matricula_aeronave,
    tv.salida_programada,
    tv.llegada_estimada,
    COALESCE(NULLIF(tv.estado, ''), 'PROGRAMADO')
FROM tmp_vuelo tv
JOIN ruta r
  ON r.codigo_origen = tv.codigo_origen
 AND r.codigo_destino = tv.codigo_destino
ON CONFLICT (numero_vuelo, salida_programada) DO NOTHING;

-- 4. Pasajeros y tripulantes
INSERT INTO pasajero (nombre, apellido_paterno, apellido_materno, numero_pasaporte, fecha_nacimiento, nacionalidad)
SELECT nombre, apellido_paterno, NULLIF(apellido_materno, ''), numero_pasaporte, fecha_nacimiento, nacionalidad
FROM tmp_pasajero
ON CONFLICT (numero_pasaporte) DO NOTHING;

INSERT INTO tripulante (nombre, apellido_paterno, apellido_materno, numero_licencia, tipo)
SELECT nombre, apellido_paterno, NULLIF(apellido_materno, ''), numero_licencia, tipo
FROM tmp_tripulante
ON CONFLICT (numero_licencia) DO NOTHING;

COMMIT;

-- Reporte de conteos finales por tabla
SELECT 'aeropuerto' AS tabla, COUNT(*) AS total FROM aeropuerto
UNION ALL SELECT 'aeronave', COUNT(*) FROM aeronave
UNION ALL SELECT 'ruta', COUNT(*) FROM ruta
UNION ALL SELECT 'vuelo', COUNT(*) FROM vuelo
UNION ALL SELECT 'pasajero', COUNT(*) FROM pasajero
UNION ALL SELECT 'tripulante', COUNT(*) FROM tripulante
ORDER BY tabla;
SQL

FIN_NS=$(date +%s%N)
ELAPSED_MS=$(( (FIN_NS - INICIO_NS) / 1000000 ))
echo "Carga completada en ${ELAPSED_MS} ms."
