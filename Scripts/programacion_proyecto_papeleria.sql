-- PROYECTO PAPELERIA - EQUIPO 4
-- Toda la programación de la base: triggers, vista de factura, funciones,
-- vistas del dashboard e índices.
-- Se corre después del ddl y antes del dml.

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
