-- Prevent browser clients from manufacturing or editing financial reservations.
revoke insert, update, delete on public.bookings from anon, authenticated;
revoke insert, update, delete on public.payments from anon, authenticated;
revoke insert, update, delete on public.refunds from anon, authenticated;
revoke insert, update, delete on public.owner_payouts from anon, authenticated;
revoke insert, update, delete on public.booking_status_history from anon, authenticated;
revoke insert, update, delete on public.audit_logs from anon, authenticated;
-- Booking writes and payment state transitions are reserved for trusted server-side functions.

-- Owners may edit listing details, but cannot approve, activate, retire or reassign a vehicle.
drop policy if exists "vehicles owner create" on public.vehicles;
create policy "vehicles owner create pending" on public.vehicles
 for insert to authenticated
 with check (
   status='pending_approval'
   and exists(select 1 from public.vehicle_owners o where o.id=owner_id and o.user_id=(select auth.uid()))
 );
revoke insert on public.vehicles from anon,authenticated;
grant insert (owner_id,category_id,location_id,make,model,model_year,registration_number,description,transmission,fuel_type,seats,doors,air_conditioning,daily_rate_pesewas,hourly_rate_pesewas,weekly_rate_pesewas,monthly_rate_pesewas,security_deposit_pesewas,currency,mileage_km)
 on public.vehicles to authenticated;
revoke update on public.vehicles from authenticated;
grant update (category_id,location_id,make,model,model_year,description,transmission,fuel_type,seats,doors,air_conditioning,daily_rate_pesewas,hourly_rate_pesewas,weekly_rate_pesewas,monthly_rate_pesewas,security_deposit_pesewas,currency,mileage_km)
 on public.vehicles to authenticated;

-- Only trusted server-side services may create user role assignments.
revoke insert, update, delete on public.user_roles from anon,authenticated;
-- Do not expose sensitive operational records through the public Data API.
revoke all on public.refunds,public.audit_logs,public.insurance_records,public.vehicle_inspections from anon;
