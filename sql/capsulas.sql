-- ════════════════════════════════════════════════════════════════════════════
-- Escuela OZEN · Cápsulas de preguntas (18 dic 2026)
-- Una pregunta de repaso por día programado. Se guarda una copia de la pregunta (por si después
-- se edita o se borra del curso), cuándo abrió cada persona la cápsula y su respuesta (una sola).
-- Aperturas y respuestas solo se leen y se agregan: nadie puede cambiarlas ni borrarlas.
-- No toca datos existentes. Se puede correr más de una vez.
-- Correr primero en PRÁCTICA; en la REAL antes de subir el código a main.
-- ════════════════════════════════════════════════════════════════════════════

create table if not exists capsulas (
  id           uuid primary key default gen_random_uuid(),
  fecha        date not null unique,                -- una cápsula por día
  pregunta_id  uuid references capacitacion_preguntas(id) on delete set null,
  pregunta     jsonb not null,                      -- copia: enunciado, opciones, correctas, explicacion, imagen_url, curso, leccion
  creada_por   text,
  created_at   timestamptz not null default now()
);

create table if not exists capsula_aperturas (
  id          uuid primary key default gen_random_uuid(),
  capsula_id  uuid not null references capsulas(id) on delete cascade,
  usuario_id  text not null,
  created_at  timestamptz not null default now(),
  unique (capsula_id, usuario_id)
);

create table if not exists capsula_respuestas (
  id              uuid primary key default gen_random_uuid(),
  capsula_id      uuid not null references capsulas(id) on delete cascade,
  usuario_id      text not null,
  usuario_nombre  text,
  elegidas        jsonb not null,                   -- posiciones elegidas en la copia de la pregunta
  acierto         boolean not null,
  created_at      timestamptz not null default now(),
  unique (capsula_id, usuario_id)
);
create index if not exists capsula_respuestas_capsula_idx on capsula_respuestas(capsula_id);
create index if not exists capsula_aperturas_capsula_idx  on capsula_aperturas(capsula_id);

alter table capsulas            enable row level security;
alter table capsula_aperturas   enable row level security;
alter table capsula_respuestas  enable row level security;

drop policy if exists "capsulas_todo"             on capsulas;
drop policy if exists "capsula_aperturas_leer"    on capsula_aperturas;
drop policy if exists "capsula_aperturas_agregar" on capsula_aperturas;
drop policy if exists "capsula_respuestas_leer"   on capsula_respuestas;
drop policy if exists "capsula_respuestas_agregar" on capsula_respuestas;

create policy "capsulas_todo"              on capsulas           for all    to anon, authenticated using (true) with check (true);
create policy "capsula_aperturas_leer"     on capsula_aperturas  for select to anon, authenticated using (true);
create policy "capsula_aperturas_agregar"  on capsula_aperturas  for insert to anon, authenticated with check (true);
create policy "capsula_respuestas_leer"    on capsula_respuestas for select to anon, authenticated using (true);
create policy "capsula_respuestas_agregar" on capsula_respuestas for insert to anon, authenticated with check (true);

-- Pulso de versiones (si existe): así la página baja estas tablas solo cuando cambian.
do $$
declare t text;
begin
  if to_regprocedure('bump_tabla_version()') is null then return; end if;
  foreach t in array array['capsulas','capsula_aperturas','capsula_respuestas'] loop
    execute format('drop trigger if exists trg_pulso_version on public.%I', t);
    execute format('create trigger trg_pulso_version after insert or update or delete on public.%I for each statement execute function bump_tabla_version()', t);
    insert into tabla_versiones (tabla, version) values (t, 0) on conflict (tabla) do nothing;
  end loop;
end $$;

-- Confirma: debe listar las 3 tablas.
select table_name from information_schema.tables where table_name in ('capsulas','capsula_aperturas','capsula_respuestas') order by 1;
