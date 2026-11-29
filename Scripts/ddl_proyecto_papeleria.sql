create table proveedor (
    id_proveedor numeric (10,0) not null,
    numero varchar(15) not null,
    calle varchar(100) not null,
    colonia varchar(100) not null,
    cp char(5) not null,
    estado varchar(50) not null,
    nombre_prov varchar(100) not null,
    razon_social varchar(150) not null,
    constraint proveedor_pk primary key (id_proveedor)
);

create table telefono_proveedor (
    id_proveedor numeric (10,0) not null,
    telefono varchar(20) not null,
    constraint telefono_proveedor_pk primary key (id_proveedor, telefono),
    constraint id_proveedor_fk foreign key (id_proveedor) references proveedor(id_proveedor)
);

create table producto (
    id_producto numeric (10,0) not null,
    fecha_compra date not null,
    codigo_barras varchar(20) not null,
    nombre_producto varchar(100) not null,
    marca varchar(100) not null,
    descripcion varchar(255) not null,
    precio_compra numeric(12,2) not null,
    precio_venta numeric(12,2) not null,
    stock integer not null,
    foto bytea not null,
    tipo_producto smallint not null,
    constraint producto_pk primary key (id_producto),
    constraint codigo_barras_uq unique (codigo_barras),
    constraint precio_compra_ck check (precio_compra > 0),
    constraint precio_venta_ck check (precio_venta > 0),
    constraint stock_ck check (stock >= 0),
    constraint tipo_producto_ck check (tipo_producto in (1, 2, 3, 4))
);

create table surte (
    id_proveedor numeric(10,0) not null,
    id_producto numeric(10,0) not null,
    constraint surte_pk primary key (id_proveedor, id_producto),
    constraint surte_proveedor_fk foreign key (id_proveedor) references proveedor(id_proveedor),
    constraint surte_producto_fk foreign key (id_producto) references producto(id_producto)
);

create table cliente (
    id_cliente numeric(10,0) not null,
    rfc varchar(13) not null,
    nombre_cliente varchar(100) not null,
    ap_paterno varchar(50) null,
    ap_materno varchar(50) null,
    estado varchar(50) not null,
    cp char(5) not null,
    colonia varchar(100) not null,
    numero varchar(15) not null,
    calle varchar (100) not null,
    constraint cliente_pk primary key (id_cliente),
    constraint rfc_uq unique (rfc)
);

create table email_cliente (
    id_cliente numeric (10,0) not null,
    email varchar(150) not null,
    constraint email_cliente_pk primary key (id_cliente, email),
    constraint id_cliente_fk foreign key (id_cliente) references cliente(id_cliente)
);

create sequence venta_seq start 1 increment 1;
create table venta (
    id_venta numeric (10,0) not null,
    num_venta varchar(20) default 'VENT-' || lpad(nextval('venta_seq')::text, 3, '0') not null,
    fecha_venta date not null,
    total_venta numeric(14,2) default 0 not null, -- falta ponerle su trigger
    id_cliente numeric (10,0) not null,
    constraint venta_pk primary key (id_venta),
    constraint id_cliente_fk foreign key (id_cliente) references cliente(id_cliente),
    constraint total_venta_ck check (total_venta >= 0),
    constraint num_venta_uq unique (num_venta),
    constraint num_venta_ck check (num_venta ~ '^VENT-[0-9]{3}$')
);


create table incluye (
    id_producto numeric(10,0) not null,
    id_venta numeric (10,0) not null,
    cantidad integer not null,
    precio_unitario numeric(12,2) not null,
    costo_unitario numeric(12,2) not null,
    total_por_articulo numeric(14, 2) not null,
    constraint incluye_pk primary key (id_producto, id_venta),
    constraint id_producto_fk foreign key (id_producto) references producto(id_producto),
    constraint id_venta_fk foreign key (id_venta) references venta(id_venta),
    constraint cantidad_ck check (cantidad > 0),
    constraint precio_unitario_ck check (precio_unitario > 0),
    constraint costo_unitario_ck check (costo_unitario > 0),
    constraint total_por_articulo_ck check (total_por_articulo > 0)
);

-- =====================================================================
-- Trigger 1: total por artículo en INCLUYE
-- =====================================================================
-- Calcula total_por_articulo como cantidad * precio_unitario cada vez
-- que se inserta o se modifica un renglón de INCLUYE.
-- Es BEFORE porque modifica el mismo renglón antes de que se guarde.
-- Como corre antes de revisar los NOT NULL y los CHECK, en el insert no
-- hace falta mandar total_por_articulo, el trigger lo llena.

create or replace function fn_total_por_articulo()
returns trigger as $$
begin
  -- new es el renglón que se va a guardar
  -- se calcula el total del artículo y se escribe en el mismo renglón
  new.total_por_articulo := new.cantidad * new.precio_unitario;
  -- se regresa new para que se guarde el renglón con el valor calculado
  return new;
end;
$$ language plpgsql;

create trigger trg_total_por_articulo
before insert or update on incluye
for each row execute function fn_total_por_articulo(); 

-- =====================================================================
-- Trigger 2: total de la venta en VENTA
-- =====================================================================
-- Cada vez que se inserta, modifica o borra un renglón de INCLUYE,
-- vuelve a sumar los total_por_articulo de esa venta y guarda el
-- resultado en venta.total_venta.
-- Es AFTER porque la suma debe tomar en cuenta el renglón que ya se
-- guardó (o que ya se borró).
-- No suma ni resta solo lo que cambió, recalcula el total completo.

create or replace function fn_total_venta()
returns trigger as $$
declare
-- número de la venta a la que pertenece el renglón que cambió
  v_id_venta numeric(10,0);
begin
  -- se obtiene el id de la venta
  -- en un DELETE no existe new, por eso se toma de old (el renglón borrado)
  -- en INSERT y UPDATE se toma de new
  -- tg_op la llena PostgreSQL con 'INSERT', 'UPDATE' o 'DELETE', es una variable de postgresql
  if tg_op = 'DELETE' then
    v_id_venta := old.id_venta;
  else
    v_id_venta := new.id_venta;
  end if;

  -- se suman los artículos que quedan en INCLUYE para esa venta
  -- si ya no queda ninguno, sum regresa null y coalesce lo cambia por 0
  -- así total_venta no rompe la restricción NOT NULL
  update venta
     set total_venta = coalesce((select sum(total_por_articulo)
                                   from incluye
                                  where id_venta = v_id_venta), 0)
   where id_venta = v_id_venta;

  -- en un trigger AFTER el valor de retorno no se usa, se regresa null
  return null;
end;
$$ language plpgsql;

create trigger trg_total_venta
after insert or update or delete on incluye
for each row execute function fn_total_venta();