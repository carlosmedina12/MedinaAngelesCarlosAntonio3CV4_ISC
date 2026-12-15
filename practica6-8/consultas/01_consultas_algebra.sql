-- =====================================================================
-- 01_consultas_algebra.sql
-- Consultas equivalentes a las expresiones de álgebra relacional
-- (AeroDatos + Sismos) para ejecución en PostgreSQL 16.
-- =====================================================================

-- ---------------------------------------------------------------------
-- AERODATOS (13 consultas)
-- ---------------------------------------------------------------------

-- Q01 [sigma / pi]: Aeropuertos ubicados en México mostrando código IATA y ciudad.
-- Álgebra: pi_{codigo_iata, ciudad}(sigma_{pais = 'México'}(aeropuerto))
SELECT codigo_iata, ciudad
FROM aeropuerto
WHERE pais = 'México';

-- Q02 [sigma / pi]: Vuelos completados mostrando número de vuelo y aeronave.
-- Álgebra: pi_{numero_vuelo, matricula_aeronave}(sigma_{estado = 'COMPLETADO'}(vuelo))
SELECT numero_vuelo, matricula_aeronave
FROM vuelo
WHERE estado = 'COMPLETADO';

-- Q03 [sigma / pi]: Boletos de clase ejecutiva con precio mayor o igual a 2500.
-- Álgebra: pi_{id_boleto, id_vuelo, precio}(sigma_{clase_tarifa = 'EJECUTIVA' and precio >= 2500}(boleto))
SELECT id_boleto, id_vuelo, precio
FROM boleto
WHERE clase_tarifa = 'EJECUTIVA'
  AND precio >= 2500;

-- Q04 [union]: IDs de pasajeros que tienen reservación o emitieron boleto.
-- Álgebra: pi_{id_pasajero}(reservacion) union pi_{id_pasajero}(boleto)
SELECT id_pasajero FROM reservacion
UNION
SELECT id_pasajero FROM boleto;

-- Q05 [diferencia]: IDs de pasajeros con reservación pero sin boleto registrado.
-- Álgebra: pi_{id_pasajero}(reservacion) - pi_{id_pasajero}(boleto)
SELECT id_pasajero FROM reservacion
EXCEPT
SELECT id_pasajero FROM boleto;

-- Q06 [interseccion]: IDs de pasajeros que tienen tanto reservación como boleto.
-- Álgebra: pi_{id_pasajero}(reservacion) intersect pi_{id_pasajero}(boleto)
SELECT id_pasajero FROM reservacion
INTERSECT
SELECT id_pasajero FROM boleto;

-- Q07 [producto cartesiano]: Combinación de estados de vuelo y clases de tarifa.
-- Álgebra: pi_{estado}(vuelo) x pi_{clase_tarifa}(boleto)
SELECT v.estado, b.clase_tarifa
FROM (SELECT DISTINCT estado FROM vuelo) v
CROSS JOIN (SELECT DISTINCT clase_tarifa FROM boleto) b;

-- Q08 [reunion natural / equi-join]: Boletos con número de vuelo y estado del vuelo.
-- Álgebra: boleto |x|_{boleto.id_vuelo = vuelo.id_vuelo} vuelo
SELECT b.id_boleto, b.id_pasajero, b.precio, v.numero_vuelo, v.estado
FROM boleto b
JOIN vuelo v ON b.id_vuelo = v.id_vuelo;

-- Q09 [theta-join]: Pares de vuelos distintos donde el primero sale antes que el segundo.
-- Álgebra: vuelo |x|_{v1.id_vuelo < v2.id_vuelo and v1.salida_programada < v2.salida_programada} vuelo
SELECT v1.id_vuelo AS vuelo_temprano,
       v2.id_vuelo AS vuelo_posterior,
       v1.salida_programada
FROM vuelo v1
JOIN vuelo v2
  ON v1.id_vuelo < v2.id_vuelo
 AND v1.salida_programada < v2.salida_programada;

-- Q10 [reunion externa izquierda]: Todos los boletos y su check-in si existe.
-- Álgebra: boleto left outer join_{boleto.id_boleto = check_in.id_boleto} check_in
SELECT b.id_boleto, b.id_pasajero, c.id_check_in, c.puerta_abordaje
FROM boleto b
LEFT JOIN check_in c ON b.id_boleto = c.id_boleto;

-- Q11 [agrupacion gamma]: Total de boletos y suma de precios por clase tarifaria.
-- Álgebra: gamma_{clase_tarifa; count(id_boleto) -> total_boletos, sum(precio) -> monto_total}(boleto)
SELECT clase_tarifa,
       COUNT(id_boleto) AS total_boletos,
       COALESCE(SUM(precio), 0) AS monto_total
FROM boleto
GROUP BY clase_tarifa;

-- Q12 [agrupacion gamma]: Cantidad de rutas por aeropuerto de origen.
-- Álgebra: gamma_{codigo_origen; count(id_ruta) -> total_rutas}(ruta)
SELECT codigo_origen,
       COUNT(id_ruta) AS total_rutas
FROM ruta
GROUP BY codigo_origen;

-- Q13 [division]: Pasajeros que han comprado boletos en TODOS los vuelos que tienen al menos un boleto.
-- Álgebra: pi_{id_pasajero, id_vuelo}(boleto) / pi_{id_vuelo}(boleto)
SELECT p.id_pasajero
FROM pasajero p
WHERE NOT EXISTS (
    SELECT DISTINCT b_all.id_vuelo
    FROM boleto b_all
    WHERE NOT EXISTS (
        SELECT 1
        FROM boleto b_p
        WHERE b_p.id_pasajero = p.id_pasajero
          AND b_p.id_vuelo = b_all.id_vuelo
    )
);

-- ---------------------------------------------------------------------
-- SISMOS (3 consultas equivalentes sobre tabla de sismos del proyecto)
-- ---------------------------------------------------------------------

-- S01: Sismos con magnitud mayor o igual a 4.5 ordenados por fecha.
-- Álgebra: pi_{fecha_utc, hora_utc, magnitud, profundidad}(sigma_{magnitud >= 4.5}(sismos))
SELECT fecha_utc, hora_utc, magnitud, profundidad
FROM sismos
WHERE magnitud >= 4.5
ORDER BY fecha_utc DESC, hora_utc DESC;

-- S02: Conteo de sismos y profundidad promedio por año.
-- Álgebra: gamma_{anio; count(*) -> total_sismos, avg(profundidad) -> prof_promedio}(sismos)
SELECT EXTRACT(YEAR FROM fecha_utc)::INT AS anio,
       COUNT(*) AS total_sismos,
       ROUND(AVG(profundidad)::numeric, 2) AS prof_promedio
FROM sismos
GROUP BY anio
ORDER BY anio;

-- S03: Sismos superficiales (< 30 km) con magnitud >= 4.0.
-- Álgebra: pi_{fecha_utc, magnitud, latitud, longitud, profundidad}(sigma_{profundidad < 30 and magnitud >= 4.0}(sismos))
SELECT fecha_utc, magnitud, latitud, longitud, profundidad
FROM sismos
WHERE profundidad < 30
  AND magnitud >= 4.0;
