-- 05_integridad.sql

-- pruebas de restricciones de integridad (ejecutar cada insert por separado con F5)

-- PRUEBA 1: FK inexistente (id_laboratorio = 999 no existe en laboratorio)
-- Protege [RN-01]: compra exclusiva a laboratorios registrados y autorizados.
insert into pedido (
    id_laboratorio, fecha_solicitud, fecha_entrega_programada, turno_entrega, monto_estimado_total, estado_pedido
) values (
    999, date '2026-12-04', date '2026-12-05', 'MANANA', 120.00, 'SOLICITADO'
);

-- PRUEBA 2: CHECK violado (2026-12-04 es viernes; solo se entregan mar/jue/sab)
-- Protege [RN-08]: entregas programadas unicamente en martes, jueves o sabado.
insert into pedido (
    id_laboratorio, fecha_solicitud, fecha_entrega_programada, turno_entrega, monto_estimado_total, estado_pedido
) values (
    1, date '2026-12-04', date '2026-12-04', 'MANANA', 150.00, 'SOLICITADO'
);

-- PRUEBA 3: UNIQUE violado (nombre de laboratorio ya registrado en 02_datos.sql)
-- Protege [RN-02]: evita duplicar laboratorios en la cartera de proveedores.
insert into laboratorio (nombre, telefono_whatsapp, tipo_linea, estado) values (
    'laboratorios bago de bolivia s.a.', '+59170099999', 'ETICO', 'ACTIVO'
);