# Database model

The database is designed for a Ghana-first rental company operating its own fleet.

## Core entities

- **Identity and access:** profiles, protected user roles and branch-scoped staff memberships.
- **Company operations:** company settings and branches/pickup locations.
- **Fleet:** configurable vehicle categories, vehicles, photographs, features, insurance, inspections and maintenance.
- **Commercial operations:** customers, bookings, booking status history, payments, refunds, rental agreements, customer verification documents and reviews.
- **Business operations:** expenses, notifications, support tickets and immutable audit history.

The MVP does not require independent vehicle owners, owner onboarding, marketplace commissions or owner payouts. The schema should retain a clean extension path for a future marketplace, but these workflows are intentionally excluded from the initial release.

## Financial and booking integrity

Vehicle rates and payment amounts use integer pesewas and an explicit currency code (GHS by default) to avoid floating-point errors. Rental intervals use timestamptz. A PostgreSQL exclusion constraint on vehicle_id and [starts_at, ends_at) prevents overlapping confirmed/active bookings even when requests race concurrently.

The booking service must calculate quotes from trusted vehicle rates, validate vehicle status, branch/location, maintenance windows and rental policy, create expiring pending reservations, and confirm only after verified payment. Expired reservations need scheduled cleanup. The browser cannot write booking totals, payment state, refunds or audit events.

## Access boundaries

RLS is required for every exposed table. Public visitors should see only active catalogue categories/locations and approved, available vehicle display data. Customers should see their own profile, documents, bookings, payments and agreements. Staff access must be constrained by assigned branch and role. Admin and super_admin privileges must be provisioned through trusted server-side processes, never user-editable metadata.

## Migration status

The checked-in SQL is a design baseline and has not been applied to a dedicated Drivewise Supabase project. Validate every migration, policy and database function in a non-production project before enabling customer bookings.
