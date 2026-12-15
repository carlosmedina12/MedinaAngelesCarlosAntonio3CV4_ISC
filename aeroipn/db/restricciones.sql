CREATE OR REPLACE FUNCTION validar_especializacion_vuelo()
RETURNS TRIGGER AS $$
DECLARE
    vuelo_id BIGINT;
    total_tipos INTEGER;
BEGIN
    IF TG_OP = 'DELETE' THEN
        vuelo_id := OLD.id_vuelo;
    ELSE
        vuelo_id := NEW.id_vuelo;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM vuelo
        WHERE id_vuelo = vuelo_id
    ) THEN
        RETURN NULL;
    END IF;

    SELECT
        (SELECT COUNT(*) FROM vuelo_nacional
         WHERE id_vuelo = vuelo_id)
        +
        (SELECT COUNT(*) FROM vuelo_internacional
         WHERE id_vuelo = vuelo_id)
        +
        (SELECT COUNT(*) FROM vuelo_charter
         WHERE id_vuelo = vuelo_id)
    INTO total_tipos;

    IF total_tipos <> 1 THEN
        RAISE EXCEPTION
            'El vuelo % debe pertenecer a exactamente una especializacion',
            vuelo_id;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;


CREATE CONSTRAINT TRIGGER especializacion_vuelo
AFTER INSERT OR UPDATE ON vuelo
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION validar_especializacion_vuelo();


CREATE CONSTRAINT TRIGGER especializacion_nacional
AFTER INSERT OR DELETE ON vuelo_nacional
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION validar_especializacion_vuelo();


CREATE CONSTRAINT TRIGGER especializacion_internacional
AFTER INSERT OR DELETE ON vuelo_internacional
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION validar_especializacion_vuelo();


CREATE CONSTRAINT TRIGGER especializacion_charter
AFTER INSERT OR DELETE ON vuelo_charter
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION validar_especializacion_vuelo();
-- Evitar reservaciones activas duplicadas

CREATE UNIQUE INDEX IF NOT EXISTS
    uq_reservacion_activa
ON reservacion (id_pasajero, id_vuelo)
WHERE estado IN ('pendiente', 'confirmada');