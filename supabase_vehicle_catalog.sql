-- =====================================================
-- MotorTrack - Catalogo de marcas y modelos por tipo
-- Ejecuta esto en Supabase > SQL Editor > New query
-- =====================================================

create table if not exists public.vehicle_catalog (
  id bigint generated always as identity primary key,
  tipo text not null,
  marca text not null,
  modelo text not null,
  activo boolean not null default true,
  created_at timestamptz not null default now(),
  unique (tipo, marca, modelo)
);

create index if not exists vehicle_catalog_tipo_marca_idx
  on public.vehicle_catalog (tipo, marca);

alter table public.vehicle_catalog enable row level security;

drop policy if exists "Vehicle catalog readable by authenticated users" on public.vehicle_catalog;
create policy "Vehicle catalog readable by authenticated users"
  on public.vehicle_catalog
  for select
  to authenticated
  using (true);

insert into public.vehicle_catalog (tipo, marca, modelo) values
  ('moto', 'AKT', 'NKD 125'),
  ('moto', 'AKT', 'TT 150'),
  ('moto', 'Bajaj', 'Boxer CT 100'),
  ('moto', 'Bajaj', 'Pulsar NS 160'),
  ('moto', 'Bajaj', 'Pulsar NS 200'),
  ('moto', 'Hero', 'XPulse 200'),
  ('moto', 'Honda', 'CB 125F'),
  ('moto', 'Honda', 'CB 160F'),
  ('moto', 'Honda', 'XR 150L'),
  ('moto', 'Kymco', 'Agility Go'),
  ('moto', 'Suzuki', 'GN 125'),
  ('moto', 'TVS', 'Apache RTR 160'),
  ('moto', 'Yamaha', 'FZ 2.0'),
  ('moto', 'Yamaha', 'XTZ 150'),

  ('carro', 'Chevrolet', 'Aveo'),
  ('carro', 'Chevrolet', 'Corsa'),
  ('carro', 'Chevrolet', 'Corsa Evolution'),
  ('carro', 'Chevrolet', 'Onix'),
  ('carro', 'Chevrolet', 'Optra'),
  ('carro', 'Chevrolet', 'Sail'),
  ('carro', 'Chevrolet', 'Spark'),
  ('carro', 'Chevrolet', 'Spark GT'),
  ('carro', 'Ford', 'Fiesta'),
  ('carro', 'Ford', 'Focus'),
  ('carro', 'Hyundai', 'Accent'),
  ('carro', 'Hyundai', 'Grand i10'),
  ('carro', 'Kia', 'Cerato'),
  ('carro', 'Kia', 'Picanto'),
  ('carro', 'Mazda', 'Allegro'),
  ('carro', 'Mazda', 'Mazda 2'),
  ('carro', 'Mazda', 'Mazda 3'),
  ('carro', 'Nissan', 'March'),
  ('carro', 'Nissan', 'Sentra'),
  ('carro', 'Nissan', 'Versa'),
  ('carro', 'Renault', 'Clio'),
  ('carro', 'Renault', 'Duster'),
  ('carro', 'Renault', 'Logan'),
  ('carro', 'Renault', 'Sandero'),
  ('carro', 'Renault', 'Stepway'),
  ('carro', 'Renault', 'Twingo'),
  ('carro', 'Suzuki', 'Swift'),
  ('carro', 'Toyota', 'Corolla'),
  ('carro', 'Toyota', 'Yaris'),
  ('carro', 'Volkswagen', 'Gol'),
  ('carro', 'Volkswagen', 'Jetta'),

  ('camionetaPickup', 'Chevrolet', 'D-Max'),
  ('camionetaPickup', 'Ford', 'Ranger'),
  ('camionetaPickup', 'JAC', 'T8'),
  ('camionetaPickup', 'Mazda', 'BT-50'),
  ('camionetaPickup', 'Nissan', 'Frontier'),
  ('camionetaPickup', 'Renault', 'Alaskan'),
  ('camionetaPickup', 'Toyota', 'Hilux'),
  ('camionetaPickup', 'Volkswagen', 'Amarok'),

  ('camionSencillo', 'Chevrolet', 'NHR'),
  ('camionSencillo', 'Chevrolet', 'NKR'),
  ('camionSencillo', 'Chevrolet', 'NPR'),
  ('camionSencillo', 'Foton', 'Aumark S'),
  ('camionSencillo', 'Hino', '300 Dutro'),
  ('camionSencillo', 'JAC', '1035'),
  ('camionSencillo', 'JMC', 'Carrying'),
  ('camionSencillo', 'Mercedes-Benz', 'Accelo'),

  ('camionDobleTroque', 'Chevrolet', 'FTR'),
  ('camionDobleTroque', 'Chevrolet', 'FVR'),
  ('camionDobleTroque', 'Hino', '500 FC'),
  ('camionDobleTroque', 'Mercedes-Benz', 'Atego 1726'),
  ('camionDobleTroque', 'Scania', 'P310'),
  ('camionDobleTroque', 'Volvo', 'VM 330'),

  ('mula', 'Freightliner', 'Cascadia'),
  ('mula', 'International', 'LT'),
  ('mula', 'Iveco', 'Hi-Way'),
  ('mula', 'Kenworth', 'T680'),
  ('mula', 'Kenworth', 'T800'),
  ('mula', 'Mercedes-Benz', 'Actros'),
  ('mula', 'Scania', 'R450'),
  ('mula', 'Shacman', 'X3000'),
  ('mula', 'Volvo', 'FH')
on conflict (tipo, marca, modelo) do nothing;
