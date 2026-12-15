# Integridad referencial y claves foráneas — AeroDatos (Práctica 5)

## 1. Catálogo de claves foráneas del esquema

| Tabla hija | Columna(s) FK | Tabla padre y columna(s) | Nulabilidad | `ON DELETE` | `ON UPDATE` | Justificación de diseño |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `ruta` | `codigo_origen` | `aeropuerto(codigo_iata)` | `NOT NULL` | `RESTRICT` | `CASCADE` | No borrar aeropuertos con rutas activas; propagar cambio de código si aplica. |
| `ruta` | `codigo_destino` | `aeropuerto(codigo_iata)` | `NOT NULL` | `RESTRICT` | `CASCADE` | Igual que origen: protege rutas históricas/activas. |
| `vuelo` | `id_ruta` | `ruta(id_ruta)` | `NOT NULL` | `RESTRICT` | `CASCADE` | Evita borrar rutas que ya tienen vuelos programados o ejecutados. |
| `vuelo` | `matricula_aeronave` | `aeronave(matricula)` | `NOT NULL` | `RESTRICT` | `CASCADE` | Evita borrar aeronaves vinculadas a vuelos. |
| `escala` | `id_vuelo` | `vuelo(id_vuelo)` | `NOT NULL` | `CASCADE` | `CASCADE` | Entidad débil (R8): si se elimina el vuelo, sus escalas carecen de sentido. |
| `escala` | `codigo_aeropuerto` | `aeropuerto(codigo_iata)` | `NOT NULL` | `RESTRICT` | `CASCADE` | Protege aeropuertos referenciados como escala. |
| `asiento` | `matricula_aeronave` | `aeronave(matricula)` | `NOT NULL` | `CASCADE` | `CASCADE` | Entidad débil (R8): los asientos pertenecen a la aeronave. |
| `piloto` | `(id_tripulante, tipo)` | `tripulante(id_tripulante, tipo)` | `NOT NULL` | `CASCADE` | `CASCADE` | Subtipo disjunto (R9): al borrar el tripulante o cambiar su tipo se sincroniza. |
| `sobrecargo` | `(id_tripulante, tipo)` | `tripulante(id_tripulante, tipo)` | `NOT NULL` | `CASCADE` | `CASCADE` | Subtipo disjunto (R9): mantiene disyunción con `PILOTO`. |
| `sobrecargo_idioma` | `id_tripulante` | `sobrecargo(id_tripulante)` | `NOT NULL` | `CASCADE` | `CASCADE` | Multivaluado (R3): los idiomas pertenecen al sobrecargo. |
| `asignacion_tripulacion` | `id_vuelo` | `vuelo(id_vuelo)` | `NOT NULL` | `CASCADE` | `CASCADE` | Al eliminar un vuelo se eliminan sus asignaciones de tripulación. |
| `asignacion_tripulacion` | `id_tripulante` | `tripulante(id_tripulante)` | `NOT NULL` | `RESTRICT` | `CASCADE` | Impide borrar un tripulante si tiene asignaciones registradas. |
| `pasajero_telefono` | `id_pasajero` | `pasajero(id_pasajero)` | `NOT NULL` | `CASCADE` | `CASCADE` | Multivaluado (R3): teléfonos asociados al pasajero. |
| `reservacion` | `id_pasajero` | `pasajero(id_pasajero)` | `NOT NULL` | `RESTRICT` | `CASCADE` | No borrar al pasajero titular si tiene reservaciones registradas. |
| `boleto` | `id_reservacion` | `reservacion(id_reservacion)` | `NOT NULL` | `CASCADE` | `CASCADE` | Si se elimina la reservación, se eliminan los boletos ligados a ella. |
| `boleto` | `id_pasajero` | `pasajero(id_pasajero)` | `NOT NULL` | `RESTRICT` | `CASCADE` | Protege el historial de pasajeros que viajaron. |
| `boleto` | `(id_vuelo, matricula_aeronave)` | `vuelo(id_vuelo, matricula_aeronave)` | `NOT NULL` | `RESTRICT` | `CASCADE` | Garantiza que el boleto corresponda a la aeronave asignada al vuelo. |
| `boleto` | `(matricula_aeronave, numero_asiento)` | `asiento(matricula_aeronave, numero_asiento)` | `NOT NULL` | `RESTRICT` | `CASCADE` | Garantiza que el asiento exista en la aeronave del vuelo. |
| `check_in` | `id_boleto` | `boleto(id_boleto)` | `NOT NULL` | `CASCADE` | `CASCADE` | Relación 1:1 (R6): el check-in depende directamente del boleto. |
| `equipaje` | `id_boleto` | `boleto(id_boleto)` | `NOT NULL` | `CASCADE` | `CASCADE` | Entidad débil (R8): el equipaje pertenece al boleto. |

## 2. Notas sobre acciones referenciales y transacciones
- En este esquema ninguna FK usa `SET NULL` porque las columnas referenciadas son `NOT NULL`.
- Las pruebas de modificación y borrado se ejecutan dentro de bloques transaccionales (`BEGIN` / `ROLLBACK` o `SAVEPOINT`) para dejar la base limpia tras capturar evidencia de conteos y errores.
