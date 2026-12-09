-- Drivewise private admin access + website content store
create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.admin_users enable row level security;
drop policy if exists "Admins can read own admin grant" on public.admin_users;
create policy "Admins can read own admin grant" on public.admin_users for select to authenticated using (user_id = auth.uid());

create or replace function public.is_drivewise_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.admin_users where user_id = auth.uid()); $$;
revoke all on function public.is_drivewise_admin() from public;
grant execute on function public.is_drivewise_admin() to authenticated;

create table if not exists public.admin_site_content (
  id uuid primary key default gen_random_uuid(),
  key text not null unique,
  title text not null,
  body text not null default '',
  published boolean not null default false,
  updated_at timestamptz not null default now()
);
alter table public.admin_site_content enable row level security;
drop policy if exists "Public can read published website content" on public.admin_site_content;
create policy "Public can read published website content" on public.admin_site_content for select to anon, authenticated using (published = true);
drop policy if exists "Admins can manage website content" on public.admin_site_content;
create policy "Admins can manage website content" on public.admin_site_content for all to authenticated using (public.is_drivewise_admin()) with check (public.is_drivewise_admin());
grant select on public.admin_site_content to anon, authenticated;
grant insert, update, delete on public.admin_site_content to authenticated;

-- After creating the owner account in Supabase Auth, authorize it using its actual UUID:
-- insert into public.admin_users (user_id) values ('AUTH-USER-UUID-HERE');
