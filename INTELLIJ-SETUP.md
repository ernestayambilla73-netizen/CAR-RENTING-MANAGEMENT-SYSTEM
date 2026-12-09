# Drivewise — IntelliJ IDEA Setup

This repository is a React 19 + TypeScript + Vite web application. It is not a Java/Spring project, so run it with Node.js and npm from IntelliJ IDEA's terminal or its npm run configuration.

## Requirements

- IntelliJ IDEA with JavaScript/TypeScript and Node.js support (or WebStorm)
- Node.js 20 LTS or newer (npm is included)
- Internet connection for the first dependency installation

## Open the project

1. Download and extract the complete repository ZIP.
2. In IntelliJ IDEA, choose **File → Open**.
3. Select the extracted `CAR-RENTING-MANAGEMENT-SYSTEM` folder — the folder containing `package.json`.
4. If prompted, trust the project and allow IntelliJ to configure Node.js.

## Run from IntelliJ

Open **View → Tool Windows → Terminal**, then run:

```bash
npm install
npm run dev
```

Open the local address printed by Vite (normally http://localhost:5173).

## Windows one-click launch

Double-click `run-intellij.bat` in the project root. It checks for Node.js, installs dependencies if needed, and starts the Vite development server. Keep its terminal window open while using the app.

## Verify a production build

```bash
npm run typecheck
npm run build
npm run preview
```

## Supabase configuration

Copy `.env.example` to `.env.local` in the project root and fill in the public client values:

```env
VITE_SUPABASE_URL=your_supabase_project_url
VITE_SUPABASE_PUBLISHABLE_KEY=your_supabase_publishable_key
```

Restart the dev server after changing environment variables. Never put a Supabase service-role key or Paystack secret in a `VITE_*` variable or in browser code. Keep server-only secrets in Supabase Edge Function secrets.

## Important

- Do not open only the `src` folder; open the repository root.
- Do not run `java`, `mvn`, or `gradle` for this project. It is a JavaScript/TypeScript application.
- The web app runs locally in a browser; IntelliJ is the editor and development environment.
