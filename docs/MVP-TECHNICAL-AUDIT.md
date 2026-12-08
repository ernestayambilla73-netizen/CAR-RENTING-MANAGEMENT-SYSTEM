# MVP technical audit — 8 December 2026

## Executive assessment

The repository is a working Vite/React/TypeScript frontend foundation with a polished public landing-page preview and an initial PostgreSQL/Supabase schema. The current Vercel production deployment for commit `f8778383b8536da7dd9ee5b42b6669df821d854c` is READY. The repository is not yet a functional rental marketplace MVP: the public catalogue uses hard-coded sample vehicles, there is no connected Supabase project confirmed for this application, no server-side booking/payment functions, and no customer, owner or administrator workspaces.

## What is present

- React 19, TypeScript, Vite and React Router dependencies; BrowserRouter is mounted.
- Responsive Drivewise landing page, rotating sample vehicle hero, Cars/Vans toggle, sample catalogue, basic text/location filtering and date input validation.
- Email/password sign-in and registration calls using Supabase Auth when the two Vite public environment variables are configured.
- Initial relational schema for profiles, roles, companies, owners, categories, locations, vehicles, images, bookings, booking history, payments, refunds, payouts, maintenance, inspections, insurance, customer documents, agreements, reviews, notifications, support and audit logs.
- RLS enabled across the initial public schema, and a second migration revoking direct browser writes to financial/booking records and restricting owner vehicle edits.
- Vercel SPA rewrite, CI workflow for typecheck/build, environment example and architecture/security documentation.

## Confirmed working versus unverified

### Confirmed by repository/deployment evidence
- The production deployment is READY and Vercel reports success for the current production commit.
- The app source and Supabase client compile in the deployed frontend.
- The landing-page and modal UI exist in source.

### Not verified / not implemented
- The Supabase migrations have not been applied to a project for this app; no live database connection or seeded inventory has been verified.
- Authentication cannot be proven live until Supabase URL/key and Auth settings are configured. There is no password-reset or logout flow in the current UI.
- Registration does not yet create a profile row through a database trigger.
- There are no protected customer/owner/admin routes or dashboards.
- Vehicle cards are static preview data; no vehicle details route, owner listing form, image upload or approval interface exists.
- Search only filters the small in-memory sample list. It does not query live availability and does not use selected dates or drop-off location to determine bookability.
- There is no booking creation endpoint, server-side price calculation, reservation expiry process or booking status workflow.
- The overlap exclusion constraint only covers confirmed/active bookings; pending reservations require expiry/locking strategy before they can safely reserve inventory.
- Paystack initialization, verification, signed webhook handling, idempotency and refunds are not implemented.
- Storage buckets/policies, notifications, email/SMS, rental agreements, staff management, audit viewer and reports are not implemented.
- No automated application tests are present; the CI workflow currently performs typecheck and build only.

## Critical architecture and security findings

1. **Role model is incomplete.** The database enum has customer, owner, company_admin, staff and platform_admin. The requested super-administrator and ordinary administrator distinction is not modelled, and no protected server-side role provisioning workflow exists.
2. **Administrative access policies are absent.** RLS policies are largely customer/owner scoped; there are no explicit platform-admin/staff policies or a tested admin API boundary. A service-role key must never be placed in the browser.
3. **Booking writes are intentionally closed.** The hardening migration revokes direct client writes to bookings/payments, but no trusted Edge Function/API currently replaces them. Therefore a customer cannot complete a reservation.
4. **Owner onboarding is incomplete.** A user can create their own owner record with pending verification, but there is no owner/company approval process, tenant model for staff membership, or company-scoped authorization.
5. **Vehicle image security is unfinished.** Schema stores paths, but no Storage bucket, MIME/size validation, ownership policy or signed access is defined.
6. **Data integrity needs further work.** Add server-side booking state transitions, price recomputation, expiry handling, audit writes and maintenance/insurance date checks. The browser must not supply trusted totals or payment state.
7. **Operational hardening is incomplete.** No rate-limited server endpoints, webhook idempotency table, automated backup/restore test, monitoring or end-to-end tests are present.

## Recommended MVP architecture

- **Web:** React + TypeScript + Vite, with route-level public/customer/owner/admin layouts and shared typed API/data services.
- **Identity:** Supabase Auth; profile creation trigger; protected role assignments; server-verified role claims; explicit super_admin, admin, staff, owner and customer permissions.
- **Data:** Supabase PostgreSQL with migrations, RLS and tenant-aware company membership. Public discovery exposes only approved/available listing fields.
- **Trusted operations:** Supabase Edge Functions (or a server API) for owner approval, listing moderation, booking quote/create/cancel, reservation expiry, Paystack initialize/verify/webhook, refunds and audit events. Never expose service-role or Paystack secret keys to Vite.
- **Files:** private document bucket; public/controlled vehicle image delivery; path ownership and content validation.
- **Payments:** Paystack transaction initialization and server verification; signed webhook validation; unique provider reference and idempotency constraints; pesewas as integer amounts.
- **Quality:** unit/integration tests for authorization, pricing, booking overlap, payment webhook replay, plus browser smoke tests for core journeys.

## Prioritized implementation sequence

1. Provision/confirm a dedicated Supabase project for this app; apply and validate migrations in a non-production environment.
2. Correct and complete identity, role and tenant policies; add profile bootstrap and secure admin provisioning.
3. Replace hard-coded catalogue with live approved inventory, vehicle details, listing submission, moderation and secure image upload.
4. Implement customer and owner routes/dashboards using real database data.
5. Implement server-side booking quote/create/cancel with transaction-safe availability, expiry and status history.
6. Add Paystack Edge Functions and webhook verification/idempotency.
7. Build admin workspace for approvals, users, vehicles, bookings, payments, staff and audit/reporting.
8. Add test coverage, observability, production configuration and launch checklist.

## Files/modules requiring work

- `src/App.tsx`: split monolithic page into route-level pages and components; remove hard-coded inventory as production data.
- `src/lib/*`: typed Supabase data access, auth/session context, role guards, validation and API clients.
- `src/pages/*`, `src/components/*`, `src/layouts/*`: public vehicle details, customer, owner and admin experiences.
- `supabase/migrations/*`: role/tenant/profile improvements, RLS corrections, storage policies, booking and webhook idempotency structures.
- `supabase/functions/*`: booking, payment, moderation and admin operations.
- `tests/*`: RLS, role boundaries, booking concurrency, pricing and Paystack webhook tests.
- `docs/*`: operational runbooks, deployment configuration and verified feature status.

## External dependency / blocker

A dedicated Supabase project has not yet been created for this rental system. The connected organization previously discovered is **ALPHA AND OMEGA**, but project creation has not been authorized/confirmed in this conversation. Until that is provisioned and its public URL/publishable key are configured in Vercel, live database-backed authentication and inventory cannot be verified. Paystack secret credentials will also be required for live payments; they belong only in server-side function secrets.
