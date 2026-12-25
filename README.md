# AFTERHOURS — Full platform foundation

A responsive, cinematic web app foundation for the public AFTERHOURS experience.

## Included in this build
- Responsive home, Discover, Night Wall and Journal views.
- Six authored locations with unique story fragments and lore.
- Reveal flow that immediately saves a fragment to the Journal; a visible save state confirms it.
- Daily riddle interaction.
- Local guest journal and local wall with replies/reactions.
- Ambient synthesized sound toggle.
- Optional Supabase email/password auth integration.
- Supabase SQL schema for profiles, locations, discoveries, wall posts, replies, reactions and riddle records, with initial location content and row-level security policies.

## Run locally
1. Install Node.js 20 or newer.
2. In this folder run `npm install`.
3. Run `npm run dev` and open the local URL Vite prints.
4. Run `npm run build` to create the production bundle in `dist/`.

## Connect cloud accounts and worldwide community
1. Create a Supabase project.
2. In Supabase SQL Editor, run `supabase/schema.sql`.
3. Copy `.env.example` to `.env` and set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` from Supabase Project Settings → API.
4. Restart Vite. Email/password sign-up and sign-in will then use Supabase Auth.
5. Deploy the Vite app to a static host (for example Vercel or Netlify) and set the same environment variables in its project settings.

## Important implementation boundary
This package is a working front-end foundation and database schema, not a deployed production service. Without Supabase credentials, it runs in local preview mode: guest discoveries, names, messages, reactions and replies are stored only in the current browser. The cloud sign-in UI activates once credentials are supplied. The worldwide wall, cross-device discovery sync, guest cloud posting, server-side moderation/rate limiting, account recovery, admin tools, security review and deployment must be connected and tested before public launch. Do not expose a Supabase service-role key in the browser; only use the anon/public key.

## Next production milestones
- Add secure server/edge functions for guest posting, rate limits, abuse reporting and moderation.
- Sync signed-in discoveries and profile data to Supabase.
- Load and publish wall posts and replies from the database with realtime updates.
- Add email verification, password reset and account deletion flows.
- Add admin moderation console, report queues and community rules.
- Add automated tests, accessibility review, privacy policy and terms.
