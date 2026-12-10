# FlorIA

FlorIA helps flower growers plan and track yield. Each grower is a private team of owners and field staff. Owners lay out farms, greenhouses and beds, plant varieties in beds, and forecast stems per crop by week (P10/P50/P90). Field staff record harvests (stems cut by grade) and upload photo scans of a crop. Scans start as "Waiting for analysis"; a computer vision model, connected later, fills in stems ready to cut and counts by bloom stage. FlorIA admins create growers and their owners; each person belongs to one grower, and owners add their own field staff from the Account page. Forecast-vs-actual views per crop and rollups per variety across beds, an English/Spanish toggle, and the vision integration are written on top of the generated pages; see `.firstdraft/design/implementation-notes.md`.

## Setup and run

Use the Ruby and Node versions in [`.ruby-version`](.ruby-version) and [`.node-version`](.node-version),
and PostgreSQL 18 (the schema uses `uuidv7()`). The [Dev Container](.devcontainer/devcontainer.json) supplies these
and a browser for system specs. Open the repository in that container, or install the toolchain locally, then run:

```sh
bin/setup --skip-server
npm run build
npm run build:css
bundle exec rspec
bin/dev
```

Setup installs Ruby and JavaScript dependencies and prepares the database. Without `--skip-server`, it also
starts `bin/dev`. Build the assets and run the specs before the first preview; [Checks](#checks) covers both.
The development process runs Rails and the JavaScript/CSS watchers; open
[localhost:3000](http://localhost:3000), or the forwarded application port in a Codespace.

### Languages

Every page is available in English and Spanish. The EN | ES toggle in the header saves a signed-in person's
choice on their account (`users.language`) and a visitor's in the session. Add each new string to both
`config/locales/*.en.yml` and `*.es.yml`; `spec/i18n_spec.rb` checks that every English key has a Spanish one.
The draft privacy and terms pages are English only for now.

### Local configuration

Uploads need `CLOUDINARY_URL` (see [Uploaded files](#uploaded-files)); nothing else requires a `.env` file. For
overrides, copy [`.env.example`](.env.example) to a gitignored
`.env` or `.env.development.local`. Dotenv loads local overrides before shared files; existing process environment
values win, and tests ignore `.env.local`. Never commit secrets.

`bin/lint-env` checks env-file key names without printing values. Missing optional files are fine; unknown keys
make a direct invocation fail, while setup warns and continues. Explicit paths must exist. This checks names,
not credentials or service connectivity; features validate their configuration when used.

### Uploaded files

Image and attachment uploads use Active Storage with Cloudinary in development and production; tests store them on
local disk. Create a Cloudinary account and open **Settings → API Keys**. The API environment variable there is a
template: keep the part that starts with `cloudinary://`, and replace `<your_api_key>` and `<your_api_secret>` with
the API Key and API Secret from the same page. Click the eye icon next to the API Secret to show it before you copy
it; Cloudinary may email you a code first. Add the result to `.env.development.local` as `CLOUDINARY_URL`. Without
it, the first upload raises a `KeyError` naming `CLOUDINARY_URL`.
Development samples attach placeholder files on local disk to `ScanPhoto#image`, so setup
works without it.
Uploads are Cloudinary "authenticated" assets, and Active Storage redirects to download links that expire.
A file follows the Policies of the pages that show it: `ActiveStorage::Authorization` asks its record's `show_files?`
rule before Active Storage serves it.
`uploaded_image_tag` in `ApplicationHelper` requests each size as an Active Storage variant, which Cloudinary resizes as
it delivers; images on local disk keep their stored size.
[DEPLOY.md](DEPLOY.md#uploaded-files) covers production.

### Mail

Production sends mail through Resend's HTTP API; development and test keep Action Mailer's defaults, and tests
collect messages in `ActionMailer::Base.deliveries`. `ApplicationMailer` sends from `MAIL_FROM`. Until it is set,
mail comes from Resend's test sender, which delivers only to the address that owns the Resend account. Production needs `RESEND_API_KEY`; without it, the first message
raises a `KeyError` naming it. Send mail inside the request with `deliver_now`: production's in-process job queue loses a
`deliver_later` message on restart, deploy, or sleep. [DEPLOY.md](DEPLOY.md#mail-through-resend) covers the key,
the sending domain, and Resend's quotas.

### Development samples

Setup loads the disposable records in [`db/seeds/development.rb`](db/seeds/development.rb) when it initializes
the development database. To load them into an already prepared development database, run:

```sh
RAILS_ENV=development bin/rails db:seed
```

Keep these samples in the development seed file; ordinary production seeding does not load them.
Ordinary samples match their generated attribute values. If you edit those values, rerunning seeds can recreate
the original sample instead of updating your edited record.

After setup and starting the app, open `/login` on your private development preview and use an initial demo login:

- Email: `sam@example.com`; initial password: `floria demo pass`.

- Email: `maya@example.com`; initial password: `floria demo pass`.

- Email: `leo@example.com`; initial password: `floria demo pass`.

- Email: `priya@example.com`; initial password: `floria demo pass`.

These deliberately public credentials are for disposable local development Accounts only. Never reuse a real
password. Demo Accounts match by email; reseeding reapplies their mutable sample values. Seeding preserves an
existing password, so after changing it, sign in with your chosen password instead of the initial value above.
Demo Accounts are created only in development; they are not production credentials.

### Accounts

People cannot sign themselves up: the application has no sign-up page, so you create each Account. rodauth-model
gives `User` a `password=` writer that stores the password hash Rodauth checks at sign-in.
In development, setup already creates the demo Accounts above. Add others to
[`db/seeds/development.rb`](db/seeds/development.rb), then run `bin/rails db:seed`:

```ruby
User.find_or_create_by!(email: "you@example.com") do |account|
  account.password = "a passphrase of at least 8 characters"
  account.name = "name"
end
```

Render Free has no Shell, so in production run the same Ruby from your computer against the production database. Use
the Neon direct connection string from [First deploy](DEPLOY.md#first-deploy) as `DATABASE_URL`.
`SECRET_KEY_BASE_DUMMY=1` lets the production environment boot without the deployed secret, which these commands do
not use:

```sh
DATABASE_URL="<Neon direct connection string>" RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 bin/rails runner \
  'User.create!(email: "person@example.com", password: "a temporary passphrase of 8+ characters", name: "name")'
```

Give each person a temporary password and ask them to change it from their Account page. These commands were run
against a local database, not against a deployed application.

### Development container and Codespaces

PostgreSQL data persists across container recreation in the named volume mounted at `/var/lib/postgresql`.
Keep that PostgreSQL 18 volume root; the older `/var/lib/postgresql/data` mount is incompatible. Compose waits for
Selenium's health check before starting Rails. Run system specs serially with the configured fixed Capybara
server port.

Keep a Codespaces development port private: development includes detailed errors and web-console.
Rails admits the exact forwarded host built from the Codespace name, `PORT`, and the forwarding domain; it does not
admit sibling Codespaces. Set `PORT` when changing the application port; `rails server -p` alone does not change
that host rule. Codespaces development disables the additional CSRF Origin-header check while retaining
form-authenticity-token verification. Other development environments and production retain Rails' default Origin
validation. Action Cable's localhost-only development origins are separate: add the exact Codespaces origin if
you need to preview broadcasts there. These settings do not establish production domain policy.

The container's SSH service accepts public-key authentication for `vscode`; root/password logins and non-loopback
remote forwards are disabled. Port 2222 is not forwarded by this configuration.

Before resetting an existing volume, back up data that matters. For disposable data only, find this checkout's
exact project with `docker compose ls --all`, then run from the repository root:

```sh
docker compose --project-name PROJECT_NAME --file .devcontainer/compose.yaml down --volumes
```

Replace `PROJECT_NAME` with that exact name. This removes its containers and declared volumes; the next start
initializes a fresh database. Do not prune unrelated Docker volumes.

## Checks

After setup, build assets before running specs in a fresh checkout:

```sh
npm run build
npm run build:css
bundle exec rspec
```

Run `bundle exec rspec spec/system` for browser specs, or pass a specific spec path for a focused check. Local
system specs need Chrome; the Dev Container uses its healthy Selenium service. System visits and clicks include
accessibility checks. Native browser simulation stays upstream in Core; configure a driver when adding an
application-specific native browser scenario. Simulated user-agent checks do not establish actual device behavior.

```sh
bundle exec standardrb
bundle exec erb_lint --lint-all
npm run check
bin/ci
```

`bin/ci` builds assets and runs application tests, lint, and audits with working edits. `config/ci.rb` sorts its
steps into four groups, run in order: `setup`; `checks`, the audits, linters, `active_record_doctor`, and asset
builds; `specs`, RSpec without system specs plus a seed replant; and `system`. `bin/ci checks` runs one group, and
`bundle exec rspec --only-failures` reruns only the examples that failed last. GitHub Actions runs each group as its
own step, then runs `git diff --exit-code`, even when a group failed, to detect tracked changes produced by setup and
verification in a clean checkout.
Before changes that affect production delivery, also run `bin/production-smoke`. It requires Docker, builds the
application's image, runs its normal entrypoint with a fresh PostgreSQL database, checks applied migrations and `/up`
and `/ready`, and requires a non-root runtime user. It follows the application's declared configuration and requests
no other path. By default it builds its own image and removes it afterwards; with `PRODUCTION_SMOKE_IMAGE` set, it
tests that image instead and keeps it. In GitHub Actions, the `production-smoke` job builds the image first, with a
layer cache that only pushes to `main` write, so a pull request reads the cache and never writes it. The job then
hands that image to the script through `PRODUCTION_SMOKE_IMAGE`. Cover your application's jobs and channels in its own
tests. Core's package, security-header, and synthetic adapter and concurrency checks run upstream. After changing
development-container configuration or dependencies, rebuild it and run setup and tests inside it. Application CI does
not automatically test that environment on every pull request; add dedicated coverage if needed. These local checks do
not prove a hosted deployment or a fresh Codespace attachment.

The shared dotenv parser, synthetic setup failure cases, and Codespaces host/CSRF configuration are qualified
upstream in Core. Application CI runs its actual setup; add focused tests when application-specific script or
development-configuration changes warrant them.

Synthetic UI fixtures and accessibility-retry message checks also stay upstream. View specs cover flash and
forbidden-page rendering; actual application journeys should cover visible feedback and interaction behavior.

Use minimal FactoryBot factories in `spec/factories`, with scenario values and relationships visible in the spec.
Use `build` when persistence is unnecessary; keep request payloads and authentication setup explicit. WebMock
blocks external HTTP in specs. Bullet catches exercised association N+1 paths; use `n_plus_one_control` query-growth
specs for important collections and explicit-query loops. Set up fixtures before measurement. For a direct model
example, use `Bullet.profile` around the behavior; request/system collection is automatic. Unused-preload and
counter-cache advice remains advisory in development.

When changing relationships or deletion rules, check which related records are deleted, retained, or detached.
Use concrete model or workflow examples; the starting specs do not cover future tables automatically.

### Background job transactions

`ApplicationJob` deliberately defers enqueueing until the surrounding Active Record transaction commits and
discards work when it rolls back. This keeps workers from racing uncommitted records or receiving work for
rolled-back changes. Its two transaction specs protect the application's choice; Rails tests the mechanism.
Change the specs alongside an intentional change to that policy.

The production queue runs jobs in-process on threads, so without after-commit enqueueing a job could start before
its records are visible. Explicit after-commit enqueueing keeps the selected timing independent of the queue
backend. A queue failure or restart after commit cannot roll back the committed application transaction; this is
not atomic delivery, and a queued job is lost when the web service restarts, deploys, or sleeps. Move to a durable
queue before relying on a job; [DEPLOY.md](DEPLOY.md#health-sleeping-and-background-work) describes the tradeoff. See
[Rails transaction guidance](https://guides.rubyonrails.org/active_job_basics.html#transactional-integrity-on-jobs).

## Continue development

Every file is ordinary application source. Extend or replace it directly with Rails and established libraries.
Read [UI.md](UI.md) for component and interaction conventions and its [Assets guide](UI.md#assets) for the build
pipeline and adding a previously unused picker. Read [AGENTS.md](AGENTS.md) for agent guidance and
[DEPLOY.md](DEPLOY.md) for deployment, email, domain policy, and the policy drafts to complete before launch.
Retain the [MIT notice](licenses/first-draft-MIT.txt) for the starter code and the required third-party notices
under [licenses](licenses).

Rails model/scaffold generators use RSpec and FactoryBot. Complete their pending request examples and meaningful
factory relationships when adding behavior; generated empty attributes are not an application scenario.

Application table generators default to UUID primary/reference keys and PostgreSQL 18's `uuidv7()` primary-key
default. An explicit `--primary-key-type=bigint` keeps Rails' bigint output, including references; choose each
reference type to match its target when mixing key types. Existing tables retain their types/defaults. Framework
migrations have their own templates: Active Storage, Action Text, and Action Mailbox may use the generator key type
but retain `gen_random_uuid()` for UUID defaults. Check unrun framework migrations when changing this setting.

If retained, `.firstdraft/submitted-foundation-plan.json` and `.firstdraft/gaps.json` record the compiled Plan and its
reviewed support gaps, and `.firstdraft/design/implementation-notes.md` may contain product decisions and open
questions. Read them before feature work. The Plan and gaps are never updated; where the code disagrees with them,
the code wins. The `.firstdraft/` directory is removable context; setup, runtime, preview, and tests do not require
it. Inspect the actual application before claiming a feature is complete or choosing a second implementation.
Every gap in `.firstdraft/gaps.json` has been written; `scan.stage_counts` is checked by
`Scan#stage_counts_are_counts_per_stage`.

## Test coverage to complete

The following behaviors do not yet have runnable tests. Each entry describes the missing setup or implementation
work and the next step.

- **Bed crops: create persists the submitted values** (`spec/requests/beds/crops_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Bed crops: create prevents another account from accessing protected records** (`spec/requests/beds/crops_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Bed crops: create rejects a missing variety without persisting changes** (`spec/requests/beds/crops_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Bed crops: index lists accessible records** (`spec/requests/beds/crops_spec.rb`): crop.read_with_bed needs explicit setup for a Crop on the Bed page. Create a Bed that this account may read, with a Crop that crop.read_with_bed admits for this account, then check that the collection page and the Bed page list it.

- **Bed crops: new accepts a permitted new-record request** (`spec/requests/beds/crops_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Bed crops: new prevents another account from accessing protected records** (`spec/requests/beds/crops_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Bed crops: new_variety_options ignores a NUL byte in the search** (`spec/requests/beds/crops_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Bed crops: new_variety_options lists at most 20 varieties** (`spec/requests/beds/crops_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Bed crops: new_variety_options lists the varieties whose name contains the search, ignoring case** (`spec/requests/beds/crops_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Bed crops: new_variety_options matches % and _ in the search literally** (`spec/requests/beds/crops_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Bed crops: new_variety_options never lists another account's varieties** (`spec/requests/beds/crops_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Bed crops: new_variety_options refuses another account's parent** (`spec/requests/beds/crops_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Bed: update redirects to a page that loads** (`spec/requests/beds_spec.rb`): update redirects to the Bed show page, which checks bed.read_with_greenhouse while the update checks bed.managed_with_greenhouse, so this example's account may not be able to read it. Return the write to a page that every account it admits may read, then follow the redirect in this example and expect the page to load. An account that the update admits and bed.read_with_greenhouse denies lands on a page that does not load, so an example account that both Policies admit would hide that.

- **Crop forecasts: create persists the submitted values** (`spec/requests/crops/forecasts_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Crop forecasts: create prevents another account from accessing protected records** (`spec/requests/crops/forecasts_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Crop forecasts: create rejects a missing target_week without persisting changes** (`spec/requests/crops/forecasts_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Crop forecasts: index lists accessible records** (`spec/requests/crops/forecasts_spec.rb`): forecast.read_with_crop needs explicit setup for a Forecast on the Crop page. Create a Crop that this account may read, with a Forecast that forecast.read_with_crop admits for this account, then check that the collection page and the Crop page list it.

- **Crop forecasts: new accepts a permitted new-record request** (`spec/requests/crops/forecasts_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Crop forecasts: new prevents another account from accessing protected records** (`spec/requests/crops/forecasts_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Crop harvests: index lists accessible records** (`spec/requests/crops/harvests_spec.rb`): harvest.read_with_crop needs explicit setup for a Harvest on the Crop page. Create a Crop that this account may read, with a Harvest that harvest.read_with_crop admits for this account, then check that the collection page and the Crop page list it.

- **Crop scans: index lists accessible records** (`spec/requests/crops/scans_spec.rb`): scan.read_with_crop needs explicit setup for a Scan on the Crop page. Create a Crop that this account may read, with a Scan that scan.read_with_crop admits for this account, then check that the collection page and the Crop page list it.

- **Crop: update redirects to a page that loads** (`spec/requests/crops_spec.rb`): update redirects to the Crop show page, which checks crop.read_with_bed while the update checks crop.managed_with_bed, so this example's account may not be able to read it. Return the write to a page that every account it admits may read, then follow the redirect in this example and expect the page to load. An account that the update admits and crop.read_with_bed denies lands on a page that does not load, so an example account that both Policies admit would hide that.

- **Farm greenhouses: create persists the submitted values** (`spec/requests/farms/greenhouses_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Farm greenhouses: create prevents another account from accessing protected records** (`spec/requests/farms/greenhouses_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Farm greenhouses: create rejects a missing identifier without persisting changes** (`spec/requests/farms/greenhouses_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Farm greenhouses: index lists accessible records** (`spec/requests/farms/greenhouses_spec.rb`): greenhouse.read_with_farm needs explicit setup for a Greenhouse on the Farm page. Create a Farm that this account may read, with a Greenhouse that greenhouse.read_with_farm admits for this account, then check that the collection page and the Farm page list it.

- **Farm greenhouses: new accepts a permitted new-record request** (`spec/requests/farms/greenhouses_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Farm greenhouses: new prevents another account from accessing protected records** (`spec/requests/farms/greenhouses_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Farm: update redirects to a page that loads** (`spec/requests/farms_spec.rb`): update redirects to the Farm show page, which checks farm.read_with_grower while the update checks farm.managed_with_grower, so this example's account may not be able to read it. Return the write to a page that every account it admits may read, then follow the redirect in this example and expect the page to load. An account that the update admits and farm.read_with_grower denies lands on a page that does not load, so an example account that both Policies admit would hide that.

- **Greenhouse beds: create persists the submitted values** (`spec/requests/greenhouses/beds_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Greenhouse beds: create prevents another account from accessing protected records** (`spec/requests/greenhouses/beds_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Greenhouse beds: create rejects a missing identifier without persisting changes** (`spec/requests/greenhouses/beds_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Greenhouse beds: index lists accessible records** (`spec/requests/greenhouses/beds_spec.rb`): bed.read_with_greenhouse needs explicit setup for a Bed on the Greenhouse page. Create a Greenhouse that this account may read, with a Bed that bed.read_with_greenhouse admits for this account, then check that the collection page and the Greenhouse page list it.

- **Greenhouse beds: new accepts a permitted new-record request** (`spec/requests/greenhouses/beds_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Greenhouse beds: new prevents another account from accessing protected records** (`spec/requests/greenhouses/beds_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Greenhouse: update redirects to a page that loads** (`spec/requests/greenhouses_spec.rb`): update redirects to the Greenhouse show page, which checks greenhouse.read_with_farm while the update checks greenhouse.managed_with_farm, so this example's account may not be able to read it. Return the write to a page that every account it admits may read, then follow the redirect in this example and expect the page to load. An account that the update admits and greenhouse.read_with_farm denies lands on a page that does not load, so an example account that both Policies admit would hide that.

- **Grower farms: create persists the submitted values** (`spec/requests/growers/farms_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Grower farms: create prevents another account from accessing protected records** (`spec/requests/growers/farms_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Grower farms: create rejects a missing name without persisting changes** (`spec/requests/growers/farms_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Grower farms: index lists accessible records** (`spec/requests/growers/farms_spec.rb`): farm.read_with_grower needs explicit setup for a Farm on the Grower page. Create a Grower that this account may read, with a Farm that farm.read_with_grower admits for this account, then check that the collection page and the Grower page list it.

- **Grower farms: new accepts a permitted new-record request** (`spec/requests/growers/farms_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Grower farms: new prevents another account from accessing protected records** (`spec/requests/growers/farms_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Grower team: create persists the submitted values** (`spec/requests/growers/memberships_spec.rb`): membership.one_per_person may reject this write, because its setup creates another Membership record. Create qualifying records and request values, then add this request example.

- **Grower team: create prevents another account from accessing protected records** (`spec/requests/growers/memberships_spec.rb`): grower.member_or_admin asks user.admins_only about the signed-in account, and this example's setup knows no other account that the rule then refuses. Create qualifying records and request values, then add this request example.

- **Grower team: index lists accessible records** (`spec/requests/growers/memberships_spec.rb`): membership.read_with_grower needs explicit setup for a Membership on the Grower page. Create a Grower that this account may read, with a Membership that membership.read_with_grower admits for this account, then check that the collection page and the Grower page list it.

- **Grower team: new prevents another account from accessing protected records** (`spec/requests/growers/memberships_spec.rb`): grower.member_or_admin asks user.admins_only about the signed-in account, and this example's setup knows no other account that the rule then refuses. Create qualifying records and request values, then add this request example.

- **Grower varieties: create persists the submitted values** (`spec/requests/growers/varieties_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Grower varieties: create prevents another account from accessing protected records** (`spec/requests/growers/varieties_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Grower varieties: create rejects a missing name without persisting changes** (`spec/requests/growers/varieties_spec.rb`): the nested form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Grower varieties: index lists accessible records** (`spec/requests/growers/varieties_spec.rb`): variety.read_with_grower needs explicit setup for a Variety on the Grower page. Create a Grower that this account may read, with a Variety that variety.read_with_grower admits for this account, then check that the collection page and the Grower page list it.

- **Grower varieties: new accepts a permitted new-record request** (`spec/requests/growers/varieties_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Grower varieties: new prevents another account from accessing protected records** (`spec/requests/growers/varieties_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Create qualifying records and request values, then add this request example.

- **Grower: create redirects to a page that loads** (`spec/requests/growers_spec.rb`): create redirects to the Grower show page, which checks grower.member_or_admin while the create checks user.admins_only, so this example's account may not be able to read it. Return the write to a page that every account it admits may read, then follow the redirect in this example and expect the page to load. An account that the create admits and grower.member_or_admin denies lands on a page that does not load, so an example account that both Policies admit would hide that.

- **Grower: update redirects to a page that loads** (`spec/requests/growers_spec.rb`): update redirects to the Grower show page, which checks grower.member_or_admin while the update checks grower.owner_or_admin, so this example's account may not be able to read it. Return the write to a page that every account it admits may read, then follow the redirect in this example and expect the page to load. An account that the update admits and grower.member_or_admin denies lands on a page that does not load, so an example account that both Policies admit would hide that.

- **Membership: update redirects to a page that loads** (`spec/requests/memberships_spec.rb`): update redirects to the Membership show page, which checks membership.read_with_grower while the update checks user.admins_only, so this example's account may not be able to read it. Return the write to a page that every account it admits may read, then follow the redirect in this example and expect the page to load. An account that the update admits and membership.read_with_grower denies lands on a page that does not load, so an example account that both Policies admit would hide that.

- **Scan photos: index lists accessible records** (`spec/requests/scans/photos_spec.rb`): scan_photo.read_with_scan needs explicit setup for a ScanPhoto on the Scan page. Create a Scan that this account may read, with a ScanPhoto that scan_photo.read_with_scan admits for this account, then check that the collection page and the Scan page list it.

- **Scan: update redirects to a page that loads** (`spec/requests/scans_spec.rb`): update redirects to the Scan show page, which checks scan.read_with_crop while the update checks scan.recorder_or_owner, so this example's account may not be able to read it. Return the write to a page that every account it admits may read, then follow the redirect in this example and expect the page to load. An account that the update admits and scan.read_with_crop denies lands on a page that does not load, so an example account that both Policies admit would hide that.

- **Variety: update redirects to a page that loads** (`spec/requests/varieties_spec.rb`): update redirects to the Variety show page, which checks variety.read_with_grower while the update checks variety.managed_with_grower, so this example's account may not be able to read it. Return the write to a page that every account it admits may read, then follow the redirect in this example and expect the page to load. An account that the update admits and variety.read_with_grower denies lands on a page that does not load, so an example account that both Policies admit would hide that.

- **Bed crops: create form browser coverage** (`spec/system/beds/crops_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Bed: update form browser coverage** (`spec/system/beds_spec.rb`): the protected return page needs explicit qualifying record setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Crop forecasts: create form browser coverage** (`spec/system/crops/forecasts_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Crop scans: create form browser coverage** (`spec/system/crops/scans_spec.rb`): the protected return page needs explicit qualifying record setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Crop: update form browser coverage** (`spec/system/crops_spec.rb`): the protected return page needs explicit qualifying record setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Farm greenhouses: create form browser coverage** (`spec/system/farms/greenhouses_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Farm: update form browser coverage** (`spec/system/farms_spec.rb`): the protected return page needs explicit qualifying record setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Forecast: update form browser coverage** (`spec/system/forecasts_spec.rb`): the protected return Reference also needs the form's separate record Policy setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Greenhouse beds: create form browser coverage** (`spec/system/greenhouses/beds_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Greenhouse: update form browser coverage** (`spec/system/greenhouses_spec.rb`): the protected return page needs explicit qualifying record setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Grower farms: create form browser coverage** (`spec/system/growers/farms_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Grower team: create form browser coverage** (`spec/system/growers/memberships_spec.rb`): membership.one_per_person may reject this write, because its setup creates another Membership record. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Grower varieties: create form browser coverage** (`spec/system/growers/varieties_spec.rb`): the new form needs explicit authorized record setup before editable inputs are supplied. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Grower: create form browser coverage** (`spec/system/growers_spec.rb`): the protected return page needs explicit qualifying record setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Grower: update form browser coverage** (`spec/system/growers_spec.rb`): the protected return page needs explicit qualifying record setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Harvest: update form browser coverage** (`spec/system/harvests_spec.rb`): the protected return Reference also needs the form's separate record Policy setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Membership: update form browser coverage** (`spec/system/memberships_spec.rb`): the protected return page needs explicit qualifying record setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Scan: update form browser coverage** (`spec/system/scans_spec.rb`): the protected return page needs explicit qualifying record setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.

- **Variety: update form browser coverage** (`spec/system/varieties_spec.rb`): the protected return page needs explicit qualifying record setup. Add a system spec using qualifying records and browser input for this form; existing request coverage is separate.
