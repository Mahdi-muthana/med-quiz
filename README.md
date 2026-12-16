# MED QUIZ — starter project

A bilingual (English/Arabic) medical MCQ learning site starter. It includes subject folders, lecture lists, five-option MCQs, practice feedback, exam results, attempt history, and a Supabase schema for shared accounts and saved progress.

## Run locally

1. Install Node.js 18+.
2. In this folder run `npm install`.
3. Copy `.env.example` to `.env` and add your Supabase project URL and anon/public key.
4. Run `npm run dev` and open the local URL printed by Vite.

Without Supabase credentials, the app opens in demo preview with sample Histology questions. Demo changes are held in memory and are not shared or permanently saved.

## Enable shared accounts and persistence

1. Create a Supabase project.
2. Open its SQL Editor and run `supabase-schema.sql`.
3. Add the project URL and anon/public key to `.env`.
4. Create your own account in the app.
5. In Supabase SQL Editor, promote your account to admin using the commented query at the bottom of `supabase-schema.sql` and your auth user UUID.
6. Deploy the Vite app to a static host such as Vercel and set the same environment variables in its project settings.

The browser must only receive the Supabase anon/public key. Never put a Supabase service-role key or an AI provider secret in frontend code.

## Important current scope

- The PDF button is a UI placeholder. Secure PDF storage, text extraction, AI-generated question drafts, and instructor review/publishing need a server-side function and an AI API key; this is intentionally not exposed in the browser.
- The current starter shows correct answers in the client payload. Before using it for high-stakes or secure exams, move answer checking to a trusted server function so students cannot inspect answer keys.
- Instructor/admin role assignment is manual by design. Do not let users choose their own role at sign-up.
- The initial demo subject content is sample content only; replace it with your lecture material.
