# Car Renting Management System

A production-oriented vehicle rental marketplace and fleet management platform for Ghana and beyond.

## Technology
- React + TypeScript + Vite + Tailwind CSS
- Supabase Auth, PostgreSQL, Row Level Security and Storage
- Paystack server-side payments (integration requires merchant credentials)
- Vercel-ready frontend

## Project status
The repository is being built in phases. Database migrations, app source, API/Edge Functions, and deployment documentation will be committed here. Third-party integrations are only considered live after credentials and end-to-end verification are supplied.

## Local development

```bash
npm install
npm run dev
```

Copy `.env.example` to `.env.local` and provide the Supabase project URL and publishable key.

## Security
Never place Supabase secret/service-role keys or Paystack secret keys in browser environment variables. See `docs/SECURITY.md`.
