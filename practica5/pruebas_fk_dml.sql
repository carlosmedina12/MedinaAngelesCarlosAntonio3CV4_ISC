-- =====================================================================
-- pruebas_fk_dml.sql | Pruebas DML de integridad referencial - AeroDatos
-- =====================================================================

\set ON_ERROR_STOP off

-- ---------------------------------------------------------------------
-- 0. Conteos iniciales de tablas clave
-- ---------------------------------------------------------------------
SELECT 'aeropuerto' AS tabla, COUNT(*) AS filas FROM aeropuerto
UNION ALL SELECT 'ruta', COUNT(*) FROM ruta
UNION ALL SELECT 'vuelo', COUNT(*) FROM vuelo
UNION ALL SELECT 'escala', COUNT(*) FROM escala
UNION ALL SELECT 'pasajero', COUNT(*) FROM pasajero
UNION ALL SELECT 'reservacion', COUNT(*) FROM reservacion
UNION ALL SELECT 'boleto', COUNT(*) FROM boleto
UNION ALL SELECT 'check_in', COUNT(*) FROM check_in
UNION ALL SELECT 'equipaje', COUNT(*) FROM equipaje
ORDER BY tabla;

-- ---------------------------------------------------------------------
-- 1. Prueba de violación: INSERT con FK inexistente
-- ---------------------------------------------------------------------
BEGIN;
-- Se intenta crear un vuelo apuntando a un id_ruta inexistente (999999)
INSERT INTO vuelo (numero_vuelo, id_ruta, matricula_aeronave, salida_programada, llegada_estimada, estado)
SELECT 'AM999', 999999, matricula, TIMESTAMP '2026-12-20 10:00:00', TIMESTAMP '2026-12-20 12:00:00', 'PROGRAMADO'
FROM aeronave
LIMIT 1;
ROLLBACK;

-- ---------------------------------------------------------------------
-- 2. Prueba de orden de carga: insertar hija antes que padre
-- ---------------------------------------------------------------------
BEGIN;
-- Se intenta insertar una reservación para un id_pasajero inexistente (999999)
INSERT INTO reservacion (id_pasajero, estado)
VALUES (999999, 'CONFIRMADA');
ROLLBACK;

-- ---------------------------------------------------------------------
-- 3. Prueba de ON UPDATE CASCADE sobre clave natural (codigo_iata)
--    Conteo de rutas afectadas antes y después (con ROLLBACK al final)
-- ---------------------------------------------------------------------
BEGIN;
SELECT COUNT(*) AS rutas_origen_antes FROM ruta WHERE codigo_origen = 'MEX';

-- Nota: si 'MEX' ya está en uso, este UPDATE propaga el cambio a ruta y escala
UPDATE aeropuerto
SET codigo_iata = 'MXX'
WHERE codigo_iata = 'MEX';

SELECT COUNT(*) AS rutas_origen_despues_mxx FROM ruta WHERE codigo_origen = 'MXX';
ROLLBACK;

-- ---------------------------------------------------------------------
-- 4. Prueba de ON DELETE RESTRICT: intentar borrar padre con hijos
-- ---------------------------------------------------------------------
BEGIN;
SELECT COUNT(*) AS rutas_con_pasajero_antes FROM reservacion;

-- Si existe al menos un pasajero con reservación, debe fallar por fk_reservacion_pasajero
DELETE FROM pasajero
WHERE id_pasajero IN (SELECT id_pasajero FROM reservacion LIMIT 1);

ROLLBACK;

-- ---------------------------------------------------------------------
-- 5. Prueba de ON DELETE CASCADE: borrar boleto y ver cascada en
--    check_in y equipaje (conteos antes y después)
-- ---------------------------------------------------------------------
BEGIN;
WITH objetivo AS (
    SELECT id_boleto FROM boleto LIMIT 1
)
SELECT
    (SELECT COUNT(*) FROM boleto WHERE id_boleto IN (SELECT id_boleto FROM objetivo)) AS boletos_antes,
    (SELECT COUNT(*) FROM check_in WHERE id_boleto IN (SELECT id_boleto FROM objetivo)) AS checkin_antes,
    (SELECT COUNT(*) FROM equipaje WHERE id_boleto IN (SELECT id_boleto FROM objetivo)) AS equipaje_antes;

WITH objetivo AS (
    SELECT id_boleto FROM boleto LIMIT 1
)
DELETE FROM boleto
WHERE id_boleto IN (SELECT id_boleto FROM objetivo);

SELECT COUNT(*) AS boletos_restantes FROM boleto;
SELECT COUNT(*) AS checkin_restantes FROM check_in;
SELECT COUNT(*) AS equipaje_restantes FROM equipaje;
ROLLBACK;

-- ---------------------------------------------------------------------
-- 6. Consultas de auditoría (deben devolver 0 filas)
-- ---------------------------------------------------------------------
-- 6a. Escalas sin vuelo padre válido (defensiva)
SELECT e.*
FROM escala e
LEFT JOIN vuelo v ON v.id_vuelo = e.id_vuelo
WHERE v.id_vuelo IS NULL;

-- 6b. Boletos con asiento duplicado en el mismo vuelo (debe ser 0 por uq_boleto_vuelo_asiento)
SELECT id_vuelo, numero_asiento, COUNT(*) AS repeticiones
FROM boleto
GROUP BY id_vuelo, numero_asiento
HAVING COUNT(*) > 1;

-- 6c. Tripulantes con campos obligatorios vacíos o nulos indebidos
SELECT id_tripulante, nombre, apellido_paterno, numero_licencia
FROM tripulante
WHERE btrim(nombre) = '' OR btrim(apellido_paterno) = '' OR btrim(numero_licencia) = '';
