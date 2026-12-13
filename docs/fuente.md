# Fuente de datos — AeroDatos (Práctica 4)

## 1. Referencia bibliográfica (APA 7.ª ed.)
[Apellido(s) o Institución]. ([Año]). *[Título del conjunto de datos]* [Conjunto de datos]. [Repositorio / Portal / Fuente]. [URL o DOI]

- **Licencia / términos de uso:** [Indicar licencia abierta o condiciones de uso académico]
- **Fecha de consulta / descarga:** [YYYY-MM-DD]

## 2. Descripción del archivo original
- **Archivo(s):** `[nombre_archivo.csv]`
- **Tamaño aproximado:** [p. ej., 12 MB]
- **Número de registros / filas:** [p. ej., 50,000 filas]
- **Separador / codificación:** CSV separado por comas (`,`), UTF-8.

## 3. Correspondencia de campos (Origen -> AeroDatos)

| Columna / campo origen | Tabla destino en `AeroDatos` | Columna destino | Tipo / regla aplicada |
| :--- | :--- | :--- | :--- |
| `[campo_origen_iata]` | `aeropuerto` | `codigo_iata` | `CHAR(3)`, mayúsculas (`^[A-Z]{3}$`) |
| `[campo_origen_nombre]` | `aeropuerto` | `nombre` | `VARCHAR(100)`, `NOT NULL` |
| `[campo_origen_ciudad]` | `aeropuerto` | `ciudad` | `VARCHAR(80)`, `NOT NULL` |
| `[campo_origen_pais]` | `aeropuerto` | `pais` | `VARCHAR(60)`, default `'México'` |
| `[campo_aeronave_mat]` | `aeronave` | `matricula` | `VARCHAR(10)`, `NOT NULL` |
| `[campo_aeronave_mod]` | `aeronave` | `modelo` | `VARCHAR(50)`, `NOT NULL` |
| `[campo_aeronave_fab]` | `aeronave` | `fabricante` | `VARCHAR(50)`, `NOT NULL` |
| `[campo_aeronave_cap]` | `aeronave` | `capacidad_total` | `SMALLINT > 0` |
| `[campo_ruta_dist]` | `ruta` | `distancia_km` | `INTEGER > 0`, origen <> destino |
| `[campo_vuelo_num]` | `vuelo` | `numero_vuelo` | `VARCHAR(8)` + `salida_programada` |
| `[campo_pasajero_nom]` | `pasajero` | `nombre`, `apellido_paterno`, `apellido_materno` | Separación de nombre compuesto (R2) |
| `[campo_pasajero_doc]` | `pasajero` | `numero_pasaporte` | `VARCHAR(20)`, `UNIQUE` |
| `[campo_pasajero_nac]` | `pasajero` | `fecha_nacimiento` | `DATE >= '1900-01-01'` (edad en `vw_pasajero_edad`) |
| `[campo_boleto_precio]` | `boleto` | `precio`, `clase_tarifa` | `NUMERIC(10,2) >= 0` |

### Columnas ignoradas y justificación
- `[columna_x]`: Se omite porque no corresponde a una entidad del modelo relacional actual o es un campo calculado/redundante.
- `[columna_y]`: Se omite por contener información sensible/no requerida para la operación de reservaciones y vuelos.

## 4. Limpieza y anomalías detectadas
- Registros con códigos IATA inválidos, vacíos o con origen igual a destino: filtrados/corregidos antes de cargar.
- Fechas de llegada anteriores o iguales a la salida (`llegada_estimada <= salida_programada`): depuradas o ajustadas según correspondiera.
- Duplicados en pasaportes, licencias o asientos por vuelo: consolidados o rechazados según la regla de negocio.
- Precios negativos o pesos de equipaje fuera de `(0, 32] kg`: depurados o documentados como registros rechazados.
