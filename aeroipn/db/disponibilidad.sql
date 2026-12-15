-- Vista de disponibilidad de vuelos

CREATE OR REPLACE VIEW disponibilidad_vuelos AS
SELECT
    v.id_vuelo,
    v.numero_vuelo,
    v.origen_iata,
    v.destino_iata,
    v.fecha_salida,
    v.hora_salida,
    v.estado,
    v.capacidad,

    COUNT(r.id_reservacion) FILTER (
        WHERE r.estado IN ('pendiente', 'confirmada')
    ) AS lugares_reservados,

    CASE
        WHEN v.estado = 'programado' THEN
            v.capacidad - COUNT(r.id_reservacion) FILTER (
                WHERE r.estado IN ('pendiente', 'confirmada')
            )
        ELSE 0
    END AS lugares_disponibles

FROM vuelo v

LEFT JOIN reservacion r
    ON v.id_vuelo = r.id_vuelo

GROUP BY v.id_vuelo;


-- Funcion para evitar sobreventas

CREATE OR REPLACE FUNCTION validar_disponibilidad()
RETURNS TRIGGER AS $$
DECLARE
    capacidad_vuelo INTEGER;
    estado_vuelo VARCHAR(20);
    reservaciones_activas INTEGER;
BEGIN
    IF NEW.estado IN ('pendiente', 'confirmada') THEN

        SELECT capacidad, estado
        INTO capacidad_vuelo, estado_vuelo
        FROM vuelo
        WHERE id_vuelo = NEW.id_vuelo
        FOR UPDATE;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'El vuelo no existe';
        END IF;

        IF estado_vuelo <> 'programado' THEN
            RAISE EXCEPTION
                'El vuelo no esta disponible';
        END IF;

        SELECT COUNT(*)
        INTO reservaciones_activas
        FROM reservacion
        WHERE id_vuelo = NEW.id_vuelo
        AND estado IN ('pendiente', 'confirmada')
        AND id_reservacion IS DISTINCT FROM
            NEW.id_reservacion;

        IF reservaciones_activas >= capacidad_vuelo THEN
            RAISE EXCEPTION
                'No hay lugares disponibles en este vuelo';
        END IF;

    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


-- Trigger de disponibilidad

CREATE TRIGGER controlar_disponibilidad
BEFORE INSERT OR UPDATE ON reservacion
FOR EACH ROW
EXECUTE FUNCTION validar_disponibilidad();