-- AEROIPN - Datos de prueba

BEGIN;

-- 1. AEROPUERTOS

INSERT INTO aeropuerto
(codigo_iata, nombre, ciudad, estado, pais)
VALUES
('MEX', 'Aeropuerto Internacional Benito Juarez',
 'Ciudad de Mexico', 'CDMX', 'Mexico'),

('NLU', 'Aeropuerto Internacional Felipe Angeles',
 'Zumpango', 'Estado de Mexico', 'Mexico'),

('CUN', 'Aeropuerto Internacional de Cancun',
 'Cancun', 'Quintana Roo', 'Mexico'),

('GDL', 'Aeropuerto Internacional de Guadalajara',
 'Guadalajara', 'Jalisco', 'Mexico'),

('MTY', 'Aeropuerto Internacional de Monterrey',
 'Monterrey', 'Nuevo Leon', 'Mexico'),

('JFK', 'John F. Kennedy International Airport',
 'Nueva York', 'Nueva York', 'Estados Unidos'),

('MAD', 'Aeropuerto Adolfo Suarez Madrid-Barajas',
 'Madrid', 'Madrid', 'Espana'),

('LAX', 'Los Angeles International Airport',
 'Los Angeles', 'California', 'Estados Unidos');


-- 2. AEROLINEAS

INSERT INTO aerolinea
(nombre, pais_origen, codigo_aerolinea)
VALUES
('Aeromexico', 'Mexico', 'AM'),
('Volaris', 'Mexico', 'Y4'),
('Viva Aerobus', 'Mexico', 'VB'),
('Iberia', 'Espana', 'IB');


-- 3. AERONAVES

INSERT INTO aeronave
(matricula, fabricante, modelo, anio_fabricacion)
VALUES
('TEST-001', 'Boeing', '737-800', 2018),
('TEST-002', 'Airbus', 'A320', 2020),
('TEST-003', 'Airbus', 'A321', 2022),
('TEST-004', 'Airbus', 'A350', 2021);


-- 4. VUELOS

INSERT INTO vuelo
(numero_vuelo, fecha_salida, hora_salida,
 fecha_llegada, hora_llegada, capacidad,
 estado, origen_iata, destino_iata,
 id_aerolinea, id_aeronave)
VALUES

('AM101', CURRENT_DATE + 10, '08:00',
 CURRENT_DATE + 10, '10:30', 160,
 'programado', 'MEX', 'CUN', 1, 1),

('Y4202', CURRENT_DATE + 11, '12:00',
 CURRENT_DATE + 11, '13:30', 180,
 'programado', 'MEX', 'GDL', 2, 2),

('VB303', CURRENT_DATE + 12, '15:00',
 CURRENT_DATE + 12, '16:30', 200,
 'programado', 'NLU', 'MTY', 3, 3),

('AM404', CURRENT_DATE + 13, '07:00',
 CURRENT_DATE + 13, '13:00', 160,
 'programado', 'MEX', 'JFK', 1, 1),

('IB505', CURRENT_DATE + 14, '20:00',
 CURRENT_DATE + 15, '14:00', 300,
 'programado', 'MEX', 'MAD', 4, 4),

('VB606', CURRENT_DATE + 15, '09:00',
 CURRENT_DATE + 15, '12:00', 180,
 'programado', 'GDL', 'LAX', 3, 3);


-- 5. ESPECIALIZACION: VUELOS NACIONALES

INSERT INTO vuelo_nacional
(id_vuelo, requiere_identificacion)
VALUES
(1, TRUE),
(2, TRUE),
(3, TRUE);


-- 6. ESPECIALIZACION: VUELOS INTERNACIONALES

INSERT INTO vuelo_internacional
(id_vuelo, pais_destino, requiere_pasaporte)
VALUES
(4, 'Estados Unidos', TRUE),
(5, 'Espana', TRUE);


-- 7. ESPECIALIZACION: VUELO CHARTER

INSERT INTO vuelo_charter
(id_vuelo, empresa_contratante, tipo_servicio)
VALUES
(6, 'Turismo Demo', 'Turistico');


-- 8. PASAJEROS

INSERT INTO pasajero
(nombre, correo, telefono)
VALUES
('Ana Garcia', 'ana@example.com', '5550000001'),
('Carlos Lopez', 'carlos@example.com', '5550000002'),
('Maria Hernandez', 'maria@example.com', '5550000003');


-- 9. RESERVACIONES

INSERT INTO reservacion
(estado, id_pasajero, id_vuelo)
VALUES
('confirmada', 1, 1),
('pendiente', 2, 1),
('cancelada', 3, 4);


-- 10. PAGOS

INSERT INTO pago
(monto, metodo_pago, estado_pago, id_reservacion)
VALUES
(2500.00, 'Tarjeta', 'pagado', 1),
(2500.00, 'Transferencia', 'pendiente', 2);
COMMIT;