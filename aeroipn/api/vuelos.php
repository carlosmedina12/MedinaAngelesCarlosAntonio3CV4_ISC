<?php

require_once __DIR__ . '/conexion.php';

header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    echo json_encode([
        'success' => false,
        'message' => 'Metodo no permitido'
    ]);
    exit;
}

try {

   $pdo = conectarBD();
    $sql = "
        SELECT
            v.id_vuelo,
            v.numero_vuelo,
            v.fecha_salida,
            v.hora_salida,
            v.fecha_llegada,
            v.hora_llegada,
            v.capacidad,
            v.estado,

            ao.codigo_iata AS origen_iata,
            ao.ciudad AS origen,

            ad.codigo_iata AS destino_iata,
            ad.ciudad AS destino,

            a.nombre AS aerolinea,
            av.modelo AS aeronave,

            d.lugares_disponibles,

            CASE
                WHEN vn.id_vuelo IS NOT NULL
                    THEN 'Nacional'
                WHEN vi.id_vuelo IS NOT NULL
                    THEN 'Internacional'
                WHEN vc.id_vuelo IS NOT NULL
                    THEN 'Charter'
                ELSE 'Sin clasificar'
            END AS tipo_vuelo

        FROM vuelo v

        INNER JOIN aeropuerto ao
            ON v.origen_iata = ao.codigo_iata

        INNER JOIN aeropuerto ad
            ON v.destino_iata = ad.codigo_iata

        INNER JOIN aerolinea a
            ON v.id_aerolinea = a.id_aerolinea

        INNER JOIN aeronave av
            ON v.id_aeronave = av.id_aeronave

        INNER JOIN disponibilidad_vuelos d
            ON v.id_vuelo = d.id_vuelo

        LEFT JOIN vuelo_nacional vn
            ON v.id_vuelo = vn.id_vuelo

        LEFT JOIN vuelo_internacional vi
            ON v.id_vuelo = vi.id_vuelo

        LEFT JOIN vuelo_charter vc
            ON v.id_vuelo = vc.id_vuelo

        WHERE v.estado = 'programado'
          AND v.fecha_salida >= CURRENT_DATE
          AND d.lugares_disponibles > 0

        ORDER BY v.fecha_salida, v.hora_salida
    ";

    $stmt = $pdo->query($sql);

    $vuelos = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        'success' => true,
        'vuelos' => $vuelos
    ], JSON_UNESCAPED_UNICODE);

} catch (PDOException $e) {

    http_response_code(500);

    echo json_encode([
        'success' => false,
        'message' => 'No fue posible consultar los vuelos'
    ]);

}