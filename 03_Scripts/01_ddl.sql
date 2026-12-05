-- Farmacia Bienestar (Santa Cruz de la Sierra, Bolivia)
-- Alcance: compra de medicamentos a laboratorios y control de almacenamiento
-- SCRIPT 1 : CREACION DEL ESQUEMA Y LAS RESTRICCIONES --

begin;
create table laboratorio (
    id_laboratorio    integer      generated always as identity,
    nombre            varchar(120) not null,
    telefono_whatsapp varchar(25)  not null,
    tipo_linea        varchar(30)  not null,
    estado            varchar(20)  not null default 'ACTIVO',

    constraint pk_laboratorio
        primary key (id_laboratorio),
    constraint uq_laboratorio_nombre
        unique (nombre),
    constraint ck_laboratorio_tipo_linea
        check (tipo_linea in ('GENERICO', 'ETICO', 'MIXTO', 'INSUMOS')),
    constraint ck_laboratorio_estado
        check (estado in ('ACTIVO', 'INACTIVO', 'SUSPENDIDO'))
);

create table producto (
    id_producto            integer       generated always as identity,
    id_laboratorio         integer       not null,
    nombre_comercial       varchar(120)  not null,
    principio_activo       varchar(150)  not null,
    presentacion           varchar(20)   not null,
    condicion_dispensacion varchar(30)   not null,
    precio_compra_estimado numeric(12,2) not null,
    precio_venta_estimado  numeric(12,2) not null,
    stock_minimo           integer       not null,

    constraint pk_producto
        primary key (id_producto),
    constraint fk_producto_laboratorio
        foreign key (id_laboratorio)
        references laboratorio (id_laboratorio)
        on delete restrict,
    constraint uq_producto_lab_nombre_presentacion
        unique (id_laboratorio, nombre_comercial, presentacion),
    constraint ck_producto_presentacion
        check (presentacion in ('unidad', 'frasco', 'caja', 'tableta')),
    constraint ck_producto_condicion_dispensacion
        check (condicion_dispensacion in ('VENTA_LIBRE', 'RECETA_MEDICA', 'RECETA_RETENIDA')),
    constraint ck_producto_precio_compra_positivo
        check (precio_compra_estimado > 0),
    constraint ck_producto_precio_venta_positivo
        check (precio_venta_estimado > 0),
    constraint ck_producto_margen_estimado
        check (precio_venta_estimado >= precio_compra_estimado),
    constraint ck_producto_stock_minimo_no_negativo
        check (stock_minimo >= 0)
);

create table lote (
    id_lote             integer     generated always as identity,
    id_producto         integer     not null,
    codigo_lote         varchar(50) not null,
    fecha_vencimiento   date        not null,
    cantidad_almacenada integer     not null,
    marcado_alerta_3m   boolean     not null default false,
    estado_almacen      varchar(20) not null default 'DISPONIBLE',

    constraint pk_lote
        primary key (id_lote),
    constraint fk_lote_producto
        foreign key (id_producto)
        references producto (id_producto)
        on delete restrict,
    constraint uq_lote_producto_codigo_vencimiento
        unique (id_producto, codigo_lote, fecha_vencimiento),
    constraint ck_lote_cantidad_no_negativa
        check (cantidad_almacenada >= 0),
    constraint ck_lote_estado_almacen
        check (estado_almacen in ('DISPONIBLE', 'ALERTA_3M', 'CUARENTENA', 'VENCIDO', 'RETIRADO'))
);

create table pedido (
    id_pedido                integer       generated always as identity,
    id_laboratorio           integer       not null,
    fecha_solicitud          date          not null default current_date,
    fecha_entrega_programada date          not null,
    turno_entrega            varchar(20)   not null default 'MANANA',
    numero_factura           varchar(40),
    monto_estimado_total     numeric(12,2) not null default 0.00,
    estado_pedido            varchar(20)   not null default 'SOLICITADO',

    constraint pk_pedido
        primary key (id_pedido),
    constraint fk_pedido_laboratorio
        foreign key (id_laboratorio)
        references laboratorio (id_laboratorio)
        on delete restrict,
    constraint uq_pedido_laboratorio_factura
        unique (id_laboratorio, numero_factura),
    constraint ck_pedido_fecha_entrega
        check (fecha_entrega_programada >= fecha_solicitud),
    constraint ck_pedido_dias_entrega_mar_jue_sab
        check (extract(isodow from fecha_entrega_programada) in (2, 4, 6)),
    constraint ck_pedido_turno_manana
        check (turno_entrega = 'MANANA'),
    constraint ck_pedido_monto_estimado_no_negativo
        check (monto_estimado_total >= 0),
    constraint ck_pedido_estado
        check (estado_pedido in ('SOLICITADO', 'CONFIRMADO', 'RECIBIDO_PARCIAL', 'RECIBIDO_COMPLETO', 'ANULADO'))
);

create table detalle_pedido (
    id_detalle_pedido        integer       generated always as identity,
    id_pedido                integer       not null,
    id_producto              integer       not null,
    id_lote                  integer,
    cantidad_pedida          integer       not null,
    cantidad_recibida        integer       not null default 0,
    precio_unitario_estimado numeric(12,2) not null,
    observacion_recepcion    varchar(250),

    constraint pk_detalle_pedido
        primary key (id_detalle_pedido),
    constraint fk_detalle_pedido_pedido
        foreign key (id_pedido)
        references pedido (id_pedido)
        on delete cascade,
    constraint fk_detalle_pedido_producto
        foreign key (id_producto)
        references producto (id_producto)
        on delete restrict,
    constraint fk_detalle_pedido_lote
        foreign key (id_lote)
        references lote (id_lote)
        on delete set null,
    constraint ck_cantidad_positiva
        check (cantidad_pedida > 0),
    constraint ck_detalle_pedido_cantidad_recibida_valida
        check (cantidad_recibida >= 0 and cantidad_recibida <= cantidad_pedida),
    constraint ck_detalle_pedido_precio_unitario_positivo
        check (precio_unitario_estimado > 0)
);

create table devolucion (
    id_devolucion        integer      generated always as identity,
    id_detalle_pedido    integer      not null,
    fecha_devolucion     date         not null default current_date,
    motivo               varchar(250) not null,
    factura_anulada      varchar(40)  not null,
    nuevo_numero_factura varchar(40),

    constraint pk_devolucion
        primary key (id_devolucion),
    constraint fk_devolucion_detalle_pedido
        foreign key (id_detalle_pedido)
        references detalle_pedido (id_detalle_pedido)
        on delete restrict,
    constraint ck_devolucion_motivo_no_vacio
        check (btrim(motivo) <> ''),
    constraint ck_devolucion_factura_anulada_no_vacia
        check (btrim(factura_anulada) <> ''),
    constraint ck_devolucion_facturas_distintas
        check (nuevo_numero_factura is null or btrim(nuevo_numero_factura) <> btrim(factura_anulada))
);

commit;