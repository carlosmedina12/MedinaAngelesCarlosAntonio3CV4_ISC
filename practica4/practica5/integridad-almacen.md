# Integridad referencial en el almacén de datos — Sismos (Práctica 5)

## 1. Estructura dimensional y granularidad
- **Tabla(s) de hechos:** [Indicar tabla de hechos del proyecto, p. ej., `hechos_sismos` o tabla central].
- **Tablas de dimensión:** [Listar dimensiones, p. ej., tiempo, ubicación/región, magnitud/profundidad].
- **Granularidad:** Un registro representa [describir el nivel exacto: evento sísmico registrado / agregación diaria o regional].

## 2. Verificación de claves foráneas y registros huérfanos
Antes de modificar la copia de prueba, se revisó si existían restricciones `FOREIGN KEY` declaradas en el catálogo del sistema y si había referencias sin correspondencia en las dimensiones:

```sql
-- Revisar claves foráneas declaradas en el esquema
SELECT conname AS constraint_name,
       conrelid::regclass AS tabla_hija,
       confrelid::regclass AS tabla_padre
FROM pg_constraint
WHERE contype = 'f';

-- Ejemplo de consulta para detectar llaves foráneas rotas/huérfanas
SELECT h.*
FROM hechos_sismos h
LEFT JOIN dim_tiempo t ON h.id_tiempo = t.id_tiempo
WHERE t.id_tiempo IS NULL;
