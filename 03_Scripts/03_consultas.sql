-- 03_consultas.sql
-- 12 consultas del dueno para farmacia bienestar

-- c-01 (basica): laboratorios activos ordenados alfabeticamente con su whatsapp
select
    l.id_laboratorio,
    l.nombre,
    l.telefono_whatsapp,
    l.tipo_linea
from laboratorio l
where l.estado = 'ACTIVO'
order by l.nombre asc;

-- c-02 (basica): lotes almacenados con alerta preventiva a 3 meses o estado critico
select
    lo.id_lote,
    lo.id_producto,
    lo.codigo_lote,
    lo.fecha_vencimiento,
    lo.cantidad_almacenada,
    lo.estado_almacen
from lote lo
where lo.marcado_alerta_3m = true
   or lo.estado_almacen in ('ALERTA_3M', 'VENCIDO', 'CUARENTENA')
order by lo.fecha_vencimiento asc;

-- c-03 (basica): productos con receta medica o retenida y su porcentaje de margen estimado
select
    p.id_producto,
    p.nombre_comercial,
    p.presentacion,
    p.precio_compra_estimado,
    p.precio_venta_estimado,
    round(((p.precio_venta_estimado - p.precio_compra_estimado) / p.precio_compra_estimado) * 100, 2) as porcentaje_margen
from producto p
where p.condicion_dispensacion <> 'VENTA_LIBRE'
order by p.nombre_comercial asc;

-- c-04 (join): inventario fisico disponible ordenado por peps/fifo (vencimiento mas cercano primero)
select
    pr.nombre_comercial,
    la.nombre as laboratorio,
    lo.codigo_lote,
    lo.fecha_vencimiento,
    lo.cantidad_almacenada,
    lo.estado_almacen
from lote lo
join producto pr on pr.id_producto = lo.id_producto
join laboratorio la on la.id_laboratorio = pr.id_laboratorio
where lo.cantidad_almacenada > 0
  and lo.estado_almacen in ('DISPONIBLE', 'ALERTA_3M')
order by lo.fecha_vencimiento asc, lo.id_lote asc;

-- c-05 (join): recepciones con faltantes o diferencias entre cantidad pedida y recibida
select
    pe.id_pedido,
    la.nombre as laboratorio,
    pr.nombre_comercial,
    dp.cantidad_pedida,
    dp.cantidad_recibida,
    (dp.cantidad_pedida - dp.cantidad_recibida) as diferencia,
    dp.observacion_recepcion
from detalle_pedido dp
join pedido pe on pe.id_pedido = dp.id_pedido
join laboratorio la on la.id_laboratorio = pe.id_laboratorio
join producto pr on pr.id_producto = dp.id_producto
where dp.cantidad_recibida < dp.cantidad_pedida
order by pe.id_pedido asc;

-- c-06 (left join ... is null): laboratorios registrados a los que aun no se les hizo ningun pedido
select
    la.id_laboratorio,
    la.nombre,
    la.tipo_linea,
    la.estado
from laboratorio la
left join pedido pe on pe.id_laboratorio = la.id_laboratorio
where pe.id_pedido is null
order by la.id_laboratorio asc;

-- c-07 (join): historial de devoluciones con factura anulada y estado de nueva facturacion
select
    dv.id_devolucion,
    dv.fecha_devolucion,
    la.nombre as laboratorio,
    pr.nombre_comercial,
    dv.motivo,
    dv.factura_anulada,
    coalesce(dv.nuevo_numero_factura, 'PENDIENTE DE REFACTURACION') as estado_nueva_factura
from devolucion dv
join detalle_pedido dp on dp.id_detalle_pedido = dv.id_detalle_pedido
join pedido pe on pe.id_pedido = dp.id_pedido
join laboratorio la on la.id_laboratorio = pe.id_laboratorio
join producto pr on pr.id_producto = dp.id_producto
order by dv.fecha_devolucion asc;

-- c-08 (agregacion): stock contabilizado disponible por producto frente a su stock minimo
select
    pr.id_producto,
    pr.nombre_comercial,
    pr.presentacion,
    pr.stock_minimo,
    coalesce(sum(case when lo.estado_almacen in ('DISPONIBLE', 'ALERTA_3M') then lo.cantidad_almacenada else 0 end), 0) as stock_disponible
from producto pr
left join lote lo on lo.id_producto = pr.id_producto
group by pr.id_producto, pr.nombre_comercial, pr.presentacion, pr.stock_minimo
order by stock_disponible asc, pr.nombre_comercial asc;

-- c-09 (agregacion): monto estimado acumulado de compras validas por mes (control de tope contable)
select
    to_char(pe.fecha_solicitud, 'YYYY-MM') as mes,
    count(pe.id_pedido) as cantidad_pedidos,
    sum(pe.monto_estimado_total) as monto_total_estimado
from pedido pe
where pe.estado_pedido <> 'ANULADO'
group by to_char(pe.fecha_solicitud, 'YYYY-MM')
order by mes asc;

-- c-10 (agregacion con having): productos en alerta de reposicion (stock disponible <= stock_minimo)
select
    pr.id_producto,
    pr.nombre_comercial,
    pr.presentacion,
    pr.stock_minimo,
    coalesce(sum(case when lo.estado_almacen in ('DISPONIBLE', 'ALERTA_3M') then lo.cantidad_almacenada else 0 end), 0) as stock_disponible
from producto pr
left join lote lo on lo.id_producto = pr.id_producto
group by pr.id_producto, pr.nombre_comercial, pr.presentacion, pr.stock_minimo
having coalesce(sum(case when lo.estado_almacen in ('DISPONIBLE', 'ALERTA_3M') then lo.cantidad_almacenada else 0 end), 0) <= pr.stock_minimo
order by stock_disponible asc;

-- c-11 (subconsulta): pedidos validos cuyo monto estimado supera el promedio de compra
select
    pe.id_pedido,
    la.nombre as laboratorio,
    pe.fecha_solicitud,
    pe.monto_estimado_total,
    pe.estado_pedido
from pedido pe
join laboratorio la on la.id_laboratorio = pe.id_laboratorio
where pe.estado_pedido <> 'ANULADO'
  and pe.monto_estimado_total > (
      select avg(p2.monto_estimado_total)
      from pedido p2
      where p2.estado_pedido <> 'ANULADO'
  )
order by pe.monto_estimado_total desc;

-- c-12 (subconsulta con fecha, texto y case): clasificacion de vencimiento de lotes de venta libre con stock
select
    lo.id_lote,
    upper(pr.nombre_comercial) as medicamento,
    lo.codigo_lote,
    lo.fecha_vencimiento,
    (lo.fecha_vencimiento - date '2026-12-03') as dias_restantes,
    case
        when lo.fecha_vencimiento < date '2026-12-03' then 'VENCIDO - RETIRAR'
        when lo.fecha_vencimiento <= (date '2026-12-03' + interval '90 days') then 'ALERTA 3 MESES - PRIORIZAR PEPS'
        else 'VIGENTE'
    end as semaforo_vencimiento
from lote lo
join producto pr on pr.id_producto = lo.id_producto
where lo.id_producto in (
    select p.id_producto
    from producto p
    where p.condicion_dispensacion = 'VENTA_LIBRE'
)
  and lo.cantidad_almacenada > 0
order by lo.fecha_vencimiento asc;