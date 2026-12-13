# Álgebra relacional — AeroDatos y Sismos (Prácticas 6–8)

## 1. Ejercicio 2.2 — Consultas sobre AeroDatos (13 consultas)

Para cada consulta se indica la pregunta en una línea, la expresión en álgebra relacional (y su notación compatible con **RelaX**), el espacio para captura de RelaX (árbol y resultado) y la consulta SQL equivalente en `practica6-8/consultas/01_consultas_algebra.sql`.

- **Q01 ($\sigma / \pi$):** Aeropuertos ubicados en México mostrando código IATA y ciudad.
  - Álgebra: $\pi_{codigo\_iata,\, ciudad}(\sigma_{pais = 'México'}(aeropuerto))$
  - RelaX: `π codigo_iata, ciudad (σ pais = 'México' (aeropuerto))`
  - Captura RelaX (árbol y resultado): `[Insertar captura de RelaX para Q01]`
- **Q02 ($\sigma / \pi$):** Vuelos completados mostrando número de vuelo y aeronave.
  - Álgebra: $\pi_{numero\_vuelo,\, matricula\_aeronave}(\sigma_{estado = 'COMPLETADO'}(vuelo))$
  - RelaX: `π numero_vuelo, matricula_aeronave (σ estado = 'COMPLETADO' (vuelo))`
  - Captura RelaX (árbol y resultado): `[Insertar captura de RelaX para Q02]`
- **Q03 ($\sigma / \pi$):** Boletos de clase ejecutiva con precio mayor o igual a 2500.
  - Álgebra: $\pi_{id\_boleto,\, id\_vuelo,\, precio}(\sigma_{clase\_tarifa = 'EJECUTIVA' \land precio \ge 2500}(boleto))$
  - RelaX: `π id_boleto, id_vuelo, precio (σ clase_tarifa = 'EJECUTIVA' and precio >= 2500 (boleto))`
  - Captura RelaX (árbol y resultado): `[Insertar captura de RelaX para Q03]`
- **Q04 ($\cup$):** IDs de pasajeros que tienen reservación o emitieron boleto.
  - Álgebra: $\pi_{id\_pasajero}(reservacion) \cup \pi_{id\_pasajero}(boleto)$
  - RelaX: `(π id_pasajero (reservacion)) ∪ (π id_pasajero (boleto))`
  - Captura RelaX (árbol y resultado): `[Insertar captura de RelaX para Q04]`
- **Q05 ($-$):** IDs de pasajeros con reservación pero sin boleto registrado.
  - Álgebra: $\pi_{id\_pasajero}(reservacion) - \pi_{id\_pasajero}(boleto)$
  - RelaX: `(π id_pasajero (reservacion)) - (π id_pasajero (boleto))`
  - Captura RelaX (árbol y resultado): `[Insertar captura de RelaX para Q05]`
- **Q06 ($\cap$):** IDs de pasajeros que tienen tanto reservación como boleto.
  - Álgebra: $\pi_{id\_pasajero}(reservacion) \cap \pi_{id\_pasajero}(boleto)$
  - RelaX: `(π id_pasajero (reservacion)) ∩ (π id_pasajero (boleto))`
  - Captura RelaX (árbol y resultado): `[Insertar captura de RelaX para Q06]`
- **Q07 ($\times$):** Combinación de estados de vuelo y clases de tarifa.
  - Álgebra: $\pi_{estado}(vuelo) \times \pi_{clase\_tarifa}(boleto)$
  - RelaX: `(π estado (vuelo)) × (π clase_tarifa (boleto))`
  - Captura RelaX (árbol y resultado): `[Insertar captura de RelaX para Q07]`
- **Q08 (Reunión natural / equi-join):** Boletos con número de vuelo y estado del vuelo.
  - Álgebra: $boleto \bowtie_{boleto.id\_vuelo = vuelo.id\_vuelo} vuelo$
  - RelaX: `boleto ⋈ boleto.id_vuelo = vuelo.id_vuelo vuelo`
  - Captura RelaX (árbol y resultado): `[Insertar captura de RelaX para Q08]`
- **Q09 (Theta-join):** Pares de vuelos distintos donde el primero sale antes que el segundo.
  - Álgebra: $vuelo \bowtie_{v1.id\_vuelo < v2.id\_vuelo \land v1.salida\_programada < v2.salida\_programada} vuelo$
  - RelaX: `[Ajustar alias/columnas según grupo.txt para theta-join]`
  - Captura RelaX (árbol y resultado): `[Insertar captura de RelaX para Q09]`
- **Q10 (Reunión externa izquierda):** Todos los boletos y su check-in si existe.
  - Álgebra: $boleto \mathbin{\text{⟕}}_{boleto.id\_boleto = check\_in.id\_boleto} check\_in$
  - RelaX: `boleto ⟕ boleto.id_boleto = check_in.id_boleto check_in`
  - Captura RelaX (árbol y resultado): `[Insertar captura de RelaX para Q10]`
- **Q11 ($\gamma$):** Total de boletos y suma de precios por clase tarifaria.
  - Álgebra: $\gamma_{clase\_tarifa;\, count(id\_boleto) \rightarrow total\_boletos,\, sum(precio) \rightarrow monto\_total}(boleto)$
  - RelaX: `γ clase_tarifa; count(id_boleto)->total_boletos, sum(precio)->monto_total (boleto)`
  - Captura RelaX (árbol y resultado): `[Insertar captura de RelaX para Q11]`
- **Q12 ($\gamma$):** Cantidad de rutas por aeropuerto de origen.
  - Álgebra: $\gamma_{codigo\_origen;\, count(id\_ruta) \rightarrow total\_rutas}(ruta)$
  - RelaX: `γ codigo_origen; count(id_ruta)->total_rutas (ruta)`
  - Captura RelaX (árbol y resultado): `[Insertar captura de RelaX para Q12]`
- **Q13 (División $\div$):** Pasajeros que han comprado boletos en todos los vuelos presentes en `boleto`.
  - Álgebra: $\pi_{id\_pasajero,\, id\_vuelo}(boleto) \div \pi_{id\_vuelo}(boleto)$
  - RelaX: `(π id_pasajero, id_vuelo (boleto)) ÷ (π id_vuelo (boleto))`
  - Captura RelaX (árbol y resultado): `[Insertar captura de RelaX para Q13]`

---

## 2. Ejercicio 2.3 — Consultas de Sismos, árbol y operador más pesado

1. **Sismos relevantes ($\ge 4.5$):** $\pi_{fecha\_utc,\, hora\_utc,\, magnitud,\, profundidad}(\sigma_{magnitud \ge 4.5}(sismos))$
   - Árbol: `sismos` $\rightarrow$ $\sigma_{magnitud \ge 4.5}$ $\rightarrow$ $\pi_{fecha\_utc,\, hora\_utc,\, magnitud,\, profundidad}$.
   - Operador más pesado: El filtrado/escaneo sobre la tabla completa de eventos sísmicos ($\sigma$ sobre el catálogo), sobre todo cuando no hay índice en `magnitud`.
2. **Resumen anual por profundidad:** $\gamma_{anio;\, count(*) \rightarrow total\_sismos,\, avg(profundidad) \rightarrow prof\_promedio}(sismos)$
   - Árbol: `sismos` $\rightarrow$ $\gamma_{anio,\, count,\, avg}$.
   - Operador más pesado: La agrupación y agregación ($\gamma$) sobre todo el volumen histórico de filas para calcular conteos y promedios.
3. **Sismos superficiales significativos:** $\pi_{fecha\_utc,\, magnitud,\, latitud,\, longitud,\, profundidad}(\sigma_{profundidad < 30 \land magnitud \ge 4.0}(sismos))$
   - Árbol: `sismos` $\rightarrow$ $\sigma_{profundidad < 30 \land magnitud \ge 4.0}$ $\rightarrow$ $\pi_{...}$.
   - Operador más pesado: La selección ($\sigma$) con doble predicado sobre el catálogo sísmico completo.
