-- 02_datos.sql (version reiniciable y limpia)
begin;

-- limpia las tablas y reinicia los contadores de id a 1
truncate table devolucion, detalle_pedido, pedido, lote, producto, laboratorio restart identity cascade;

-- 1. laboratorio (16 filas)
insert into laboratorio (nombre, telefono_whatsapp, tipo_linea, estado) values
('laboratorios bago de bolivia s.a.', '+59170010001', 'ETICO', 'ACTIVO'),
('drogueria inti s.a.', '+59170010002', 'MIXTO', 'ACTIVO'),
('laboratorios cofar s.a.', '+59170010003', 'GENERICO', 'ACTIVO'),
('laboratorios ifa s.a.', '+59170010004', 'MIXTO', 'ACTIVO'),
('laboratorios vita s.a.', '+59170010005', 'GENERICO', 'ACTIVO'),
('laboratorios crespal s.a.', '+59170010006', 'ETICO', 'ACTIVO'),
('laboratorios alcos s.a.', '+59170010007', 'GENERICO', 'ACTIVO'),
('laboratorios terbol s.a.', '+59170010008', 'MIXTO', 'ACTIVO'),
('drogueria hansa ltda.', '+59170010009', 'ETICO', 'ACTIVO'),
('laboratorios lafar s.a.', '+59170010010', 'GENERICO', 'ACTIVO'),
('insumos medicos santa cruz s.r.l.', '+59170010011', 'INSUMOS', 'ACTIVO'),
('laboratorios sigma corp s.r.l.', '+59170010012', 'ETICO', 'ACTIVO'),
('laboratorios roemmers bolivia', '+59170010013', 'ETICO', 'ACTIVO'),
('laboratorios bayer andina', '+59170010014', 'ETICO', 'INACTIVO'),
('distribuidora farmaceutica oriente', '+59170010015', 'INSUMOS', 'SUSPENDIDO'),
('laboratorios galeno bolivia s.r.l.', '+59170010016', 'GENERICO', 'ACTIVO');

-- 2. producto (16 filas)
insert into producto (
    id_laboratorio, nombre_comercial, principio_activo, presentacion,
    condicion_dispensacion, precio_compra_estimado, precio_venta_estimado, stock_minimo
) values
(1, 'tapsin caliente noche', 'paracetamol + fenilefrina', 'caja', 'VENTA_LIBRE', 40.00, 54.00, 5),
(2, 'mentisan ungüento 15g', 'mentol + alcanfor', 'unidad', 'VENTA_LIBRE', 10.00, 13.50, 12),
(3, 'paracetamol cofar 500mg', 'paracetamol', 'tableta', 'VENTA_LIBRE', 0.50, 0.70, 100),
(4, 'ibuprofeno ifa 400mg', 'ibuprofeno', 'tableta', 'VENTA_LIBRE', 0.80, 1.10, 80),
(5, 'amoxicilina vita 500mg', 'amoxicilina', 'caja', 'RECETA_MEDICA', 32.00, 43.00, 6),
(6, 'losartan crespal 50mg', 'losartan potasico', 'caja', 'RECETA_MEDICA', 28.00, 37.50, 8),
(7, 'omeprazol alcos 20mg', 'omeprazol', 'caja', 'VENTA_LIBRE', 22.00, 29.50, 10),
(8, 'azitromicina terbol 500mg', 'azitromicina', 'caja', 'RECETA_MEDICA', 35.00, 47.00, 5),
(9, 'neurobion ampollas', 'complejo b', 'caja', 'RECETA_MEDICA', 55.00, 74.00, 4),
(10, 'jarabe ambroxol lafar', 'ambroxol clorhidrato', 'frasco', 'VENTA_LIBRE', 18.00, 24.00, 8),
(11, 'jeringa descartable 5ml', 'polipropileno esteril', 'unidad', 'VENTA_LIBRE', 1.20, 1.60, 50),
(12, 'clonazepam sigma 2mg', 'clonazepam', 'caja', 'RECETA_RETENIDA', 48.00, 64.00, 3),
(13, 'buscapina compositum', 'butilescopolamina + metamizol', 'caja', 'VENTA_LIBRE', 42.00, 56.00, 5),
(1, 'paracetamol bago 500mg', 'paracetamol', 'caja', 'VENTA_LIBRE', 25.00, 33.50, 6),
(2, 'vitamina c inti 1g', 'acido ascorbico', 'frasco', 'VENTA_LIBRE', 30.00, 40.00, 7),
(16, 'alcohol medicinal 70% 500ml', 'etanol 70%', 'frasco', 'VENTA_LIBRE', 9.00, 12.00, 10);

-- 3. lote (18 filas)
insert into lote (
    id_producto, codigo_lote, fecha_vencimiento, cantidad_almacenada, marcado_alerta_3m, estado_almacen
) values
(1, 'BG-2026-A1', date '2027-06-30', 8, false, 'DISPONIBLE'),
(2, 'IN-2026-B1', date '2027-09-15', 25, false, 'DISPONIBLE'),
(3, 'CF-2026-C1', date '2027-04-10', 60, false, 'DISPONIBLE'),
(3, 'CF-2026-C2', date '2027-11-20', 120, false, 'DISPONIBLE'),
(4, 'IF-2026-D1', date '2027-02-28', 40, true, 'ALERTA_3M'),
(5, 'VT-2026-E1', date '2027-08-01', 0, false, 'DISPONIBLE'),
(6, 'CR-2026-F1', date '2027-05-15', 12, false, 'DISPONIBLE'),
(7, 'AL-2026-G1', date '2027-03-01', 5, true, 'ALERTA_3M'),
(8, 'TB-2026-H1', date '2027-10-10', 9, false, 'DISPONIBLE'),
(9, 'HN-2026-I1', date '2027-07-22', 6, false, 'DISPONIBLE'),
(10, 'LF-2026-J1', date '2027-01-31', 3, true, 'ALERTA_3M'),
(11, 'IM-2026-K1', date '2028-12-31', 30, false, 'DISPONIBLE'),
(12, 'SG-2026-L1', date '2027-09-30', 4, false, 'DISPONIBLE'),
(13, 'RM-2026-M1', date '2026-11-15', 2, true, 'VENCIDO'),
(14, 'BG-2026-N1', date '2027-08-30', 10, false, 'DISPONIBLE'),
(15, 'IN-2026-O1', date '2026-10-30', 0, true, 'RETIRADO'),
(16, 'GL-2026-P1', date '2027-02-15', 4, true, 'CUARENTENA'),
(1, 'BG-2026-A2', date '2027-12-15', 10, false, 'DISPONIBLE');

-- 4. pedido (15 filas)
insert into pedido (
    id_laboratorio, fecha_solicitud, fecha_entrega_programada, turno_entrega,
    numero_factura, monto_estimado_total, estado_pedido
) values
(1, date '2026-11-02', date '2026-11-03', 'MANANA', 'FAC-BG-101', 570.00, 'RECIBIDO_COMPLETO'),
(2, date '2026-11-03', date '2026-11-05', 'MANANA', 'FAC-IN-201', 450.00, 'RECIBIDO_COMPLETO'),
(3, date '2026-11-05', date '2026-11-07', 'MANANA', 'FAC-CF-301', 110.00, 'RECIBIDO_COMPLETO'),
(4, date '2026-11-09', date '2026-11-10', 'MANANA', 'FAC-IF-401', 160.00, 'RECIBIDO_PARCIAL'),
(5, date '2026-11-10', date '2026-11-12', 'MANANA', 'FAC-VT-501', 320.00, 'RECIBIDO_COMPLETO'),
(6, date '2026-11-12', date '2026-11-14', 'MANANA', 'FAC-CR-601', 420.00, 'RECIBIDO_COMPLETO'),
(7, date '2026-11-16', date '2026-11-17', 'MANANA', 'FAC-AL-701', 220.00, 'RECIBIDO_COMPLETO'),
(8, date '2026-11-17', date '2026-11-19', 'MANANA', 'FAC-TB-801', 350.00, 'RECIBIDO_COMPLETO'),
(9, date '2026-11-19', date '2026-11-21', 'MANANA', 'FAC-HN-901', 330.00, 'RECIBIDO_COMPLETO'),
(10, date '2026-11-23', date '2026-11-24', 'MANANA', 'FAC-LF-1001', 180.00, 'RECIBIDO_PARCIAL'),
(11, date '2026-11-24', date '2026-11-26', 'MANANA', 'FAC-IM-1101', 120.00, 'RECIBIDO_COMPLETO'),
(12, date '2026-11-26', date '2026-11-28', 'MANANA', 'FAC-SG-1201', 240.00, 'RECIBIDO_COMPLETO'),
(13, date '2026-11-28', date '2026-12-01', 'MANANA', 'FAC-RM-1301', 420.00, 'ANULADO'),
(16, date '2026-11-30', date '2026-12-03', 'MANANA', 'FAC-GL-1601', 135.00, 'RECIBIDO_PARCIAL'),
(1, date '2026-12-01', date '2026-12-05', 'MANANA', null, 400.00, 'CONFIRMADO');

-- 5. detalle_pedido (16 filas)
insert into detalle_pedido (
    id_pedido, id_producto, id_lote, cantidad_pedida, cantidad_recibida,
    precio_unitario_estimado, observacion_recepcion
) values
(1, 1, 1, 8, 8, 40.00, 'entrega conforme'),
(1, 14, 15, 10, 10, 25.00, 'entrega conforme'),
(2, 2, 2, 25, 25, 10.00, 'entrega conforme'),
(2, 15, 16, 7, 7, 30.00, 'entrega conforme'),
(3, 3, 3, 100, 100, 0.50, 'primer lote recibido'),
(3, 3, 4, 120, 120, 0.50, 'segundo lote recibido'),
(4, 4, 5, 200, 150, 0.80, 'faltaron 50 tabletas; lote con vencimiento proximo'),
(5, 5, 6, 10, 10, 32.00, 'entrega conforme'),
(6, 6, 7, 15, 15, 28.00, 'entrega conforme'),
(7, 7, 8, 10, 10, 22.00, 'entrega conforme'),
(8, 8, 9, 10, 10, 35.00, 'entrega conforme'),
(9, 9, 10, 6, 6, 55.00, 'entrega conforme'),
(10, 10, 11, 10, 8, 18.00, '2 frascos llegaron con tapa rota'),
(11, 11, 12, 100, 100, 1.20, 'entrega conforme'),
(12, 12, 13, 5, 5, 48.00, 'entrega con receta retenida verificada'),
(14, 16, 17, 15, 11, 9.00, 'laboratorio mezclo 4 frascos por vencer en febrero');

-- 6. devolucion (3 filas)
insert into devolucion (
    id_detalle_pedido, fecha_devolucion, motivo, factura_anulada, nuevo_numero_factura
) values
(7, date '2026-11-11', 'entrega incompleta de 50 tabletas y lote proximo a vencer', 'FAC-IF-401', 'FAC-IF-401-N'),
(13, date '2026-11-25', '2 frascos de ambroxol con envase danado en transporte', 'FAC-LF-1001', 'FAC-LF-1001-N'),
(16, date '2026-12-03', 'lote mezclado con vencimiento proximo a 3 meses', 'FAC-GL-1601', null);

commit;