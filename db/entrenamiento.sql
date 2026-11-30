-- Entrenamiento juveniles · esquema (Supabase / Postgres)
--
-- Tablas para la app entrenamiento/index.html: jugadores con PIN, registro de
-- cada sesión (pesos, km, asistencia), avisos de los jugadores y configuración.
-- Los jugadores no tienen cuenta: entran con nombre + PIN, igual que la app de
-- referencia. Por eso la clave pública (anon) puede leer y escribir estas
-- tablas. No guardes acá nada más sensible que pesos y asistencia.
--
-- Para instalarlo: Supabase > SQL Editor > pegar todo > Run.
-- Se puede correr más de una vez sin romper nada.

create table if not exists ent_jugadores (
  id         text primary key,
  nombre     text not null,
  categoria  text,
  pin        text not null,
  activo     boolean not null default true,
  creado     timestamptz not null default now()
);

create table if not exists ent_registros (
  id          text primary key,            -- jugador|mes|sesion|semana
  jugador_id  text not null references ent_jugadores(id) on delete cascade,
  mes         text not null,               -- dic26, ene27, feb27
  sesion      int  not null,               -- 1..5
  semana      int  not null,               -- 1..5
  fecha       date,
  hecho       boolean not null default true,
  cargas      jsonb not null default '{}'::jsonb,
  dolor       boolean not null default false,
  nota        text,
  updated_at  timestamptz not null default now()
);
create index if not exists ent_registros_jug on ent_registros (jugador_id);
create index if not exists ent_registros_mes on ent_registros (mes);

create table if not exists ent_avisos (
  id          bigserial primary key,
  jugador_id  text not null references ent_jugadores(id) on delete cascade,
  tipo        text not null default 'otro',
  texto       text,
  fecha       timestamptz not null default now(),
  leido       boolean not null default false
);

create table if not exists ent_config (
  clave  text primary key,
  valor  text
);

-- PIN del profe (cambialo acá o desde la app, en Ajustes)
insert into ent_config (clave, valor) values ('profe_pin', '123456')
on conflict (clave) do nothing;

alter table ent_jugadores enable row level security;
alter table ent_registros enable row level security;
alter table ent_avisos    enable row level security;
alter table ent_config    enable row level security;

drop policy if exists ent_jugadores_all on ent_jugadores;
create policy ent_jugadores_all on ent_jugadores for all to anon, authenticated using (true) with check (true);
drop policy if exists ent_registros_all on ent_registros;
create policy ent_registros_all on ent_registros for all to anon, authenticated using (true) with check (true);
drop policy if exists ent_avisos_all on ent_avisos;
create policy ent_avisos_all on ent_avisos for all to anon, authenticated using (true) with check (true);
drop policy if exists ent_config_all on ent_config;
create policy ent_config_all on ent_config for all to anon, authenticated using (true) with check (true);

grant select, insert, update, delete on ent_jugadores, ent_registros, ent_avisos, ent_config to anon, authenticated;
grant usage, select on sequence ent_avisos_id_seq to anon, authenticated;
