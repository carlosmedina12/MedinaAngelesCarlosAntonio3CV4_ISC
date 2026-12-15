# Dependencias funcionales y normalización — AeroDatos (Prácticas 6–8)

## 1. Ejercicio 1.1 — Frases «cada fila es…» y evaluación de pautas informales

| Tabla | Frase «cada fila es…» | Pautas informales (semántica, anomalías, nulos, tuplas espurias) |
| :--- | :--- | :--- |
| `aeropuerto` | Cada fila es un aeropuerto identificado por su código IATA de 3 letras, con su nombre, ciudad y país. | Cumple las 4 pautas: entidad clara, sin anomalías de inserción/actualización/borrado, `pais` con default `'México'` y sin tuplas espurias. |
| `aeronave` | Cada fila es una aeronave física identificada por su matrícula, con modelo, fabricante y capacidad total. | Cumple las 4 pautas: evita mezclar datos del vuelo o del asiento en la aeronave. |
| `ruta` | Cada fila es una conexión directa entre un aeropuerto de origen y uno de destino distintos, con distancia en kilómetros. | Cumple las 4 pautas: `UNIQUE (codigo_origen, codigo_destino)` y `codigo_origen <> codigo_destino` evitan duplicados y lazos inválidos. |
| `vuelo` | Cada fila es una operación programada de un número de vuelo en una ruta y fecha/hora de salida, asignada a una aeronave y con un estado. | Cumple las 4 pautas: clave subrogada `id_vuelo` evita colisiones diarias del `numero_vuelo` y `llegada_estimada > salida_programada` protege coherencia temporal. |
| `escala` | Cada fila es una escala intermedia numerada (`numero_secuencia`) dentro de un `vuelo`, en un `aeropuerto` y con duración en minutos. | Cumple las 4 pautas: depende por identificación de `vuelo` y no repite datos del vuelo. |
| `asiento` | Cada fila es un asiento identificado por `numero_asiento` dentro de una `aeronave`, con clase y ubicación. | Cumple las 4 pautas: evita repetir el asiento por cada vuelo y mantiene independencia respecto a ventas. |
| `tripulante` | Cada fila es un integrante de tripulación (piloto o sobrecargo) con nombre completo, licencia única y tipo (`PILOTO` o `SOBRECARGO`). | Cumple las 4 pautas: `apellido_materno` puede ser nulo sin generar tuplas espurias, y el discriminador `tipo` sostiene la jerarquía disjunta. |
| `piloto` | Cada fila es un tripulante de tipo `PILOTO` con su tipo de licencia y horas de vuelo al mando. | Cumple las 4 pautas: solo almacena atributos propios de piloto vinculados a `(id_tripulante, tipo)`. |
| `sobrecargo` | Cada fila es un tripulante de tipo `SOBRECARGO` con su categoría y certificación de primeros auxilios. | Cumple las 4 pautas: separa atributos propios de sobrecargo sin columnas nulas en pilotos. |
| `sobrecargo_idioma` | Cada fila es un idioma dominado por un sobrecargo específico. | Cumple las 4 pautas: resuelve el atributo multivaluado idioma (R3) evitando listas separadas por comas o columnas repetidas. |
| `asignacion_tripulacion` | Cada fila es la asignación de un tripulante a un vuelo con un rol específico (`rol_en_vuelo`). | Cumple las 4 pautas: resuelve la relación N:M entre `vuelo` y `tripulante` sin redundancias. |
| `pasajero` | Cada fila es una persona registrada como pasajero con nombre completo, pasaporte único, fecha de nacimiento y nacionalidad. | Cumple las 4 pautas: la edad no se almacena (se calcula en `vw_pasajero_edad`), evitando datos derivados desactualizados. |
| `pasajero_telefono` | Cada fila es un número telefónico asociado a un pasajero. | Cumple las 4 pautas: modela teléfonos multivaluados de forma atómica. |
| `reservacion` | Cada fila es una reservación creada por un pasajero titular en una fecha/hora y con un estado. | Cumple las 4 pautas: separa al titular de la reservación de cada boleto/viajero. |
| `boleto` | Cada fila es un boleto emitido para una reservación, un pasajero viajero, un vuelo, una aeronave y un asiento, con precio y clase tarifaria. | Cumple las 4 pautas: `UNIQUE (id_vuelo, numero_asiento)` y `UNIQUE (id_vuelo, id_pasajero)` evitan doble venta o doble boleto del mismo pasajero en el mismo vuelo. |
| `check_in` | Cada fila es el registro de documentación/check-in único de un boleto, con fecha/hora y puerta de abordaje. | Cumple las 4 pautas: `UNIQUE (id_boleto)` impone la cardinalidad 1:1 (`0,1` a `1,1`) con `boleto`. |
| `equipaje` | Cada fila es una pieza de equipaje numerada (`numero_etiqueta`) asociada a un boleto, con tipo y peso en kg. | Cumple las 4 pautas: clave compuesta `(id_boleto, numero_etiqueta)` y peso acotado en `(0, 32]`. |

---

## 2. Ejercicio 1.2 — Dependencias funcionales (F), cierres y recubrimiento mínimo (F_min)

### Reglas de negocio y dependencias funcionales principales
Tomando como ejemplos centrales las tablas de operación y boletos:
- **En `vuelo`:**
  - $FD_1$: $\{id\_vuelo\} \rightarrow \{numero\_vuelo, id\_ruta, matricula\_aeronave, salida\_programada, llegada\_estimada, estado\}$
  - $FD_2$: $\{numero\_vuelo, salida\_programada\} \rightarrow \{id\_vuelo, id\_ruta, matricula\_aeronave, llegada\_estimada, estado\}$
  - $FD_3$: $\{id\_vuelo, matricula\_aeronave\} \rightarrow \{matricula\_aeronave\}$ (trivial)
- **En `boleto`:**
  - $FD_4$: $\{id\_boleto\} \rightarrow \{id\_reservacion, id\_pasajero, id\_vuelo, matricula\_aeronave, numero\_asiento, precio, clase\_tarifa\}$
  - $FD_5$: $\{id\_vuelo, numero\_asiento\} \rightarrow \{id\_boleto, id\_reservacion, id\_pasajero, matricula\_aeronave, precio, clase\_tarifa\}$
  - $FD_6$: $\{id\_vuelo, id\_pasajero\} \rightarrow \{id\_boleto, id\_reservacion, matricula\_aeronave, numero\_asiento, precio, clase\_tarifa\}$

### Cálculo de cierres de atributos para hallar claves candidatas
En `vuelo` con atributos $U_{vuelo} = \{id\_vuelo, numero\_vuelo, id\_ruta, matricula\_aeronave, salida\_programada, llegada\_estimada, estado\}$:
1. $\{id\_vuelo\}^+ = \{id\_vuelo\} \xrightarrow{FD_1} \{id\_vuelo, numero\_vuelo, id\_ruta, matricula\_aeronave, salida\_programada, llegada\_estimada, estado\} = U_{vuelo}$. **Es clave candidata.**
2. $\{numero\_vuelo, salida\_programada\}^+ \xrightarrow{FD_2} U_{vuelo}$. **Es clave candidata.**

En `boleto` con atributos $U_{boleto} = \{id\_boleto, id\_reservacion, id\_pasajero, id\_vuelo, matricula\_aeronave, numero\_asiento, precio, clase\_tarifa\}$:
1. $\{id\_boleto\}^+ \xrightarrow{FD_4} U_{boleto}$. **Es clave candidata.**
2. $\{id\_vuelo, numero\_asiento\}^+ \xrightarrow{FD_5} U_{boleto}$. **Es clave candidata.**
3. $\{id\_vuelo, id\_pasajero\}^+ \xrightarrow{FD_6} U_{boleto}$. **Es clave candidata.**

### Recubrimiento mínimo ($F_{min}$) y equivalencia con otro equipo
Para obtener $F_{min}$ a partir de un conjunto $F$:
1. Se reducen los lados derechos a un solo atributo (descomposición).
2. Se eliminan atributos extraños en los lados izquierdos verificando que el cierre no cambie.
3. Se eliminan dependencias redundantes comprobando si el atributo destino sigue estando en el cierre de $X$ bajo $F \setminus \{X \rightarrow A\}$.

**Comparación con el conjunto $G$ de otro equipo:** Dos conjuntos de dependencias funcionales $F$ y $G$ son equivalentes ($F \equiv G$) si cada dependencia de $F$ se deduce del cierre bajo $G$ ($X^+_G$) y cada dependencia de $G$ se deduce del cierre bajo $F$ ($Y^+_F$). Si otro equipo define una clave natural distinta o agrupa atributos de otra manera, se documenta explícitamente qué dependencias de $F$ están cubiertas en $G^+$ y cuáles en $F^+$.

---

## 3. Ejercicio 1.3 — Formas normales del esquema y caso de desnormalización + migración

### Estado de normalización del esquema actual
Todas las tablas del esquema base están diseñadas en **3FN / BCNF**:
- No hay grupos repetitivos ni multivaluados incrustados (**1FN**).
- Toda relación con clave compuesta no tiene dependencias parciales sobre una parte de la clave (**2FN**).
- Todo determinante no trivial es superclave de la tabla (**3FN / BCNF**).

### Tabla desnormalizada a propósito y su normalización
Para demostrar el ciclo completo de anomalías y normalización en `AeroDatos`, se crea en la migración la tabla desnormalizada `reporte_boleto_desnorm` (mezclando datos del boleto, pasajero, vuelo y ruta en una sola tabla), se observan sus anomalías y se normaliza separando `ruta` y `pasajero` / `vuelo` / `boleto` sin pérdida de información (`JOIN` sin pérdida) ni pérdida de dependencias.
