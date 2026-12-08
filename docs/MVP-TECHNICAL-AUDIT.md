# MVP technical audit — 8 December 2026

## Executive assessment

The repository is a deployable React/Vite/TypeScript frontend foundation, not yet a commercially functional rental system. The current Vercel production deployment is READY at commit `9b48bab0c00d7cc8a8dd7221992580ea5199acd1`. The public site has a mockup-led landing page, slideshow, sample catalogue and Supabase Auth UI. There is no verified live inventory, completed booking service, Paystack processing or operational workspace.

## Confirmed business model

The company owns and operates the vehicles. The customer experience should feel like a premium vehicle marketplace, but the MVP is not a peer-to-peer marketplace. Independent vehicle owners, owner onboarding, commissions and owner payouts are out of scope. The operational model must instead support company settings, branches, internal staff, company fleet, customers, rentals, payments, maintenance, inspections, expenses and reporting.

## Repository inventory

- `src/App.tsx` contains the public landing page, slideshow, client-side sample catalogue, date checks and email/password auth modal. It is a large single component and should be split into route-level pages, reusable components and typed data services.
- `src/styles.css` contains the responsive light/ash and orange design based on the supplied landing-page mockup.
- `src/lib/supabase.ts` creates a browser client only when `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY` exist. It does not expose a service-role key.
- `src/main.tsx` mounts React, BrowserRouter and global styles.
- `supabase/migrations/202612080001_initial_schema.sql` defines profiles, roles, companies, individual vehicle owners, vehicles, bookings, payments, owner payouts, maintenance, inspections, insurance, documents, agreements, reviews, notifications, support and audit logs. RLS is enabled, but the model is owner/marketplace-oriented and does not match the confirmed company-owned fleet model.
- `supabase/migrations/202612080002_server_write_boundaries.sql` restricts browser writes to bookings and financial records, but still contains owner-specific vehicle policies and payout restrictions.
- `vercel.json` provides SPA routing. `.github/workflows/ci.yml` runs typecheck and build.

## What works

- The frontend builds and is deployed to Vercel.
- The landing page, slideshow, responsive styling, sample catalogue and client-side filters exist.
- The app contains Supabase email/password sign-in, registration, session restoration, password reset request and sign-out flows, conditional on real project configuration.
- The schema baseline includes important relational entities and an overlap exclusion constraint for confirmed/active bookings.
- Booking and payment records are not directly writable by browser clients.

## Partial, broken or unverified

- The current four vehicles are hard-coded samples, not company inventory.
- Search does not query PostgreSQL, validate real availability or calculate a trusted quote.
- The UI's "Share a Car" / partner messaging reflects the old third-party owner model and must be replaced by a company-fleet customer proposition or internal staff entry point.
- Auth cannot be verified end-to-end until a dedicated Supabase project is configured. Profile bootstrap, recovery-password update handling, role provisioning and protected routes are incomplete.
- The current SQL includes `vehicle_owners`, `owner_id`, `owner_payouts` and owner-specific RLS. This conflicts with the confirmed company-owned model and must be refactored before applying migrations.
- Branch management, staff memberships, branch-scoped permissions and super_admin/admin separation are not implemented.
- There are no trusted booking quote/create/cancel endpoints, reservation expiry process or payment transitions.
- Paystack initialization, server verification, signed webhook handling, idempotency and reconciliation are absent.
- Storage buckets and policies, vehicle image upload, customer document handling, agreements, handover/return inspections and secure downloads are absent.
- Maintenance exists only as a schema concept; operating expenses, staff workflows, overdue-rental monitoring, revenue/profit reports and audit interfaces are not delivered.
- Automated unit, integration, RLS, concurrency and browser tests are absent.

## Architecture decisions

- Preserve React, TypeScript, Vite, Supabase and Vercel already in the repository.
- Use Supabase Edge Functions for the first trusted API layer (booking, Paystack and privileged operations). This avoids introducing a separately hosted Express service before it is justified. Reassess Node/Express if independent API workloads require it.
- Keep service-role and Paystack secret keys exclusively in server-side secrets.
- Use GHS/pesewas consistently; server-side functions calculate all quotes and totals.
- Implement branch-scoped staff access and explicit admin/super_admin permissions.
- Keep future marketplace extensibility as a boundary, not an MVP feature.

## Required implementation order

1. Refactor the not-yet-applied SQL baseline to company-owned vehicles, branches, staff membership, internal fleet operations and business expenses; remove owner/payout assumptions from the MVP.
2. Add profile bootstrap, secure role provisioning, role helpers and tested RLS.
3. Replace sample inventory with database-backed public catalogue, detail pages, image storage and availability search.
4. Build customer account/booking history and internal staff/admin workspaces.
5. Implement trusted quote, reservation, cancellation, expiry and concurrency-safe booking operations.
6. Integrate Paystack initialize/verify/webhook with idempotency and reconciliation.
7. Add handover/return inspections, maintenance, insurance, expenses, overdue rental tracking, notifications and agreements.
8. Add reporting, automated tests, observability, backup/restore and production runbooks.

## External dependencies and blockers

A dedicated Drivewise Supabase project has not been provisioned or authorized in this workflow. ALPHA AND OMEGA was previously identified as the intended organization, but creating a project requires explicit approval and the applicable cost check. The migrations have not been applied. Live Paystack processing requires merchant credentials stored only as server-side secrets.

## Production truth

Vercel reports the current deployment READY. That confirms frontend deployment only. It does not establish a live database, verified authentication, real vehicle availability, successful bookings or payment readiness.
