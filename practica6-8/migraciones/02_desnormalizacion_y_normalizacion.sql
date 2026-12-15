-- =====================================================================
-- 02_desnormalizacion_y_normalizacion.sql
-- Crea una tabla desnormalizada a propósito con datos de AeroDatos,
-- muestra anomalías y luego normaliza a tablas en 3FN/BCNF.
-- =====================================================================

BEGIN;

-- 1. Tabla desnormalizada a propósito (anomalías de repetición y actualización)
CREATE TABLE IF NOT EXISTS reporte_boleto_desnorm (
    id_boleto          INTEGER NOT NULL,
    numero_vuelo       VARCHAR(8) NOT NULL,
    codigo_origen      CHAR(3) NOT NULL,
    codigo_destino     CHAR(3) NOT NULL,
    distancia_km       INTEGER NOT NULL,
    numero_pasaporte   VARCHAR(20) NOT NULL,
    nombre_pasajero    VARCHAR(185) NOT NULL,
    precio             NUMERIC(10,2) NOT NULL
);

INSERT INTO reporte_boleto_desnorm (
    id_boleto, numero_vuelo, codigo_origen, codigo_destino,
    distancia_km, numero_pasaporte, nombre_pasajero, precio
)
SELECT
    b.id_boleto,
    v.numero_vuelo,
    r.codigo_origen,
    r.codigo_destino,
    r.distancia_km,
    p.numero_pasaporte,
    CONCAT_WS(' ', p.nombre, p.apellido_paterno, p.apellido_materno),
    b.precio
FROM boleto b
JOIN vuelo v ON v.id_vuelo = b.id_vuelo
JOIN ruta r ON r.id_ruta = v.id_ruta
JOIN pasajero p ON p.id_pasajero = b.id_pasajero;

-- 2. Tabla normalizada resultante de la descomposición (3FN / BCNF)
CREATE TABLE IF NOT EXISTS boleto_ruta_resumen_3fn (
    id_boleto        INTEGER PRIMARY KEY,
    id_ruta          INTEGER NOT NULL,
    numero_pasaporte VARCHAR(20) NOT NULL,
    precio           NUMERIC(10,2) NOT NULL
);

INSERT INTO boleto_ruta_resumen_3fn (id_boleto, id_ruta, numero_pasaporte, precio)
SELECT
    b.id_boleto,
    v.id_ruta,
    p.numero_pasaporte,
    b.precio
FROM boleto b
JOIN vuelo v ON v.id_vuelo = b.id_vuelo
JOIN pasajero p ON p.id_pasajero = b.id_pasajero
ON CONFLICT (id_boleto) DO NOTHING;

-- Verificación de reunión sin pérdida (mismo conteo que reporte_boleto_desnorm)
SELECT
    (SELECT COUNT(*) FROM reporte_boleto_desnorm) AS filas_desnormalizadas,
    (SELECT COUNT(*)
     FROM boleto_ruta_resumen_3fn br
     JOIN ruta r ON r.id_ruta = br.id_ruta) AS filas_reconstruidas_3fn;

COMMIT;
