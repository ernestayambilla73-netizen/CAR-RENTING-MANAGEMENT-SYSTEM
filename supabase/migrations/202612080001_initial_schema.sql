create extension if not exists pgcrypto;
create extension if not exists btree_gist;
create type public.app_role as enum ('customer','owner','company_admin','staff','platform_admin');
create type public.vehicle_status as enum ('pending_approval','available','reserved','rented','maintenance','inactive','retired');
create type public.booking_status as enum ('pending_payment','confirmed','active','completed','cancelled','expired','rejected');
create type public.rental_type as enum ('self_drive','chauffeur');

create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text,
 phone text,
 avatar_url text,
 country_code text not null default 'GH',
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table public.user_roles (
 user_id uuid not null references auth.users(id) on delete cascade,
 role public.app_role not null,
 created_at timestamptz not null default now(),
 primary key(user_id,role)
);
create table public.rental_companies (
 id uuid primary key default gen_random_uuid(),
 legal_name text not null,
 display_name text not null,
 registration_number text,
 verification_status text not null default 'pending' check (verification_status in ('pending','verified','rejected')),
 created_at timestamptz not null default now()
);
create table public.vehicle_owners (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null unique references auth.users(id) on delete cascade,
 company_id uuid references public.rental_companies(id),
 verification_status text not null default 'pending' check (verification_status in ('pending','verified','rejected')),
 payout_email text,
 created_at timestamptz not null default now()
);
create table public.vehicle_categories (
 id uuid primary key default gen_random_uuid(),
 name text not null unique,
 slug text not null unique,
 description text,
 is_active boolean not null default true
);
create table public.locations (
 id uuid primary key default gen_random_uuid(),
 name text not null,
 city text not null,
 region text,
 country_code text not null default 'GH',
 latitude numeric(9,6),
 longitude numeric(9,6),
 is_active boolean not null default true
);
create table public.vehicles (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references public.vehicle_owners(id),
 category_id uuid references public.vehicle_categories(id),
 location_id uuid references public.locations(id),
 make text not null,
 model text not null,
 model_year int not null check (model_year between 1980 and 2100),
 registration_number text,
 description text,
 transmission text not null,
 fuel_type text not null,
 seats int not null check (seats between 1 and 80),
 doors int check (doors between 1 and 8),
 air_conditioning boolean not null default true,
 daily_rate_pesewas bigint not null check (daily_rate_pesewas > 0),
 hourly_rate_pesewas bigint check (hourly_rate_pesewas > 0),
 weekly_rate_pesewas bigint check (weekly_rate_pesewas > 0),
 monthly_rate_pesewas bigint check (monthly_rate_pesewas > 0),
 security_deposit_pesewas bigint not null default 0 check (security_deposit_pesewas >= 0),
 currency char(3) not null default 'GHS',
 status public.vehicle_status not null default 'pending_approval',
 approval_note text,
 mileage_km bigint,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create unique index vehicles_registration_unique on public.vehicles(registration_number) where registration_number is not null;
create index vehicles_discovery_idx on public.vehicles(status,category_id,location_id,daily_rate_pesewas);
create table public.vehicle_images (
 id uuid primary key default gen_random_uuid(),
 vehicle_id uuid not null references public.vehicles(id) on delete cascade,
 storage_path text not null,
 alt_text text,
 sort_order int not null default 0,
 is_cover boolean not null default false,
 created_at timestamptz not null default now()
);
create table public.vehicle_features (
 id uuid primary key default gen_random_uuid(),
 vehicle_id uuid not null references public.vehicles(id) on delete cascade,
 feature_name text not null,
 unique(vehicle_id,feature_name)
);
create table public.bookings (
 id uuid primary key default gen_random_uuid(),
 reference text not null unique default upper(substr(encode(gen_random_bytes(8),'hex'),1,12)),
 vehicle_id uuid not null references public.vehicles(id),
 customer_id uuid not null references auth.users(id),
 pickup_location_id uuid references public.locations(id),
 return_location_id uuid references public.locations(id),
 starts_at timestamptz not null,
 ends_at timestamptz not null,
 rental_kind public.rental_type not null default 'self_drive',
 status public.booking_status not null default 'pending_payment',
 subtotal_pesewas bigint not null check (subtotal_pesewas >= 0),
 deposit_pesewas bigint not null default 0 check (deposit_pesewas >= 0),
 fees_pesewas bigint not null default 0 check (fees_pesewas >= 0),
 total_pesewas bigint not null check (total_pesewas >= 0),
 currency char(3) not null default 'GHS',
 reservation_expires_at timestamptz,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 check (ends_at > starts_at)
);
alter table public.bookings add constraint bookings_no_overlap exclude using gist
 (vehicle_id with =, tstzrange(starts_at,ends_at,'[)') with &&)
 where (status in ('confirmed','active'));
create index bookings_customer_idx on public.bookings(customer_id,created_at desc);
create index bookings_vehicle_dates_idx on public.bookings(vehicle_id,starts_at,ends_at);
create table public.booking_status_history (
 id uuid primary key default gen_random_uuid(),
 booking_id uuid not null references public.bookings(id) on delete cascade,
 changed_by uuid references auth.users(id),
 old_status public.booking_status,
 new_status public.booking_status not null,
 note text,
 created_at timestamptz not null default now()
);
create table public.payments (
 id uuid primary key default gen_random_uuid(),
 booking_id uuid not null references public.bookings(id),
 customer_id uuid not null references auth.users(id),
 provider text not null default 'paystack',
 provider_reference text unique,
 amount_pesewas bigint not null check (amount_pesewas > 0),
 currency char(3) not null default 'GHS',
 status text not null default 'initiated' check (status in ('initiated','pending','succeeded','failed','refunded')),
 verified_at timestamptz,
 created_at timestamptz not null default now()
);
create table public.refunds (
 id uuid primary key default gen_random_uuid(),
 payment_id uuid not null references public.payments(id),
 amount_pesewas bigint not null check (amount_pesewas > 0),
 reason text,
 provider_reference text unique,
 status text not null default 'requested',
 created_at timestamptz not null default now()
);
create table public.owner_payouts (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references public.vehicle_owners(id),
 booking_id uuid references public.bookings(id),
 amount_pesewas bigint not null check (amount_pesewas >= 0),
 currency char(3) not null default 'GHS',
 status text not null default 'pending',
 paid_at timestamptz,
 created_at timestamptz not null default now()
);
create table public.maintenance_records (
 id uuid primary key default gen_random_uuid(),
 vehicle_id uuid not null references public.vehicles(id),
 maintenance_type text not null,
 description text,
 scheduled_at timestamptz,
 completed_at timestamptz,
 cost_pesewas bigint not null default 0 check (cost_pesewas >= 0),
 mileage_km bigint,
 blocks_availability boolean not null default true,
 created_at timestamptz not null default now()
);
create table public.vehicle_inspections (
 id uuid primary key default gen_random_uuid(),
 vehicle_id uuid not null references public.vehicles(id),
 booking_id uuid references public.bookings(id),
 inspector_id uuid references auth.users(id),
 inspection_kind text not null check (inspection_kind in ('before_rental','after_rental','maintenance')),
 notes text,
 damage_report jsonb not null default '[]'::jsonb,
 photo_paths text[] not null default '{}',
 created_at timestamptz not null default now()
);
create table public.insurance_records (
 id uuid primary key default gen_random_uuid(),
 vehicle_id uuid not null references public.vehicles(id),
 provider text,
 policy_number text,
 valid_from date,
 valid_until date,
 document_path text,
 created_at timestamptz not null default now()
);
create table public.customer_documents (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id),
 document_type text not null,
 storage_path text not null,
 verification_status text not null default 'pending',
 reviewed_at timestamptz,
 created_at timestamptz not null default now()
);
create table public.rental_agreements (
 id uuid primary key default gen_random_uuid(),
 booking_id uuid not null unique references public.bookings(id),
 document_path text,
 terms_version text not null,
 signed_at timestamptz,
 created_at timestamptz not null default now()
);
create table public.reviews (
 id uuid primary key default gen_random_uuid(),
 booking_id uuid not null unique references public.bookings(id),
 vehicle_id uuid not null references public.vehicles(id),
 customer_id uuid not null references auth.users(id),
 rating int not null check (rating between 1 and 5),
 comment text,
 is_published boolean not null default false,
 created_at timestamptz not null default now()
);
create table public.notifications (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 title text not null,
 body text not null,
 read_at timestamptz,
 created_at timestamptz not null default now()
);
create table public.support_tickets (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id),
 subject text not null,
 message text not null,
 status text not null default 'open',
 priority text not null default 'normal',
 created_at timestamptz not null default now()
);
create table public.audit_logs (
 id uuid primary key default gen_random_uuid(),
 actor_id uuid references auth.users(id),
 action text not null,
 entity_type text not null,
 entity_id uuid,
 metadata jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now()
);

insert into public.vehicle_categories(name,slug) values
 ('Luxury','luxury'),('SUV','suv'),('Sedan','sedan'),('Sports','sports'),('Bus','bus'),('Minibus','minibus'),('Van','van'),('Pickup Truck','pickup-truck'),('Electric Vehicle','ev'),('Commercial','commercial')
on conflict(slug) do nothing;

alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.rental_companies enable row level security;
alter table public.vehicle_owners enable row level security;
alter table public.vehicle_categories enable row level security;
alter table public.locations enable row level security;
alter table public.vehicles enable row level security;
alter table public.vehicle_images enable row level security;
alter table public.vehicle_features enable row level security;
alter table public.bookings enable row level security;
alter table public.booking_status_history enable row level security;
alter table public.payments enable row level security;
alter table public.refunds enable row level security;
alter table public.owner_payouts enable row level security;
alter table public.maintenance_records enable row level security;
alter table public.vehicle_inspections enable row level security;
alter table public.insurance_records enable row level security;
alter table public.customer_documents enable row level security;
alter table public.rental_agreements enable row level security;
alter table public.reviews enable row level security;
alter table public.notifications enable row level security;
alter table public.support_tickets enable row level security;
alter table public.audit_logs enable row level security;

create policy "profiles read own" on public.profiles for select to authenticated using ((select auth.uid())=id);
create policy "profiles insert own" on public.profiles for insert to authenticated with check ((select auth.uid())=id);
create policy "profiles update own" on public.profiles for update to authenticated using ((select auth.uid())=id) with check ((select auth.uid())=id);
create policy "roles read own" on public.user_roles for select to authenticated using ((select auth.uid())=user_id);
create policy "categories public read" on public.vehicle_categories for select to anon,authenticated using (is_active);
create policy "locations public read" on public.locations for select to anon,authenticated using (is_active);
create policy "companies owner read" on public.rental_companies for select to authenticated using (exists(select 1 from public.vehicle_owners o where o.company_id=id and o.user_id=(select auth.uid())));
create policy "owners read own" on public.vehicle_owners for select to authenticated using (user_id=(select auth.uid()));
create policy "owners create own" on public.vehicle_owners for insert to authenticated with check (user_id=(select auth.uid()));
create policy "vehicles public approved read" on public.vehicles for select to anon,authenticated using (status='available');
create policy "vehicles owner read" on public.vehicles for select to authenticated using (exists(select 1 from public.vehicle_owners o where o.id=owner_id and o.user_id=(select auth.uid())));
create policy "vehicles owner create" on public.vehicles for insert to authenticated with check (exists(select 1 from public.vehicle_owners o where o.id=owner_id and o.user_id=(select auth.uid())));
create policy "vehicles owner update" on public.vehicles for update to authenticated using (exists(select 1 from public.vehicle_owners o where o.id=owner_id and o.user_id=(select auth.uid()))) with check (exists(select 1 from public.vehicle_owners o where o.id=owner_id and o.user_id=(select auth.uid())));
create policy "vehicle images public read" on public.vehicle_images for select to anon,authenticated using (exists(select 1 from public.vehicles v where v.id=vehicle_id and v.status='available'));
create policy "vehicle features public read" on public.vehicle_features for select to anon,authenticated using (exists(select 1 from public.vehicles v where v.id=vehicle_id and v.status='available'));
create policy "bookings customer read" on public.bookings for select to authenticated using (customer_id=(select auth.uid()));
create policy "bookings customer create" on public.bookings for insert to authenticated with check (customer_id=(select auth.uid()) and status='pending_payment');
create policy "booking history customer read" on public.booking_status_history for select to authenticated using (exists(select 1 from public.bookings b where b.id=booking_id and b.customer_id=(select auth.uid())));
create policy "payments customer read" on public.payments for select to authenticated using (customer_id=(select auth.uid()));
create policy "customer documents own read" on public.customer_documents for select to authenticated using (user_id=(select auth.uid()));
create policy "customer documents own insert" on public.customer_documents for insert to authenticated with check (user_id=(select auth.uid()));
create policy "rental agreements customer read" on public.rental_agreements for select to authenticated using (exists(select 1 from public.bookings b where b.id=booking_id and b.customer_id=(select auth.uid())));
create policy "reviews published read" on public.reviews for select to anon,authenticated using (is_published);
create policy "reviews customer read" on public.reviews for select to authenticated using (customer_id=(select auth.uid()));
create policy "reviews customer create" on public.reviews for insert to authenticated with check (customer_id=(select auth.uid()) and exists(select 1 from public.bookings b where b.id=booking_id and b.customer_id=(select auth.uid()) and b.vehicle_id=vehicle_id and b.status='completed'));
create policy "notifications own read" on public.notifications for select to authenticated using (user_id=(select auth.uid()));
create policy "notifications own update" on public.notifications for update to authenticated using (user_id=(select auth.uid())) with check (user_id=(select auth.uid()));
create policy "support own read" on public.support_tickets for select to authenticated using (user_id=(select auth.uid()));
create policy "support own create" on public.support_tickets for insert to authenticated with check (user_id=(select auth.uid()));
create policy "maintenance owner read" on public.maintenance_records for select to authenticated using (exists(select 1 from public.vehicles v join public.vehicle_owners o on o.id=v.owner_id where v.id=vehicle_id and o.user_id=(select auth.uid())));
create policy "inspections owner read" on public.vehicle_inspections for select to authenticated using (exists(select 1 from public.vehicles v join public.vehicle_owners o on o.id=v.owner_id where v.id=vehicle_id and o.user_id=(select auth.uid())));
create policy "insurance owner read" on public.insurance_records for select to authenticated using (exists(select 1 from public.vehicles v join public.vehicle_owners o on o.id=v.owner_id where v.id=vehicle_id and o.user_id=(select auth.uid())));
create policy "payout owner read" on public.owner_payouts for select to authenticated using (exists(select 1 from public.vehicle_owners o where o.id=owner_id and o.user_id=(select auth.uid())));

grant select on public.vehicle_categories,public.locations,public.vehicles,public.vehicle_images,public.vehicle_features,public.reviews to anon,authenticated;
grant select,insert,update on public.profiles to authenticated;
grant select on public.user_roles to authenticated;
grant select,insert on public.vehicle_owners to authenticated;
grant select,insert,update on public.vehicles to authenticated;
grant select,insert on public.bookings to authenticated;
grant select on public.booking_status_history,public.payments,public.rental_agreements to authenticated;
grant select,insert on public.customer_documents to authenticated;
grant select,insert on public.reviews to authenticated;
grant select,update on public.notifications to authenticated;
grant select,insert on public.support_tickets to authenticated;
grant select on public.maintenance_records,public.vehicle_inspections,public.insurance_records,public.owner_payouts to authenticated;
