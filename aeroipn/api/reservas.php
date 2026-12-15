<?php

require_once __DIR__ . '/conexion.php';

header('Content-Type: application/json; charset=utf-8');

function responder(int $codigo, array $datos): void
{
    http_response_code($codigo);
    echo json_encode($datos);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    responder(405, [
        'success' => false,
        'message' => 'Metodo no permitido'
    ]);
}

// Limitar el tamano de las solicitudes

$contenido = file_get_contents(
    'php://input',
    false,
    null,
    0,
    8193
);

if ($contenido === false || strlen($contenido) > 8192) {
    responder(413, [
        'success' => false,
        'message' => 'Solicitud demasiado grande'
    ]);
}

$data = json_decode($contenido, true);

if (
    !is_array($data) ||
    !is_string($data['nombre'] ?? null) ||
    !is_string($data['correo'] ?? null) ||
    !is_string($data['telefono'] ?? '') ||
    (!is_int($data['id_vuelo'] ?? null) &&
     !is_string($data['id_vuelo'] ?? null))
) {
    responder(400, [
        'success' => false,
        'message' => 'Datos invalidos'
    ]);
}

$nombre = trim($data['nombre']);
$correo = strtolower(trim($data['correo']));
$telefono = trim($data['telefono'] ?? '');

$id_vuelo = filter_var(
    $data['id_vuelo'],
    FILTER_VALIDATE_INT
);

// Validar los datos de la reservacion

if (
    $nombre === '' ||
    strlen($nombre) > 100 ||
    !filter_var($correo, FILTER_VALIDATE_EMAIL) ||
    strlen($correo) > 150 ||
    strlen($telefono) > 20 ||
    !$id_vuelo ||
    $id_vuelo < 1
) {
    responder(400, [
        'success' => false,
        'message' => 'Verifica los datos de la reservacion'
    ]);
}

// Permitir solamente correos de demostracion

if (!str_ends_with($correo, '@example.com')) {
    responder(400, [
        'success' => false,
        'message' => 'Utiliza un correo ficticio con dominio @example.com'
    ]);
}

// Permitir telefonos ficticios de demostracion

if (
    $telefono !== '' &&
    !preg_match('/^555000000[0-9]$/D', $telefono)
) {
    responder(400, [
        'success' => false,
        'message' => 'Deja el telefono vacio o utiliza 5550000000'
    ]);
}

// Limite basico de solicitudes por sesion

session_start();

$ahora = time();

$intentos = $_SESSION['intentos_reserva'] ?? [];

$intentos = array_values(array_filter(
    $intentos,
    function ($tiempo) use ($ahora) {
        return $tiempo > $ahora - 60;
    }
));

if (count($intentos) >= 5) {
    session_write_close();

    header('Retry-After: 60');

    responder(429, [
        'success' => false,
        'message' => 'Demasiadas solicitudes. Espera un minuto.'
    ]);
}

$intentos[] = $ahora;

$_SESSION['intentos_reserva'] = $intentos;

session_write_close();

$pdo = null;

try {

    $pdo = conectarBD();

    $pdo->beginTransaction();

    // Verificar disponibilidad del vuelo

    $stmt = $pdo->prepare("
        SELECT id_vuelo
        FROM disponibilidad_vuelos
        WHERE id_vuelo = :id_vuelo
          AND estado = 'programado'
          AND fecha_salida >= CURRENT_DATE
          AND lugares_disponibles > 0
    ");

    $stmt->execute([
        ':id_vuelo' => $id_vuelo
    ]);

    if (!$stmt->fetchColumn()) {
        throw new RuntimeException(
            'El vuelo no tiene disponibilidad'
        );
    }

    // Registrar pasajero

    $stmt = $pdo->prepare("
        INSERT INTO pasajero
            (nombre, correo, telefono)
        VALUES
            (:nombre, :correo, :telefono)
        ON CONFLICT (correo)
        DO NOTHING
        RETURNING id_pasajero
    ");

    $stmt->execute([
        ':nombre' => $nombre,
        ':correo' => $correo,
        ':telefono' => $telefono ?: null
    ]);

    $id_pasajero = $stmt->fetchColumn();

    // Buscar pasajero existente

    if (!$id_pasajero) {

        $stmt = $pdo->prepare("
            SELECT id_pasajero
            FROM pasajero
            WHERE correo = :correo
        ");

        $stmt->execute([
            ':correo' => $correo
        ]);

        $id_pasajero = $stmt->fetchColumn();
    }

    if (!$id_pasajero) {
        throw new RuntimeException(
            'No fue posible identificar al pasajero'
        );
    }

    // Crear reservacion

    $stmt = $pdo->prepare("
        INSERT INTO reservacion
            (estado, id_pasajero, id_vuelo)
        VALUES
            ('pendiente', :id_pasajero, :id_vuelo)
        RETURNING id_reservacion
    ");

    $stmt->execute([
        ':id_pasajero' => $id_pasajero,
        ':id_vuelo' => $id_vuelo
    ]);

    $id_reservacion = $stmt->fetchColumn();

    $pdo->commit();

    responder(201, [
        'success' => true,
        'message' => 'Tu reservacion se registro correctamente',
        'id_reserva' => $id_reservacion,
        'estado' => 'pendiente'
    ]);

} catch (PDOException $e) {

    if ($pdo && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    if ($e->getCode() === '23505') {

        responder(409, [
            'success' => false,
            'message' => 'Ya tienes una reservacion activa para este vuelo'
        ]);

    } elseif ($e->getCode() === 'P0001') {

        responder(409, [
            'success' => false,
            'message' => 'El vuelo ya no tiene disponibilidad'
        ]);

    } else {

        responder(500, [
            'success' => false,
            'message' => 'No fue posible registrar la reservacion'
        ]);
    }

} catch (RuntimeException $e) {

    if ($pdo && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    responder(409, [
        'success' => false,
        'message' => $e->getMessage()
    ]);
}
