-- KosFinder v1 initial schema and RLS policies

drop table if exists public.kos cascade;

create table if not exists public.kos (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  nama text not null check (char_length(btrim(nama)) > 0),
  area_alamat text not null check (char_length(btrim(area_alamat)) > 0),
  harga_bulanan integer not null check (harga_bulanan > 0),
  jenis_kos text not null check (jenis_kos in ('Putra', 'Putri', 'Campur')),
  sisa_kamar integer not null check (sisa_kamar >= 0),
  fasilitas text[] not null default '{}' check (
    fasilitas <@ array['Wi-Fi', 'AC', 'Kamar Mandi Dalam', 'Parkir Motor']::text[]
  ),
  catatan text,
  nomor_hp_wa text not null check (char_length(btrim(nomor_hp_wa)) > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_kos_created_at_desc on public.kos (created_at desc);
create index if not exists idx_kos_owner_id on public.kos (owner_id);
create index if not exists idx_kos_fasilitas_gin on public.kos using gin (fasilitas);

create or replace function public.set_kos_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_kos_updated_at on public.kos;
create trigger trg_kos_updated_at
  before update on public.kos
  for each row
  execute function public.set_kos_updated_at();

alter table public.kos enable row level security;

create policy "kos_select_public"
  on public.kos
  for select
  to anon, authenticated
  using (true);

create policy "kos_insert_owner"
  on public.kos
  for insert
  to authenticated
  with check (auth.uid() = owner_id);

create policy "kos_update_owner"
  on public.kos
  for update
  to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

create policy "kos_delete_owner"
  on public.kos
  for delete
  to authenticated
  using (auth.uid() = owner_id);

