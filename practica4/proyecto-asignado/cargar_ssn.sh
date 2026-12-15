#!/usr/bin/env bash
set -euo pipefail

: "${PGHOST:?Falta definir PGHOST}"
: "${PGPORT:?Falta definir PGPORT}"
: "${PGDATABASE:?Falta definir PGDATABASE}"
: "${PGUSER:?Falta definir PGUSER}"

CSV_SSN="${1:-./datos/ssn_catalogo.csv}"
TABLA_DESTINO="${2:-sismos}"

psql -v ON_ERROR_STOP=1 <<SQL
BEGIN;

CREATE TEMP TABLE tmp_ssn (
    fecha_utc     DATE,
    hora_utc      TIME,
    magnitud      NUMERIC(4,2),
    latitud       NUMERIC(8,4),
    longitud      NUMERIC(9,4),
    profundidad   NUMERIC(6,2),
    referencia    TEXT
) ON COMMIT DROP;

\copy tmp_ssn FROM '${CSV_SSN}' WITH (FORMAT csv, HEADER true)

-- Carga repetible evitando duplicados exactos por evento sísmico
INSERT INTO ${TABLA_DESTINO} (fecha_utc, hora_utc, magnitud, latitud, longitud, profundidad, referencia)
SELECT
    fecha_utc,
    hora_utc,
    magnitud,
    latitud,
    longitud,
    profundidad,
    NULLIF(btrim(referencia), '')
FROM tmp_ssn t
WHERE fecha_utc IS NOT NULL
  AND hora_utc IS NOT NULL
  AND magnitud IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM ${TABLA_DESTINO} d
      WHERE d.fecha_utc = t.fecha_utc
        AND d.hora_utc = t.hora_utc
        AND d.latitud = t.latitud
        AND d.longitud = t.longitud
  );

COMMIT;

SELECT COUNT(*) AS total_registros_en_sismos FROM ${TABLA_DESTINO};
SQL
