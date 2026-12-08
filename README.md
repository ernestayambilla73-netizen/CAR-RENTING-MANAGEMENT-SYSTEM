# Drivewise — Car Renting Management System

A Ghana-first, company-owned vehicle rental and fleet operations platform. Customers discover and reserve vehicles through a premium public catalogue; the company retains ownership and operational control of its fleet.

## Technology

- React 19, TypeScript, Vite, Tailwind CSS and React Router
- Supabase Auth, PostgreSQL, Row Level Security, Storage and Edge Functions
- Paystack for server-verified Ghanaian card and Mobile Money payments
- Vercel frontend deployment

## Business model

The MVP supports the company's own vehicles and branches. It does not implement independent-owner onboarding, owner commissions or owner payouts. The architecture can be extended to a third-party marketplace later without making that unused model part of the initial release.

## Local development

```bash
npm install
npm run dev
npm run typecheck
npm run build
```

Copy `.env.example` to `.env.local` and configure the Supabase project URL and publishable key.

## Security

Never place Supabase secret/service-role keys or Paystack secret keys in browser environment variables. See `docs/SECURITY.md`.

## Delivery status

The current production site is a frontend foundation, not yet a complete commercial rental system. The sample vehicle cards are not live inventory and cannot be booked. Database migrations, live authentication, booking operations, Paystack, fleet workflows and admin workspaces require implementation and verification before commercial launch. See `docs/IMPLEMENTATION-STATUS.md` and `docs/MVP-TECHNICAL-AUDIT.md`.
