# Database model

The initial PostgreSQL migration defines the core marketplace entities: profiles and protected roles; vehicle owners and rental companies; categories, locations, vehicles, images and features; bookings and status history; payments, refunds and owner payouts; maintenance, inspections and insurance; customer documents and rental agreements; reviews, notifications, support tickets and audit logs.

Vehicle prices and payment amounts use integer pesewas (GHS) to avoid floating-point money errors. Vehicle rental intervals are represented with timestamptz values. The exclusion constraint on vehicle_id and [starts_at, ends_at) prevents overlapping confirmed or active rentals even when requests race concurrently.

RLS is enabled for every public table. Public visitors can read approved/available catalogue records. Customer and owner records are scoped to their authenticated identity. Privileged writes such as payment verification, booking confirmation, approval, refunds, payouts and role assignment must be performed by trusted Edge Functions or an administrative backend, not by browser clients.

## Important implementation boundary

The migration is a foundational schema, not a complete booking service. The booking API must recalculate all prices from trusted vehicle rates, validate vehicle status and maintenance windows, create short-lived pending reservations, verify Paystack server-side, and transition to confirmed only after a verified transaction. Expired reservations need a scheduled cleanup task. Owner-side read policies for bookings and administrative policies will be added with the portal API layer and must preserve tenant boundaries.