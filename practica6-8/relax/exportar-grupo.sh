#!/usr/bin/env bash
set -euo pipefail

: "${PGHOST:?Falta definir PGHOST}"
: "${PGPORT:?Falta definir PGPORT}"
: "${PGDATABASE:?Falta definir PGDATABASE}"
: "${PGUSER:?Falta definir PGUSER}"

OUT_FILE="${1:-/workspace/practica6-8/relax/grupo.txt}"
mkdir -p "$(dirname "$OUT_FILE")"

psql -v ON_ERROR_STOP=1 -At <<'SQL' > "$OUT_FILE"
WITH
-- 1. Seleccionar vuelos base (ej. 12 vuelos)
vuelos_sel AS (
    SELECT *
    FROM vuelo
    ORDER BY id_vuelo
    LIMIT 12
),
-- 2. Aeronaves usadas en esos vuelos (completar hasta 12 si hace falta)
aeronaves_sel AS (
    SELECT DISTINCT a.*
    FROM aeronave a
    WHERE a.matricula IN (SELECT matricula_aeronave FROM vuelos_sel)
    UNION
    SELECT a.*
    FROM aeronave a
    WHERE a.matricula NOT IN (SELECT matricula_aeronave FROM vuelos_sel)
    ORDER BY matricula
    LIMIT 15
),
-- 3. Rutas usadas en esos vuelos
rutas_sel AS (
    SELECT DISTINCT r.*
    FROM ruta r
    WHERE r.id_ruta IN (SELECT id_ruta FROM vuelos_sel)
    UNION
    SELECT r.*
    FROM ruta r
    WHERE r.id_ruta NOT IN (SELECT id_ruta FROM vuelos_sel)
    ORDER BY id_ruta
    LIMIT 15
),
-- 4. Aeropuertos referenciados por las rutas seleccionadas
aeropuertos_sel AS (
    SELECT DISTINCT ap.*
    FROM aeropuerto ap
    WHERE ap.codigo_iata IN (
        SELECT codigo_origen FROM rutas_sel
        UNION
        SELECT codigo_destino FROM rutas_sel
    )
    UNION
    SELECT ap.*
    FROM aeropuerto ap
    WHERE ap.codigo_iata NOT IN (
        SELECT codigo_origen FROM rutas_sel
        UNION
        SELECT codigo_destino FROM rutas_sel
    )
    ORDER BY codigo_iata
    LIMIT 20
),
-- 5. Boletos de los vuelos seleccionados (máx. 25)
boletos_sel AS (
    SELECT b.*
    FROM boleto b
    WHERE b.id_vuelo IN (SELECT id_vuelo FROM vuelos_sel)
    ORDER BY b.id_boleto
    LIMIT 25
),
-- 6. Reservaciones vinculadas a los boletos seleccionados
reservaciones_sel AS (
    SELECT DISTINCT r.*
    FROM reservacion r
    WHERE r.id_reservacion IN (SELECT id_reservacion FROM boletos_sel)
    ORDER BY r.id_reservacion
    LIMIT 25
),
-- 7. Pasajeros vinculados a boletos o reservaciones seleccionados
pasajeros_sel AS (
    SELECT DISTINCT p.*
    FROM pasajero p
    WHERE p.id_pasajero IN (
        SELECT id_pasajero FROM boletos_sel
        UNION
        SELECT id_pasajero FROM reservaciones_sel
    )
    ORDER BY p.id_pasajero
    LIMIT 25
),
-- 8. Check-in y equipaje de los boletos seleccionados
checkin_sel AS (
    SELECT c.*
    FROM check_in c
    WHERE c.id_boleto IN (SELECT id_boleto FROM boletos_sel)
    ORDER BY c.id_check_in
    LIMIT 25
),
equipaje_sel AS (
    SELECT e.*
    FROM equipaje e
    WHERE e.id_boleto IN (SELECT id_boleto FROM boletos_sel)
    ORDER BY e.id_boleto, e.numero_etiqueta
    LIMIT 25
)

SELECT E'aeropuerto = [\n' ||
       'codigo_iata: string, nombre: string, ciudad: string, pais: string\n' ||
       COALESCE((
           SELECT string_agg(
               format('''%s'', ''%s'', ''%s'', ''%s''',
                   replace(codigo_iata, '''', ''''''),
                   replace(nombre, '''', ''''''),
                   replace(ciudad, '''', ''''''),
                   replace(pais, '''', '''''')
               ),
               E'\n' ORDER BY codigo_iata
           )
           FROM aeropuertos_sel
       ), '') ||
       E'\n]\n'

UNION ALL

SELECT E'aeronave = [\n' ||
       'matricula: string, modelo: string, fabricante: string, capacidad_total: number\n' ||
       COALESCE((
           SELECT string_agg(
               format('''%s'', ''%s'', ''%s'', %s',
                   replace(matricula, '''', ''''''),
                   replace(modelo, '''', ''''''),
                   replace(fabricante, '''', ''''''),
                   capacidad_total
               ),
               E'\n' ORDER BY matricula
           )
           FROM aeronaves_sel
       ), '') ||
       E'\n]\n'

UNION ALL

SELECT E'ruta = [\n' ||
       'id_ruta: number, codigo_origen: string, codigo_destino: string, distancia_km: number\n' ||
       COALESCE((
           SELECT string_agg(
               format('%s, ''%s'', ''%s'', %s',
                   id_ruta,
                   replace(codigo_origen, '''', ''''''),
                   replace(codigo_destino, '''', ''''''),
                   distancia_km
               ),
               E'\n' ORDER BY id_ruta
           )
           FROM rutas_sel
       ), '') ||
       E'\n]\n'

UNION ALL

SELECT E'vuelo = [\n' ||
       'id_vuelo: number, numero_vuelo: string, id_ruta: number, matricula_aeronave: string, estado: string\n' ||
       COALESCE((
           SELECT string_agg(
               format('%s, ''%s'', %s, ''%s'', ''%s''',
                   id_vuelo,
                   replace(numero_vuelo, '''', ''''''),
                   id_ruta,
                   replace(matricula_aeronave, '''', ''''''),
                   replace(estado, '''', '''''')
               ),
               E'\n' ORDER BY id_vuelo
           )
           FROM vuelos_sel
       ), '') ||
       E'\n]\n'

UNION ALL

SELECT E'pasajero = [\n' ||
       'id_pasajero: number, nombre: string, apellido_paterno: string, numero_pasaporte: string, nacionalidad: string\n' ||
       COALESCE((
           SELECT string_agg(
               format('%s, ''%s'', ''%s'', ''%s'', ''%s''',
                   id_pasajero,
                   replace(nombre, '''', ''''''),
                   replace(apellido_paterno, '''', ''''''),
                   replace(numero_pasaporte, '''', ''''''),
                   replace(nacionalidad, '''', '''''')
               ),
               E'\n' ORDER BY id_pasajero
           )
           FROM pasajeros_sel
       ), '') ||
       E'\n]\n'

UNION ALL

SELECT E'reservacion = [\n' ||
       'id_reservacion: number, id_pasajero: number, estado: string\n' ||
       COALESCE((
           SELECT string_agg(
               format('%s, %s, ''%s''',
                   id_reservacion,
                   id_pasajero,
                   replace(estado, '''', '''''')
               ),
               E'\n' ORDER BY id_reservacion
           )
           FROM reservaciones_sel
       ), '') ||
       E'\n]\n'

UNION ALL

SELECT E'boleto = [\n' ||
       'id_boleto: number, id_reservacion: number, id_pasajero: number, id_vuelo: number, numero_asiento: string, precio: number, clase_tarifa: string\n' ||
       COALESCE((
           SELECT string_agg(
               format('%s, %s, %s, %s, ''%s'', %s, ''%s''',
                   id_boleto,
                   id_reservacion,
                   id_pasajero,
                   id_vuelo,
                   replace(numero_asiento, '''', ''''''),
                   precio::numeric,
                   replace(clase_tarifa, '''', '''''')
               ),
               E'\n' ORDER BY id_boleto
           )
           FROM boletos_sel
       ), '') ||
       E'\n]\n'

UNION ALL

SELECT E'check_in = [\n' ||
       'id_check_in: number, id_boleto: number, puerta_abordaje: string\n' ||
       COALESCE((
           SELECT string_agg(
               format('%s, %s, ''%s''',
                   id_check_in,
                   id_boleto,
                   replace(COALESCE(puerta_abordaje, 'N/A'), '''', '''''')
               ),
               E'\n' ORDER BY id_check_in
           )
           FROM checkin_sel
       ), '') ||
       E'\n]\n'

UNION ALL

SELECT E'equipaje = [\n' ||
       'id_boleto: number, numero_etiqueta: number, tipo: string, peso_kg: number\n' ||
       COALESCE((
           SELECT string_agg(
               format('%s, %s, ''%s'', %s',
                   id_boleto,
                   numero_etiqueta,
                   replace(tipo, '''', ''''''),
                   peso_kg::numeric
               ),
               E'\n' ORDER BY id_boleto, numero_etiqueta
           )
           FROM equipaje_sel
       ), '') ||
       E'\n]\n';
SQL

echo "Archivo RelaX generado en: $OUT_FILE"
