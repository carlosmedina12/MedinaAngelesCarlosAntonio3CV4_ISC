-- 1. PASAJERO

CREATE TABLE IF NOT EXISTS pasajero (
    id_pasajero BIGSERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    correo VARCHAR(150) NOT NULL UNIQUE,
    telefono VARCHAR(20)
);

-- 2. AEROPUERTO

CREATE TABLE IF NOT EXISTS aeropuerto (
    codigo_iata CHAR(3) PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    ciudad VARCHAR(100) NOT NULL,
    estado VARCHAR(100),
    pais VARCHAR(100) NOT NULL
);

-- 3. AEROLINEA

CREATE TABLE IF NOT EXISTS aerolinea (
    id_aerolinea BIGSERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    pais_origen VARCHAR(100) NOT NULL,
    codigo_aerolinea VARCHAR(10) NOT NULL UNIQUE
);

-- 4. AERONAVE

CREATE TABLE IF NOT EXISTS aeronave (
    id_aeronave BIGSERIAL PRIMARY KEY,
    matricula VARCHAR(20) NOT NULL UNIQUE,
    fabricante VARCHAR(80) NOT NULL,
    modelo VARCHAR(80) NOT NULL,
    anio_fabricacion SMALLINT
);

-- 5. VUELO

CREATE TABLE IF NOT EXISTS vuelo (
    id_vuelo BIGSERIAL PRIMARY KEY,
    numero_vuelo VARCHAR(20) NOT NULL,
    fecha_salida DATE NOT NULL,
    hora_salida TIME NOT NULL,
    fecha_llegada DATE NOT NULL,
    hora_llegada TIME NOT NULL,
    capacidad INTEGER NOT NULL CHECK (capacidad > 0),
    estado VARCHAR(20) NOT NULL DEFAULT 'programado',

    origen_iata CHAR(3) NOT NULL,
    destino_iata CHAR(3) NOT NULL,
    id_aerolinea BIGINT NOT NULL,
    id_aeronave BIGINT NOT NULL,

    FOREIGN KEY (origen_iata)
        REFERENCES aeropuerto(codigo_iata),

    FOREIGN KEY (destino_iata)
        REFERENCES aeropuerto(codigo_iata),

    FOREIGN KEY (id_aerolinea)
        REFERENCES aerolinea(id_aerolinea),

    FOREIGN KEY (id_aeronave)
        REFERENCES aeronave(id_aeronave),

    CHECK (origen_iata <> destino_iata),

    CHECK (estado IN (
        'programado',
        'cancelado',
        'finalizado'
    ))
);

-- 6. RESERVACION

CREATE TABLE IF NOT EXISTS reservacion (
    id_reservacion BIGSERIAL PRIMARY KEY,
    fecha_reservacion TIMESTAMP
        NOT NULL DEFAULT CURRENT_TIMESTAMP,

    estado VARCHAR(20) NOT NULL DEFAULT 'pendiente',

    id_pasajero BIGINT NOT NULL,
    id_vuelo BIGINT NOT NULL,

    FOREIGN KEY (id_pasajero)
        REFERENCES pasajero(id_pasajero),

    FOREIGN KEY (id_vuelo)
        REFERENCES vuelo(id_vuelo),

    CHECK (estado IN (
        'pendiente',
        'confirmada',
        'cancelada'
    ))
);

-- 7. PAGO

CREATE TABLE IF NOT EXISTS pago (
    id_pago BIGSERIAL PRIMARY KEY,
    fecha_pago TIMESTAMP
        NOT NULL DEFAULT CURRENT_TIMESTAMP,

    monto NUMERIC(10,2) NOT NULL CHECK (monto > 0),
    metodo_pago VARCHAR(30) NOT NULL,
    estado_pago VARCHAR(20) NOT NULL DEFAULT 'pendiente',

    id_reservacion BIGINT NOT NULL UNIQUE,

    FOREIGN KEY (id_reservacion)
        REFERENCES reservacion(id_reservacion),

    CHECK (estado_pago IN (
        'pendiente',
        'pagado',
        'rechazado',
        'reembolsado'
    ))
);

-- 8. VUELO NACIONAL

CREATE TABLE IF NOT EXISTS vuelo_nacional (
    id_vuelo BIGINT PRIMARY KEY,
    requiere_identificacion BOOLEAN NOT NULL DEFAULT TRUE,

    FOREIGN KEY (id_vuelo)
        REFERENCES vuelo(id_vuelo)
        ON DELETE CASCADE
);

-- 9. VUELO INTERNACIONAL

CREATE TABLE IF NOT EXISTS vuelo_internacional (
    id_vuelo BIGINT PRIMARY KEY,
    pais_destino VARCHAR(100) NOT NULL,
    requiere_pasaporte BOOLEAN NOT NULL DEFAULT TRUE,

    FOREIGN KEY (id_vuelo)
        REFERENCES vuelo(id_vuelo)
        ON DELETE CASCADE
);

-- 10. VUELO CHARTER

CREATE TABLE IF NOT EXISTS vuelo_charter (
    id_vuelo BIGINT PRIMARY KEY,
    empresa_contratante VARCHAR(150) NOT NULL,
    tipo_servicio VARCHAR(80) NOT NULL,

    FOREIGN KEY (id_vuelo)
        REFERENCES vuelo(id_vuelo)
        ON DELETE CASCADE
);