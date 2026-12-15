# Práctica 3 — Transformación EER a Modelo Relacional: AeroDatos (AEROIPN)

**Equipo (3CV4_ISC — ESCOM, IPN):**
- Medina Angeles Carlos Antonio
- Campos Ramírez Daniela
- Rivera Martínez Carlos

## 1. Inventario del modelo EER y transformación (R1–R9)
- **Entidades fuertes (R1):** `aeropuerto`, `aeronave`, `pasajero`, `reservacion`, `boleto`.
- **Relaciones 1:N, 1:1 e integración (R4, R6, R7):**
  - `ruta`: vincula origen y destino hacia `aeropuerto` (`codigo_origen <> codigo_destino`).
  - `vuelo`: depende de `ruta` y `aeronave`; define `UNIQUE (id_vuelo, matricula_aeronave)`.
  - `boleto`: conecta `reservacion`, `pasajero`, `(id_vuelo, matricula_aeronave)` y `(matricula_aeronave, numero_asiento)` con unicidad por `(id_vuelo, numero_asiento)` y `(id_vuelo, id_pasajero)`.
  - `check_in`: relación 1:1 (`0,1` en `boleto` a `1,1` en `check_in`) mediante `id_boleto` único.
- **Entidades débiles (R8):** `escala` (discriminador `numero_secuencia`), `asiento` (discriminador `numero_asiento`) y `equipaje` (discriminador `numero_etiqueta`), todas con `ON DELETE CASCADE` desde su entidad propietaria.
- **Jerarquía y multivaluados (R2, R3, R5, R9):**
  - `tripulante` con discriminador `tipo` (`PILOTO`, `SOBRECARGO`) y `UNIQUE (id_tripulante, tipo)` para especialización disjunta y total en `piloto` y `sobrecargo`.
  - Atributos multivaluados en `sobrecargo_idioma` y `pasajero_telefono`.
  - Relación N:M `asignacion_tripulacion` entre `vuelo` y `tripulante` con atributo `rol_en_vuelo`.
  - Atributos derivados modelados mediante vistas (`vw_pasajero_edad` y `vw_horas_tripulante`).

## 2. Justificación de decisiones de diseño
- Se usa `id_vuelo` como clave subrogada porque el número de vuelo se repite en distintas fechas y salidas.
- La restricción `UNIQUE (id_vuelo, matricula_aeronave)` y la FK compuesta en `boleto` impiden asignar un asiento de otra aeronave distinta a la que opera el vuelo.
- La FK compuesta `(id_tripulante, tipo)` asegura que un registro en `piloto` o `sobrecargo` coincida exactamente con su tipo en `tripulante`.

## 3. Diccionario de datos resumido
- `aeropuerto` (`codigo_iata` PK, `nombre`, `ciudad`, `pais`).
- `aeronave` (`matricula` PK, `modelo`, `fabricante`, `capacidad_total`).
- `ruta` (`id_ruta` PK, `codigo_origen` FK, `codigo_destino` FK, `distancia_km`).
- `vuelo` (`id_vuelo` PK, `numero_vuelo`, `id_ruta` FK, `matricula_aeronave` FK, `salida_programada`, `llegada_estimada`, `estado`).
- `escala` (`id_vuelo`, `numero_secuencia` PK, `codigo_aeropuerto` FK, `duracion_min`).
- `asiento` (`matricula_aeronave`, `numero_asiento` PK, `clase`, `ubicacion`).
- `tripulante` (`id_tripulante` PK, `nombre`, `apellido_paterno`, `apellido_materno`, `numero_licencia`, `tipo`).
- `piloto` (`id_tripulante` PK/FK, `tipo`, `tipo_licencia`, `horas_vuelo_comando`).
- `sobrecargo` (`id_tripulante` PK/FK, `tipo`, `categoria`, `certificacion_primeros_auxilios`).
- `sobrecargo_idioma` (`id_tripulante`, `idioma` PK/FK).
- `asignacion_tripulacion` (`id_vuelo`, `id_tripulante` PK/FK, `rol_en_vuelo`).
- `pasajero` (`id_pasajero` PK, `nombre`, `apellido_paterno`, `apellido_materno`, `numero_pasaporte`, `fecha_nacimiento`, `nacionalidad`).
- `pasajero_telefono` (`id_pasajero`, `telefono` PK/FK).
- `reservacion` (`id_reservacion` PK, `id_pasajero` FK, `fecha_reservacion`, `estado`).
- `boleto` (`id_boleto` PK, `id_reservacion` FK, `id_pasajero` FK, `id_vuelo` FK, `matricula_aeronave` FK, `numero_asiento` FK, `precio`, `clase_tarifa`).
- `check_in` (`id_check_in` PK, `id_boleto` FK/UNIQUE, `fecha_hora`, `puerta_abordaje`).
- `equipaje` (`id_boleto`, `numero_etiqueta` PK/FK, `tipo`, `peso_kg`).

## 4. Comparativa con el proyecto Sismos
- **Enfoque:** AeroDatos gestiona transacciones operativas de reservas, asignación de asientos, tripulación y equipaje con alta integridad referencial y de unicidad; Sismos se orienta al análisis y consulta de eventos sísmicos y métricas/dimensiones.
- **Modelado:** AeroDatos combina entidades débiles dependientes de identificación (`escala`, `asiento`, `equipaje`), jerarquía disjunta (`tripulante`) y reglas de negocio en cada transacción (`boleto`, `vuelo`), mientras que el esquema de Sismos prioriza estructuras analíticas para agregaciones y conteos de registros.