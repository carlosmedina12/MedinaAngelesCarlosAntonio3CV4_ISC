# Trabajo individual — Prácticas 6–8# Trabajo individual — Prácticas 6–8

- **Alumno:** Carlos Antonio Medina Ángeles

## 1. Tres consultas propias en álgebra relacional (AeroDatos)

1. **Consulta individual 1 (Reunión externa izquierda):** Listar todas las rutas junto con los vuelos programados asociados (incluyendo rutas sin vuelos).
   - Álgebra: $ruta \mathbin{\text{⟕}}_{ruta.id\_ruta = vuelo.id\_ruta} vuelo$
   - SQL equivalente:
     ```sql
     SELECT r.id_ruta, r.codigo_origen, r.codigo_destino, v.id_vuelo, v.numero_vuelo
     FROM ruta r
     LEFT JOIN vuelo v ON r.id_ruta = v.id_ruta;
     ```
   - Captura RelaX: `[Insertar captura]`

2. **Consulta individual 2 (Selección y proyección en `equipaje`):** Obtener `id_boleto`, `numero_etiqueta` y `peso_kg` de equipaje facturado que supere los `20 kg`.
   - Álgebra: $\pi_{id\_boleto,\, numero\_etiqueta,\, peso\_kg}(\sigma_{tipo = 'FACTURADO' \land peso\_kg > 20}(equipaje))$
   - SQL equivalente:
     ```sql
     SELECT id_boleto, numero_etiqueta, peso_kg
     FROM equipaje
     WHERE tipo = 'FACTURADO'
       AND peso_kg > 20;
     ```
   - Captura RelaX: `[Insertar captura]`

3. **Consulta individual 3 (División $\div$):** Obtener los `id_boleto` que tienen registradas todas las etiquetas presentes en `equipaje`.
   - Álgebra: $\pi_{id\_boleto,\, numero\_etiqueta}(equipaje) \div \pi_{numero\_etiqueta}(equipaje)$
   - SQL equivalente:
     ```sql
     SELECT DISTINCT b.id_boleto
     FROM boleto b
     WHERE NOT EXISTS (
         SELECT DISTINCT e_all.numero_etiqueta
         FROM equipaje e_all
         WHERE NOT EXISTS (
             SELECT 1
             FROM equipaje e_b
             WHERE e_b.id_boleto = b.id_boleto
               AND e_b.numero_etiqueta = e_all.numero_etiqueta
         )
     );
     ```
   - Captura RelaX: `[Insertar captura]`

## 2. Explicación propia de la descomposición de la Parte 1
Al desnormalizar los datos de boleto, ruta y pasajero en una sola tabla (`reporte_boleto_desnorm`), se repiten atributos como `distancia_km` o `nombre_pasajero` en cada boleto, lo que abre la puerta a inconsistencias si se actualizan parcialmente. Al descomponer en `boleto_ruta_resumen_3fn` referenciando a `ruta` por `id_ruta`, se elimina la redundancia de los atributos de ruta y se conserva la información completa mediante la reunión (`JOIN`) por `id_ruta` sin perder filas ni dependencias funcionales relevantes.

- **Alumno:** Carlos Antonio Medina Ángeles

## 1. Tres consultas propias en álgebra relacional (AeroDatos)

1. **Consulta individual 1 (Reunión externa izquierda):** Listar todas las rutas junto con los vuelos programados asociados (incluyendo rutas sin vuelos).
   - Álgebra: $ruta \mathbin{\text{⟕}}_{ruta.id\_ruta = vuelo.id\_ruta} vuelo$
   - SQL equivalente:
     ```sql
     SELECT r.id_ruta, r.codigo_origen, r.codigo_destino, v.id_vuelo, v.numero_vuelo
     FROM ruta r
     LEFT JOIN vuelo v ON r.id_ruta = v.id_ruta;
     ```
   - Captura RelaX: `[Insertar captura]`

2. **Consulta individual 2 (Selección y proyección en `equipaje`):** Obtener `id_boleto`, `numero_etiqueta` y `peso_kg` de equipaje facturado que supere los `20 kg`.
   - Álgebra: $\pi_{id\_boleto,\, numero\_etiqueta,\, peso\_kg}(\sigma_{tipo = 'FACTURADO' \land peso\_kg > 20}(equipaje))$
   - SQL equivalente:
     ```sql
     SELECT id_boleto, numero_etiqueta, peso_kg
     FROM equipaje
     WHERE tipo = 'FACTURADO'
       AND peso_kg > 20;
     ```
   - Captura RelaX: `[Insertar captura]`

3. **Consulta individual 3 (División $\div$):** Obtener los `id_boleto` que tienen registradas todas las etiquetas presentes en `equipaje`.
   - Álgebra: $\pi_{id\_boleto,\, numero\_etiqueta}(equipaje) \div \pi_{numero\_etiqueta}(equipaje)$
   - SQL equivalente:
     ```sql
     SELECT DISTINCT b.id_boleto
     FROM boleto b
     WHERE NOT EXISTS (
         SELECT DISTINCT e_all.numero_etiqueta
         FROM equipaje e_all
         WHERE NOT EXISTS (
             SELECT 1
             FROM equipaje e_b
             WHERE e_b.id_boleto = b.id_boleto
               AND e_b.numero_etiqueta = e_all.numero_etiqueta
         )
     );
     ```
   - Captura RelaX: `[Insertar captura]`

## 2. Explicación propia de la descomposición de la Parte 1
Al desnormalizar los datos de boleto, ruta y pasajero en una sola tabla (`reporte_boleto_desnorm`), se repiten atributos como `distancia_km` o `nombre_pasajero` en cada boleto, lo que abre la puerta a inconsistencias si se actualizan parcialmente. Al descomponer en `boleto_ruta_resumen_3fn` referenciando a `ruta` por `id_ruta`, se elimina la redundancia de los atributos de ruta y se conserva la información completa mediante la reunión (`JOIN`) por `id_ruta` sin perder filas ni dependencias funcionales relevantes.
