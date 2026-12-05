-- 04_dml.sql

-- BLOQUE 1: INSERT (nuevo lote disponible para amoxicilina, id_producto = 5)

-- 1a. SELECT ANTES (muestra 1 fila: VT-2026-E1)
select id_lote, id_producto, codigo_lote, fecha_vencimiento, cantidad_almacenada, estado_almacen
from lote
where id_producto = 5
order by id_lote;

-- 1b. INSERT
insert into lote (
    id_producto, codigo_lote, fecha_vencimiento, cantidad_almacenada, marcado_alerta_3m, estado_almacen
) values (
    5, 'VT-2026-E2', date '2028-03-15', 12, false, 'DISPONIBLE'
);

-- 1c. SELECT DESPUES (muestra 2 filas: VT-2026-E1 y VT-2026-E2)
select id_lote, id_producto, codigo_lote, fecha_vencimiento, cantidad_almacenada, estado_almacen
from lote
where id_producto = 5
order by id_lote;

-- BLOQUE 2: UPDATE CON WHERE (retirar lote vencido id_lote = 14)

-- 2a. SELECT ANTES (muestra 1 fila con cantidad_almacenada = 2 y estado VENCIDO)
select id_lote, id_producto, codigo_lote, fecha_vencimiento, cantidad_almacenada, marcado_alerta_3m, estado_almacen
from lote
where id_lote = 14;

-- 2b. UPDATE CON WHERE
update lote
set cantidad_almacenada = 0,
    estado_almacen = 'RETIRADO'
where id_lote = 14;

-- 2c. SELECT DESPUES (muestra 1 fila con cantidad_almacenada = 0 y estado RETIRADO)
select id_lote, id_producto, codigo_lote, fecha_vencimiento, cantidad_almacenada, marcado_alerta_3m, estado_almacen
from lote
where id_lote = 14;

-- BLOQUE 3: DELETE CON WHERE (eliminar pedido anulado id_pedido = 13)

-- 3a. SELECT ANTES (muestra 3 filas: pedidos 12, 13 y 14)
select id_pedido, id_laboratorio, fecha_solicitud, numero_factura, monto_estimado_total, estado_pedido
from pedido
where id_pedido in (12, 13, 14)
order by id_pedido;

-- 3b. DELETE CON WHERE
delete from pedido
where id_pedido = 13
  and estado_pedido = 'ANULADO';

-- 3c. SELECT DESPUES (muestra 2 filas: pedidos 12 y 14; el 13 ya desaparecio)
select id_pedido, id_laboratorio, fecha_solicitud, numero_factura, monto_estimado_total, estado_pedido
from pedido
where id_pedido in (12, 13, 14)
order by id_pedido;