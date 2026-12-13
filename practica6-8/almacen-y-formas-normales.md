# Almacén de datos y formas normales — Sismos (Prácticas 6–8)

## 1. Forma normal actual de cada dimensión
En un esquema dimensional (estrella/copo de nieve), las dimensiones suelen estar en **2FN o 3FN**, aunque con frecuencia conservan **dependencias transitivas** intencionales (por ejemplo, jerarquías geográficas o temporales desnormalizadas en una sola tabla de dimensión, como `estado -> municipio/región` o `fecha -> año/trimestre/mes`).

| Dimensión (ajustar al nombre real) | Atributos clave / descriptivos | Forma normal observada | Dependencia funcional / transitiva presente |
| :--- | :--- | :--- | :--- |
| `dim_tiempo` | `id_tiempo`, `fecha_utc`, `anio`, `mes`, `dia`, `trimestre` | 2FN / desnormalizada por conveniencia analítica | `fecha_utc -> anio, mes, dia, trimestre` (dependencia transitiva respecto a la clave subrogada `id_tiempo`) |
| `dim_ubicacion` | `id_ubicacion`, `estado`, `region_sismica`, `referencia_local` | 2FN / desnormalizada por jerarquía | `referencia_local -> estado, region_sismica` (dependencia transitiva si los atributos descriptivos dependen de otro atributo no clave) |
| `dim_magnitud_profundidad` | `id_rango`, `categoria_magnitud`, `rango_profundidad` | 3FN (si cada categoría depende solo de `id_rango`) | Sin dependencias transitivas relevantes si las etiquetas son propias del rango |

*(Reemplaza o agrega filas según las dimensiones exactas que tenga la base de datos de su fork de Sismos).*

## 2. Qué gana el almacén al conservar dependencias transitivas
- **Consultas analíticas más rápidas y simples:** Evita múltiples `JOIN` entre tablas de catálogo o jerarquías (como unir fecha con calendario o ubicación con región) al agrupar por año, mes o región sísmica.
- **Estabilidad histórica ante cambios de catálogo:** Si cambia una etiqueta descriptiva o clasificación en el origen, mantener atributos en la dimensión permite preservar cómo se reportaba el dato o controlar cambios según el tipo de dimensión.
- **Facilidad para herramientas OLAP y tableros:** Simplifica filtros, cortes (*slices/dices*) y agregaciones sobre millones o cientos de miles de eventos sísmicos.

## 3. Cuándo conviene desnormalizar y qué riesgos implica
- **Cuándo conviene:** Cuando las consultas OLAP frecuentes requieren uniones repetidas costosas sobre volúmenes grandes de datos y la lectura/agregación pesa más que la escritura individual.
- **Cuándo evitarlo / riesgos:** Si un atributo transitivo se actualiza con frecuencia y se copia en muchas filas, se corre el riesgo de **inconsistencias o anomalías de actualización** (por ejemplo, dos filas con la misma ubicación o fecha mostrando clasificaciones distintas) y mayor consumo de espacio. En esos casos, conviene evaluar si separar en copo de nieve o mantener una dimensión bien controlada compensa el costo de `JOIN`.
