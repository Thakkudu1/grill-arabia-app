-- MS1 shop database schema (run in Supabase SQL Editor)
create extension if not exists pgcrypto;

create table if not exists public.ms1_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.ms1_products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null default 'General',
  description text not null default '',
  price numeric(12,2) not null check (price >= 0),
  image_url text not null default '',
  stock integer not null default 0 check (stock >= 0),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.ms1_orders (
  id uuid primary key default gen_random_uuid(),
  customer_name text not null,
  phone text not null,
  delivery_address text not null,
  items jsonb not null,
  total numeric(12,2) not null check (total >= 0),
  status text not null default 'New'
    check (status in ('New','Confirmed','Packed','Out for delivery','Delivered','Cancelled')),
  created_at timestamptz not null default now()
);

create or replace function public.ms1_is_admin()
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (select 1 from public.ms1_admins where user_id = auth.uid());
$$;

alter table public.ms1_admins enable row level security;
alter table public.ms1_products enable row level security;
alter table public.ms1_orders enable row level security;

drop policy if exists "Public can view active MS1 products" on public.ms1_products;
create policy "Public can view active MS1 products" on public.ms1_products
for select using (active = true or public.ms1_is_admin());

drop policy if exists "Admins manage MS1 products" on public.ms1_products;
create policy "Admins manage MS1 products" on public.ms1_products
for all using (public.ms1_is_admin()) with check (public.ms1_is_admin());

drop policy if exists "Customers can place MS1 orders" on public.ms1_orders;
create policy "Customers can place MS1 orders" on public.ms1_orders
for insert with check (
  length(trim(customer_name)) > 0 and
  length(trim(phone)) >= 8 and
  length(trim(delivery_address)) > 0 and
  jsonb_typeof(items) = 'array'
);

drop policy if exists "Admins view MS1 orders" on public.ms1_orders;
create policy "Admins view MS1 orders" on public.ms1_orders
for select using (public.ms1_is_admin());

drop policy if exists "Admins update MS1 orders" on public.ms1_orders;
create policy "Admins update MS1 orders" on public.ms1_orders
for update using (public.ms1_is_admin()) with check (public.ms1_is_admin());

drop policy if exists "Admins view own admin row" on public.ms1_admins;
create policy "Admins view own admin row" on public.ms1_admins
for select using (user_id = auth.uid());

create index if not exists ms1_products_active_category_idx on public.ms1_products(active, category);
create index if not exists ms1_orders_created_at_idx on public.ms1_orders(created_at desc);

-- After creating the owner account in Supabase Authentication > Users,
-- add that user's UUID to the admin allowlist:
-- insert into public.ms1_admins(user_id) values ('PASTE_AUTH_USER_UUID_HERE');
