# vibe-config-backend

The backend half of a Next.js app: it holds your data, serves it to the app through an API, and
signs people in to the app. It comes with an admin screen where people who do not code manage
content. You do not set it up by hand. The `backend-setup` skill from
[camoa/vibe-config](https://github.com/camoa/vibe-config) creates it, and your AI agent configures
it from there. It runs locally with [DDEV](https://ddev.com) only, for now.

## What runs underneath

The site is [Drupal](https://www.drupal.org), a mature open-source CMS and framework. Everything
this template sets up is Drupal configuration and contributed modules, with no custom code. The
configuration lives as files in `config/sync`, so your agent can read it, change it and commit it
like code.

## Start it

Use the `backend-setup` skill from [camoa/vibe-config](https://github.com/camoa/vibe-config).
Your coding agent clones this template into a new folder and runs `ddev start`. The first start
installs Drupal from the configuration in `config/sync`, so no manual step is needed. Log in as
the administrator with `ddev drush user:login`.

The template ships no `composer.lock`. The first start installs the latest versions that
`composer.json` allows and writes your project's own `composer.lock`. Commit that file: it keeps
your site on the versions it started with until you choose to update.

## What it uses

The versions named here are minimums. A new site gets the latest compatible release of each.

| Piece | What it does for you |
|---|---|
| Drupal core 11.4.15 or later | The site itself: content, accounts, roles and the admin screens. |
| [Simple OAuth](https://www.drupal.org/project/simple_oauth) 6.1.5 or later | Lets people sign in to your app with their account on this site. |
| [Consumers](https://www.drupal.org/project/consumers) | Records your app, `nextjs`, as a client allowed to ask for sign-in. |
| [JSON:API Extras](https://www.drupal.org/project/jsonapi_extras) 3.28.0 or later | Switches off parts of the API that should not be public. |
| [JSON:API Menu Items](https://www.drupal.org/project/jsonapi_menu_items) 1.2.9 or later | Serves a menu's entries to your app at `/jsonapi/menu_items/{menu}`. |
| [JSON:API Resources](https://www.drupal.org/project/jsonapi_resources) 1.10.0 or later | Needed by JSON:API Menu Items to add its endpoint. |
| JSON:API (core module) | Serves the site's content to your app at `/jsonapi`. |
| Node, Taxonomy, File and Image (core modules) | Content items, tags, uploaded files and image sizes. |
| Field UI and Views UI (core modules) | Admin screens to add fields to content and to build lists. |
| Claro (core admin theme) | The look of the admin screens. |
| Minimal install profile, with the configuration in `config/sync` | Creates the Article content type, the Tags vocabulary and a Content editor role. |
| `recipes/main-menu` | Adds the Home link to the main menu. Only the first start applies it. |
| `recipes/oauth-client` | Creates the `nextjs` sign-in client. Every start applies it. |
| Drush 13.8.1 or later | The command-line tool your agent uses to run the site. |
| MariaDB 11.8, DDEV's default database | Stores the site's data. Version 11.7 and later can store the vectors that AI search needs. |

Article is the content type to start from.

## What it sets up

- **Read-only API.** JSON:API at `/jsonapi` answers reads and refuses writes.
- **Sign-in.** The `nextjs` client is public, has no secret, and uses the authorization code flow
  with PKCE. Its redirects are `http://localhost:<port>/api/auth/callback` for ports 3000 to
  3003, so the app can run on whichever of them is free, and it asks for the `authenticated` scope. An access token lasts 300 seconds, a refresh token 14 days. Endpoints:
  `/oauth/authorize`, `/oauth/token` (code and refresh grants) and `/oauth/userinfo`. The app
  reads the signed-in person's name from `/oauth/userinfo`.
- **Visitors see no content.** Without a token, article, term and file lists come back empty,
  and single items answer 403.
- **Accounts.** By default only the administrator creates accounts. The app-access skill can
  open sign-up, with or without the administrator's approval. The sign-up form asks for a user
  name and an email address only.
- **Menus for your app.** The app reads a menu's entries with `GET /jsonapi/menu_items/main` and
  its Bearer token. Visitors without a token can read the menu entries that point to public pages
  or to outside sites, such as Home. They never see entries that point to content.
- **The user list is hidden.** The API's users resource is switched off for everyone.
- **Five more resources switched off.** Drupal shows these without the "access content"
  permission, so they are off for everyone: custom blocks, block placements, menus, date formats
  and OAuth token types.
- **Keys and salt per site.** The first start creates this site's own OAuth signing keys in
  `private/oauth` and its own hash salt in `private/hash_salt.txt`, outside the web root. Neither
  is committed.
- **CORS** for `http://localhost:3000` to `http://localhost:3003`, under DDEV only, for reads (`GET` and `OPTIONS`).

## A site made from v0.1.2 or earlier

v0.1.3 moves the database from MySQL 8.4 to MariaDB 11.8. A new site needs nothing. A site made
from v0.1.2 or earlier stays on MySQL until you move it. Drupal keeps its `mysql` database driver,
which also serves MariaDB. To move the site:

1. `ddev export-db --file=db.sql.gz`, to keep a copy outside DDEV.
2. `ddev utility migrate-database mariadb:11.8`. DDEV exports the database, switches the project
   to MariaDB 11.8 in `.ddev/config.yaml`, then imports the database again.
3. Check the site: `ddev drush status` and `ddev drush config:status`.
4. Commit `.ddev/config.yaml`.

Snapshots taken on MySQL do not restore on MariaDB. If the move fails, `ddev import-db
--file=db.sql.gz` puts the data from step 1 back.

## A site made from v0.1.1

v0.1.2 moves the database from MySQL 8.0 to 8.4. A new site needs nothing. A site you made from
v0.1.1 keeps MySQL 8.0 until you pull this change. Before you pull it, save the database:

1. `ddev export-db --file=db.sql.gz`
2. Delete the DDEV project, keeping the folder. This step is yours: ask the agent, and its
   safe-delete skill gives you the command to run in your own terminal, with `--no-snapshot`.
3. Pull v0.1.2, then `ddev start`.
4. `ddev import-db --file=db.sql.gz`

Snapshots taken on MySQL 8.0 do not restore on 8.4.

## Licence

GPL-2.0-or-later. See [LICENSE](LICENSE).

Started from drupalforge/starter_template (MIT). See [LICENSE-starter-template.md](LICENSE-starter-template.md).
