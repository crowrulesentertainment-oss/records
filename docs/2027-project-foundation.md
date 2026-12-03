# CrowRules Records 2027 — Project Foundation

## Direction
Full-service independent record label; open artist submissions with selected roster acceptance; all genres; proprietary CrowRules Music listening platform; public website, artist portal and label operations built as one product.

## Current implementation
- Cinematic responsive public homepage and shared design system.
- Public artist discovery, music, about and submissions pages.
- Artist portal foundation/placeholder.
- Static frontend uses HTML, CSS and vanilla JavaScript.
- Submission form is deliberately disabled from network delivery until the secure Supabase Edge Function exists.
- Existing `admin/index.html` is retained unchanged pending a separate security and schema review.

## Supabase integration plan
Use the existing CrowRules Supabase project and preserve its authentication model. Create a dedicated `records` schema for the label catalog and operations. Keep contracts, private submissions, unreleased masters and financial data in restricted tables/storage. Do not expose service-role credentials to the browser.

## Important deployment note
The public GitHub Pages frontend is a presentation layer. Any privileged action, submission intake, private upload authorization, playback authorization or staff operation must be performed through trusted Edge Functions and enforced by RLS/storage policies.

## Next milestones
1. Verify existing Supabase project configuration and shared authentication integration.
2. Apply additive database migrations and test RLS.
3. Implement secure artist submission Edge Function and private demo upload.
4. Build artist/label portal authentication and scoped authorization.
5. Implement release catalog and approval workflow.
6. Implement audio processing, object storage/CDN and playback authorization.
7. Add listener accounts, playlists, follows and listening history.
8. Add distribution, rights and royalty operations only after agreements and provider workflows are defined.
