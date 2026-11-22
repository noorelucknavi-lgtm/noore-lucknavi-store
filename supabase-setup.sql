-- NOORE LUCKNAVI STORE: run this in Supabase SQL Editor.
-- IMPORTANT: replace OWNER_EMAIL_HERE with the exact email used for your admin login.
-- Run this after creating the owner account in Supabase Authentication → Users.

create extension if not exists pgcrypto;

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  price numeric(10,2) not null default 0 check (price >= 0),
  category text not null default 'Kurtis',
  fabric text,
  sizes text[] not null default '{}',
  stock integer not null default 0 check (stock >= 0),
  description text,
  image_url text,
  is_new boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.products enable row level security;

-- Visitors can only read products that are active and in stock.
drop policy if exists "Public can view available products" on public.products;
create policy "Public can view available products"
  on public.products for select to anon, authenticated
  using (is_active = true and stock > 0);

-- Only the named store owner can read/manage the full inventory.
drop policy if exists "Owner can manage products" on public.products;
create policy "Owner can manage products"
  on public.products for all to authenticated
  using (lower(coalesce(auth.jwt()->>'email','')) = lower('OWNER_EMAIL_HERE'))
  with check (lower(coalesce(auth.jwt()->>'email','')) = lower('OWNER_EMAIL_HERE'));

-- Keep updated_at current when product data changes.
create or replace function public.set_product_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;
drop trigger if exists products_updated_at on public.products;
create trigger products_updated_at before update on public.products
for each row execute function public.set_product_updated_at();

-- Public image bucket. Only the store owner can upload/change/delete files.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-images', 'product-images', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 5242880,
  allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "Public can view product images" on storage.objects;
create policy "Public can view product images" on storage.objects
for select to anon, authenticated using (bucket_id = 'product-images');

drop policy if exists "Owner can upload product images" on storage.objects;
create policy "Owner can upload product images" on storage.objects
for insert to authenticated
with check (bucket_id = 'product-images'
  and lower(coalesce(auth.jwt()->>'email','')) = lower('OWNER_EMAIL_HERE')
  and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Owner can update product images" on storage.objects;
create policy "Owner can update product images" on storage.objects
for update to authenticated
using (bucket_id = 'product-images'
  and lower(coalesce(auth.jwt()->>'email','')) = lower('OWNER_EMAIL_HERE')
  and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'product-images'
  and lower(coalesce(auth.jwt()->>'email','')) = lower('OWNER_EMAIL_HERE')
  and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Owner can delete product images" on storage.objects;
create policy "Owner can delete product images" on storage.objects
for delete to authenticated
using (bucket_id = 'product-images'
  and lower(coalesce(auth.jwt()->>'email','')) = lower('OWNER_EMAIL_HERE')
  and (storage.foldername(name))[1] = auth.uid()::text);
