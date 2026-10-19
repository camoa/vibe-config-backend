# Vibe config Drupal backend

A Drupal site that serves as the backend of a Next.js app: it holds the data, and people sign in
to the app with their Drupal account. It runs locally with [DDEV](https://ddev.com) only, for now.

## Start it

Use the `backend-setup` skill from [camoa/vibe-config-drupal](https://github.com/camoa/vibe-config-drupal).
Your coding agent clones this template into a new folder and runs `ddev start`. The first start
installs Drupal from the configuration in `config/sync`, so no manual step is needed. Log in as
the administrator with `ddev drush user:login`.

## What it sets up

- **Read-only JSON:API** at `/jsonapi`. Writes through the API are refused. Article is the
  content type to start from.
- **OAuth login** with [Simple OAuth](https://www.drupal.org/project/simple_oauth). A public
  client, `nextjs`, uses the authorization code flow with PKCE and has no secret. Its redirect
  is `http://localhost:3000/api/auth/callback`, and it asks for the `authenticated` scope.
  Endpoints: `/oauth/authorize`, `/oauth/token` (code and refresh grants) and `/oauth/userinfo`.
  The signing keys are created on the first start in `private/oauth`, outside the web root, and
  are never committed.
- **Closed to anonymous visitors.** Without a token, article, term and file lists come back
  empty, and single items answer 403. Resources that Drupal shows without the "access content"
  permission are switched off for everyone: users, custom blocks, block placements, menus, date
  formats and OAuth token types. The app reads the signed-in person's name from `/oauth/userinfo`.
- **CORS** for `http://localhost:3000`, under DDEV only.

## Licence

GPL-2.0-or-later. See [LICENSE](LICENSE).

Started from drupalforge/starter_template (MIT). See [LICENSE-starter-template.md](LICENSE-starter-template.md).
