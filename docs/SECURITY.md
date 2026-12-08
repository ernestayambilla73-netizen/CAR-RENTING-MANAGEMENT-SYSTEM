# Security baseline

- Never commit environment files, Supabase service-role keys, or Paystack secret keys.
- Browser code may contain only the Supabase URL and publishable key.
- Enable RLS on every exposed table and use ownership and tenant predicates.
- Never authorize using user-editable metadata. Role assignments belong in protected records and trusted server logic.
- Validate input server-side and rate-limit authentication, booking and payment endpoints.
- Verify Paystack transactions server-side and validate webhook signatures. Enforce idempotency.
- Store identity documents in private buckets with short-lived signed access.
- Audit sensitive administrative, booking and payment transitions.
- Before launch: configure admin MFA, backups, production origins, security review and booking concurrency tests.