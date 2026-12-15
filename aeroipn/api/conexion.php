<?php

function conectarBD(): PDO
{
    $host = getenv('DB_HOST') ?: 'db';
    $port = getenv('DB_PORT') ?: '5432';
    $dbname = getenv('DB_NAME') ?: 'aeroipn';
    $user = getenv('DB_USER') ?: 'aeroipn_user';
    $password = getenv('DB_PASSWORD');
    $sslmode = getenv('DB_SSLMODE') ?: 'verify-full';

    if ($password === false || $password === '') {
        throw new PDOException(
            'Configuracion de base de datos incompleta'
        );
    }

    $dsn = "pgsql:host=$host;port=$port;dbname=$dbname;sslmode=$sslmode";

    if ($sslmode === 'verify-full' || $sslmode === 'verify-ca') {
        $dsn .= ";sslrootcert=/etc/ssl/certs/ca-certificates.crt";
    }

    return new PDO(
        $dsn,
        $user,
        $password,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false
        ]
    );
}
