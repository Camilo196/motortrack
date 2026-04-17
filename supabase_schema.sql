create extension if not exists pgcrypto;

create table if not exists public.vehicles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  marca text not null,
  modelo text not null,
  anio integer not null,
  placa text not null,
  tipo text not null,
  km_actuales numeric not null default 0,
  km_iniciales numeric not null default 0,
  consumo_promedio numeric not null default 0.09,
  recargas_registradas integer not null default 0,
  calibrado boolean not null default false,
  foto_url text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  vehicle_id uuid references public.vehicles(id) on delete cascade not null,
  categoria text not null,
  valor numeric not null,
  fecha timestamptz not null default now(),
  km_al_momento numeric not null default 0,
  litros_cargados numeric,
  precio_litro numeric,
  km_recorridos numeric,
  fecha_vencimiento timestamptz,
  nota text,
  created_at timestamptz default now()
);

create table if not exists public.reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  vehicle_id uuid references public.vehicles(id) on delete cascade not null,
  categoria text not null,
  nombre text not null,
  intervalo_km numeric,
  ultimo_km numeric,
  intervalo_dias integer,
  ultima_fecha timestamptz,
  fecha_vencimiento timestamptz,
  dias_anticipacion integer not null default 30,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.account_deletion_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null unique,
  email text,
  reason text,
  status text not null default 'requested',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.vehicles enable row level security;
alter table public.expenses enable row level security;
alter table public.reminders enable row level security;
alter table public.account_deletion_requests enable row level security;

drop policy if exists "Users can manage their own vehicles" on public.vehicles;
create policy "Users can manage their own vehicles"
  on public.vehicles for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can manage their own expenses" on public.expenses;
create policy "Users can manage their own expenses"
  on public.expenses for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can manage their own reminders" on public.reminders;
create policy "Users can manage their own reminders"
  on public.reminders for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can manage their own deletion requests" on public.account_deletion_requests;
create policy "Users can manage their own deletion requests"
  on public.account_deletion_requests for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create index if not exists expenses_vehicle_fecha_idx
  on public.expenses (vehicle_id, fecha desc);

create index if not exists expenses_user_fecha_idx
  on public.expenses (user_id, fecha desc);

create index if not exists reminders_vehicle_idx
  on public.reminders (vehicle_id);

create index if not exists reminders_user_idx
  on public.reminders (user_id);

create index if not exists account_deletion_requests_status_updated_idx
  on public.account_deletion_requests (status, updated_at desc);
