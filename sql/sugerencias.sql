-- ════════════════════════════════════════════════════════════════════════════
-- Sugerencias: botón flotante para reportar errores, ideas o dudas
-- Cualquier persona (de cualquier rol, incluidas las cuentas de tienda) envía desde el botón
-- flotante; Master las ve y las responde en la bandeja. Las capturas (opcionales) van a un
-- espacio aparte. Solo crea cosas nuevas; se puede correr más de una vez.
-- Correr primero en STAGING; luego en producción antes de subir el código a main.
-- ════════════════════════════════════════════════════════════════════════════

create table if not exists sugerencias (
  id             uuid primary key default gen_random_uuid(),
  created_at     timestamptz not null default now(),
  usuario_id     text not null,                 -- texto y sin relación a "usuarios", a propósito
  usuario_nombre text,
  rol            text,
  tipo           text not null default 'error' check (tipo in ('error','idea','duda')),
  texto          text not null,
  modulo         text,                          -- dónde estaba la persona al escribir (área)
  pestana        text,                          -- … y en qué pestaña
  dispositivo    text,                          -- celular | computador
  navegador      text,
  captura_url    text,
  estado         text not null default 'nueva' check (estado in ('nueva','en_revision','resuelta','descartada')),
  respuesta      text,
  atendido_por   text,
  atendido_en    timestamptz
);

create index if not exists sugerencias_estado_idx  on sugerencias (estado, created_at);
create index if not exists sugerencias_usuario_idx on sugerencias (usuario_id, created_at desc);

alter table sugerencias enable row level security;
drop policy if exists "sugerencias_todo" on sugerencias;
create policy "sugerencias_todo" on sugerencias for all to anon, authenticated using (true) with check (true);

-- Capturas: público para lectura (se ven con su link), máximo 2 MB, solo JPG (la app las comprime).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('sugerencias', 'sugerencias', true, 2097152, array['image/jpeg'])
on conflict (id) do nothing;

drop policy if exists "sugerencias_leer"  on storage.objects;
drop policy if exists "sugerencias_subir" on storage.objects;
create policy "sugerencias_leer"  on storage.objects for select to anon, authenticated using (bucket_id = 'sugerencias');
create policy "sugerencias_subir" on storage.objects for insert to anon, authenticated with check (bucket_id = 'sugerencias');

-- Confirma que quedó creada.
select count(*) as sugerencias_existentes from sugerencias;
