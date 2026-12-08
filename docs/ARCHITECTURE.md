# Architecture

- Web: React, TypeScript, Vite and Tailwind. Public catalogue, vehicle search, customer accounts and role-specific dashboards.
- Identity: Supabase Auth. Roles are stored in protected database records, never trusted from user-editable metadata.
- Data: PostgreSQL with Row Level Security, transactional booking functions and audit history.
- Files: Supabase Storage with private buckets and owner-scoped policies.
- Payments: Paystack initialized and verified only by trusted server-side Edge Functions. Webhooks are signature-checked and idempotent.
- Hosting: Vercel for the web client; Supabase Edge Functions for trusted API operations.

Booking availability is checked inside a database transaction. A PostgreSQL exclusion constraint on vehicle and active rental time range is the final concurrency guard. Client-side checks are advisory only. Reservations expire and become confirmed only after verified payment.

Roles: customer, owner, company_admin, staff, platform_admin. Owner and company access is tenant-scoped. Money is stored as integer pesewas with an explicit currency code; totals are always calculated server-side.