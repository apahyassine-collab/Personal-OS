# PERSONAL OS — Multi-User SaaS Deployment Guide

## 1. Supabase Backend & Database Setup (Free Tier)
1. Create a new project at [supabase.com](https://supabase.com).
2. Open **SQL Editor** in your Supabase Dashboard and run the contents of [`supabase_schema.sql`](supabase_schema.sql) (also mirrored at `supabase/migrations/001_initial_multiuser_schema.sql`).
3. Verify that **Row Level Security (RLS)** is enabled on all 13 tables (`profiles`, `user_settings`, `study_subjects`, `study_lessons`, `study_sessions`, `study_lesson_timers`, `gym_exercises`, `gym_routines`, `gym_workouts`, `journal_entries`, `games_items`, `user_themes`, `custom_themes`).
4. Go to **Project Settings → API** and copy:
   - **Project URL** (`https://<project-ref>.supabase.co`)
   - **anon / public key** (safe for frontend; NEVER use `service_role`)

## 2. Frontend Configuration
1. Open `js/config.js` and replace:
   - `supabaseUrl` with your Supabase Project URL
   - `supabaseAnonKey` with your Supabase public `anon` key
   *(Alternatively, inject `window.__PERSONAL_OS_CONFIG__` at deploy/build time.)*
2. Never commit real `.env` files with private keys to GitHub. Keep `.env.example` as the template.

## 3. Authentication Redirect URLs
In **Supabase Dashboard → Authentication → URL Configuration**:
- Set **Site URL** to your production URL (e.g. `https://your-app.vercel.app`).
- Add **Redirect URLs**:
  - `https://your-app.vercel.app`
  - `https://your-app.vercel.app/?recovery=true`
  - `http://localhost:3000` (if testing locally)

## 4. Deploy to Vercel (Free Tier)
1. Push the `personal-os/` folder to a GitHub repository.
2. Go to [vercel.com](https://vercel.com) → **Add New Project** → import your repository.
3. Set **Root Directory** to `personal-os` (if the repo contains the parent folder).
4. **Framework Preset**: `Other` (static HTML/CSS/JS, no build step required).
5. Click **Deploy**. `vercel.json` automatically configures clean URLs and Service Worker cache headers.

## 5. Multi-User & Security Verification Checklist
- Register **Account A** and **Account B** in two separate browser profiles/incognito windows.
- Confirm Account A's lessons, study timers, notes, gym logs, games, and themes are completely invisible to Account B.
- Test offline mode in DevTools, make an edit, reconnect, and verify sync completes without overwriting newer records.
- Test **Install App** (PWA) on Windows Chrome/Edge, Android Chrome, and iOS Safari (**Add to Home Screen**).
