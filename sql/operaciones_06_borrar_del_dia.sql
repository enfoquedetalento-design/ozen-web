-- Operaciones: permitir borrar órdenes creadas HOY (14 dic 2026, pedido de Santiago), como en la
-- Lista de ventas. La base solo deja borrar una orden si es de hoy (hora de Colombia) y no tiene
-- venta asociada. Correr primero en PRÁCTICA y luego en REAL.

drop policy if exists "op_externas_borrar_hoy" on operaciones_externas;
create policy "op_externas_borrar_hoy" on operaciones_externas for delete to anon, authenticated
  using (fecha = (now() at time zone 'America/Bogota')::date and venta_id is null);
