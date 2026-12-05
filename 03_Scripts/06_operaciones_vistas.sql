-- 06_operaciones_vistas.sql

-- OPERACION 1: Registrar un pedido nuevo con su detalle y calcular total

begin;

insert into pedido (
    id_laboratorio, fecha_solicitud, fecha_entrega_programada, turno_entrega, numero_factura, estado_pedido
) values (
    1, date '2026-12-04', date '2026-12-05', 'MANANA', 'FAC-BG-102', 'SOLICITADO'
);

insert into detalle_pedido (
    id_pedido, id_producto, cantidad_pedida, cantidad_recibida, precio_unitario_estimado, observacion_recepcion
) values (
    currval(pg_get_serial_sequence('pedido', 'id_pedido')),
    1,
    5,
    0,
    40.00,
    'pendiente de recepcion el sabado por la manana'
);

update pedido
set monto_estimado_total = (
    select coalesce(sum(cantidad_pedida * precio_unitario_estimado), 0)
    from detalle_pedido
    where id_pedido = currval(pg_get_serial_sequence('pedido', 'id_pedido'))
)
where id_pedido = currval(pg_get_serial_sequence('pedido', 'id_pedido'));

commit;

-- Verificacion Operacion 1 (muestra el pedido nuevo con total 200.00)
select p.id_pedido, p.numero_factura, p.monto_estimado_total, p.estado_pedido,
       d.id_producto, d.cantidad_pedida, d.precio_unitario_estimado
from pedido p
join detalle_pedido d on d.id_pedido = p.id_pedido
where p.numero_factura = 'FAC-BG-102';

-- OPERACION 2: Descontar stock del lote mas antiguo (PEPS/FIFO, id_lote = 1)

update lote
set cantidad_almacenada = cantidad_almacenada - 2
where id_lote = 1
  and cantidad_almacenada >= 2;

-- Verificacion Operacion 2 (muestra id_lote = 1 con cantidad_almacenada = 6)
select id_lote, codigo_lote, fecha_vencimiento, cantidad_almacenada, estado_almacen
from lote
where id_lote = 1;

-- OPERACION 3: Actualizar precio de compra y precio de venta (+35% margen)

update producto
set precio_compra_estimado = 11.00,
    precio_venta_estimado = round(11.00 * 1.35, 2)
where id_producto = 2;

-- Verificacion Operacion 3 (muestra compra 11.00 y venta 14.85)
select id_producto, nombre_comercial, precio_compra_estimado, precio_venta_estimado
from producto
where id_producto = 2;

-- OPERACION 4: Vista por rol (Ayudante de almacen)

create or replace view v_control_almacen_ayudante as
select
    pr.nombre_comercial,
    pr.presentacion,
    la.nombre as laboratorio,
    lo.codigo_lote,
    lo.fecha_vencimiento,
    lo.cantidad_almacenada,
    lo.marcado_alerta_3m,
    lo.estado_almacen
from lote lo
join producto pr on pr.id_producto = lo.id_producto
join laboratorio la on la.id_laboratorio = pr.id_laboratorio
where lo.estado_almacen in ('DISPONIBLE', 'ALERTA_3M', 'CUARENTENA', 'VENCIDO');

-- Verificacion Vista (muestra los 17 lotes activos/controlados sin precios ni facturas)
select * from v_control_almacen_ayudante order by fecha_vencimiento asc;