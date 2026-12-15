# Ejercicio individual de integridad referencial — Práctica 5

- **Alumno:** Carlos Antonio Medina Ángeles
- **Proyecto:** AeroDatos (PostgreSQL 16)
- **Relación elegida:** `reservacion (id_reservacion)` <-- `boleto (id_reservacion)` (`fk_boleto_reservacion`)

## 1. Comportamiento original del esquema
En el `esquema.sql` original, `fk_boleto_reservacion` está definida con `ON DELETE CASCADE`, mientras que `check_in` (`fk_check_in_boleto`) y `equipaje` (`fk_equipaje_boleto`) también tienen `ON DELETE CASCADE` desde `boleto`.

## 2. Modificación de política en copia de prueba
Sobre una copia de prueba de la base de datos se cambió temporalmente la regla a `ON DELETE RESTRICT`:

```sql
BEGIN;

ALTER TABLE boleto
    DROP CONSTRAINT fk_boleto_reservacion,
    ADD CONSTRAINT fk_boleto_reservacion
        FOREIGN KEY (id_reservacion)
        REFERENCES reservacion (id_reservacion)
        ON DELETE RESTRICT ON UPDATE CASCADE;

-- Intento de borrar una reservación que ya tiene boletos asociados
DELETE FROM reservacion
WHERE id_reservacion = [ID_RESERVACION_CON_BOLETOS];

ROLLBACK;
