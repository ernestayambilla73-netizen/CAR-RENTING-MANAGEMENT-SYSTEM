# Drivewise Admin Portal

Independent Vite/React administration application. Deploy this directory as its own Vercel project with Root Directory set to `admin` and build command `npm run build`, output directory `dist`.

Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY` in the admin Vercel project. Sign-in uses Supabase Auth. Access is denied unless the authenticated user's UUID exists in `public.admin_users`.

## Database setup
Run `supabase/admin-portal-setup.sql` in the Supabase SQL editor. Create the administrator through Supabase Authentication first, then insert their UUID into `public.admin_users` as described in that SQL file. Never expose a service-role key in this frontend.

The CMS editor uses `public.admin_site_content`. Publishing to the customer website requires the public app to consume this table; the current public app still has hard-coded sample vehicle data, so live website content synchronization is a separate integration step.

Deployment configuration verified for the separate Drivewise admin project.
