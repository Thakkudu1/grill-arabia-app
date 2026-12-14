-- Grill Arabia Online Store schema
create extension if not exists pgcrypto;

create table if not exists public.grill_store_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
create table if not exists public.grill_store_products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null default 'General',
  description text not null default '',
  price numeric(10,2) not null check (price >= 0),
  image_url text not null default '',
  stock integer not null default 0 check (stock >= 0),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.grill_store_orders (
  id uuid primary key default gen_random_uuid(),
  customer_name text not null,
  phone text not null,
  delivery_address text not null,
  notes text not null default '',
  items jsonb not null check (jsonb_typeof(items) = 'array'),
  total numeric(10,2) not null check (total >= 0),
  status text not null default 'New'
    check (status in ('New','Confirmed','Preparing','Out for delivery','Delivered','Cancelled')),
  created_at timestamptz not null default now()
);

alter table public.grill_store_admins enable row level security;
alter table public.grill_store_products enable row level security;
alter table public.grill_store_orders enable row level security;

drop policy if exists "Grill store admins read own row" on public.grill_store_admins;
create policy "Grill store admins read own row" on public.grill_store_admins
for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "Public reads active Grill store products" on public.grill_store_products;
create policy "Public reads active Grill store products" on public.grill_store_products
for select to anon, authenticated using (
  active = true or exists (select 1 from public.grill_store_admins a where a.user_id = (select auth.uid()))
);
drop policy if exists "Admins manage Grill store products" on public.grill_store_products;
create policy "Admins manage Grill store products" on public.grill_store_products
for all to authenticated using (
  exists (select 1 from public.grill_store_admins a where a.user_id = (select auth.uid()))
) with check (
  exists (select 1 from public.grill_store_admins a where a.user_id = (select auth.uid()))
);

drop policy if exists "Customers submit Grill store orders" on public.grill_store_orders;
create policy "Customers submit Grill store orders" on public.grill_store_orders
for insert to anon, authenticated with check (
  length(trim(customer_name)) between 2 and 100 and
  length(regexp_replace(phone, '[^0-9]', '', 'g')) between 8 and 15 and
  length(trim(delivery_address)) >= 5 and jsonb_typeof(items) = 'array'
);
drop policy if exists "Admins read Grill store orders" on public.grill_store_orders;
create policy "Admins read Grill store orders" on public.grill_store_orders
for select to authenticated using (
  exists (select 1 from public.grill_store_admins a where a.user_id = (select auth.uid()))
);
drop policy if exists "Admins update Grill store orders" on public.grill_store_orders;
create policy "Admins update Grill store orders" on public.grill_store_orders
for update to authenticated using (
  exists (select 1 from public.grill_store_admins a where a.user_id = (select auth.uid()))
) with check (
  exists (select 1 from public.grill_store_admins a where a.user_id = (select auth.uid()))
);

grant select on public.grill_store_products to anon, authenticated;
revoke all on public.grill_store_orders from public;
revoke all on public.grill_store_orders from anon;
grant insert on public.grill_store_orders to anon;
grant select, insert, update on public.grill_store_orders to authenticated;
grant select on public.grill_store_admins to authenticated;
grant insert, update, delete on public.grill_store_products to authenticated;

create index if not exists grill_store_products_active_category_idx on public.grill_store_products(active, category);
create index if not exists grill_store_orders_created_at_idx on public.grill_store_orders(created_at desc);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('grill-store-products','grill-store-products',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

drop policy if exists "Public can view Grill store product images" on storage.objects;
create policy "Public can view Grill store product images" on storage.objects
for select to anon, authenticated using (bucket_id='grill-store-products');
drop policy if exists "Admins upload Grill store product images" on storage.objects;
create policy "Admins upload Grill store product images" on storage.objects
for insert to authenticated with check (bucket_id='grill-store-products' and exists (select 1 from public.grill_store_admins a where a.user_id=(select auth.uid())));
drop policy if exists "Admins update Grill store product images" on storage.objects;
create policy "Admins update Grill store product images" on storage.objects
for update to authenticated using (bucket_id='grill-store-products' and exists (select 1 from public.grill_store_admins a where a.user_id=(select auth.uid())))
with check (bucket_id='grill-store-products' and exists (select 1 from public.grill_store_admins a where a.user_id=(select auth.uid())));
drop policy if exists "Admins delete Grill store product images" on storage.objects;
create policy "Admins delete Grill store product images" on storage.objects
for delete to authenticated using (bucket_id='grill-store-products' and exists (select 1 from public.grill_store_admins a where a.user_id=(select auth.uid())));

-- After creating the owner account in Supabase Authentication > Users,
-- add the user's UUID to the allowlist:
-- insert into public.grill_store_admins(user_id) values ('OWNER_AUTH_USER_UUID');
