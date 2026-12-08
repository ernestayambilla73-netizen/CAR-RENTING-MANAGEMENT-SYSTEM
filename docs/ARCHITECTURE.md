# Architecture

## Confirmed business model

Drivewise is a Ghana-first, company-owned vehicle rental operation. The company owns and operates the fleet. Customers use a premium marketplace-style catalogue to discover and reserve company vehicles, but there is no independent-owner onboarding, owner commission, or owner payout workflow in the MVP. Keep the data model extensible for a future third-party marketplace without implementing that unused model now.

## Application architecture

- **Web:** React 19, TypeScript, Vite, Tailwind CSS and React Router. Public discovery, customer account journeys and role-specific operational workspaces share typed domain components.
- **Identity:** Supabase Auth. Profiles are linked to auth users. Protected roles are customer, staff, admin and super_admin; privileged role assignment is server-only.
- **Data:** Supabase PostgreSQL with versioned migrations, relational constraints and Row Level Security. Company settings, branches, staff membership, vehicles, bookings, payments and fleet operations are first-class records.
- **Trusted operations:** Supabase Edge Functions are the preferred first implementation for booking quotes/reservations, Paystack operations, webhooks and privileged administration. This avoids introducing a separately hosted Express service before the MVP needs it. A Node/Express service remains a justified future option if independent API workloads or integrations require it.
- **Files:** Supabase Storage for vehicle images, private customer verification documents, inspection evidence, agreements and receipts. Private documents require scoped policies and short-lived signed access.
- **Payments:** Paystack initialized and verified only by trusted server-side functions. Verify webhook signatures, enforce idempotency and reconcile provider references. GHS is the initial transaction currency.
- **Hosting:** Vercel for the web frontend; Supabase for PostgreSQL, Auth, Storage and trusted Edge Functions.

## Core domain rules

- Every operational vehicle belongs to the company fleet and is assigned to a company branch.
- Staff access is scoped by role and assigned branch; admins and super_admins receive explicitly controlled wider access.
- Public catalogue reads expose only approved, active, available vehicles and safe display fields.
- Booking availability and prices are recalculated on the server. The browser never supplies trusted totals or payment state.
- A database exclusion constraint is the final concurrency guard against overlapping confirmed/active rentals. Pending reservations require expiry and locking rules.
- Money is stored as integer pesewas with an explicit ISO currency code; reporting must not silently mix currencies.
- Fleet maintenance, inspections, insurance, expenses, rental handover/return and audit history are operational records, not optional dashboard decoration.
