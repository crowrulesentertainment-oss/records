# CrowRules Records

Official music division of CrowRules Entertainment.

**2027 project:** full-service independent label, open submissions with selected artists, all genres, proprietary CrowRules Music platform.

## Current branch
`records-2027`

## Current foundation
- Cinematic responsive public website.
- Artist discovery and music landing pages.
- Artist submission introduction form (disabled until secure endpoint deployment).
- Artist portal foundation.
- Shared CSS and JavaScript.
- Initial additive Supabase migration in `supabase/migrations`.

## Development
This is a static HTML/CSS/vanilla JavaScript frontend. Preview with any static web server from the repository root. Do not open protected portal/admin pages as a substitute for implementing authentication and authorization.

## Security
Never put Supabase service-role keys or secret keys in frontend files. Do not publicly expose unreleased masters, contracts, private submissions or royalty information. Apply and test migrations in a non-production environment before production.

See [project foundation](docs/2027-project-foundation.md).
