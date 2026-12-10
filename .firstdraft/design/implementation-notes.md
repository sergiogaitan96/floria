# FlorIA: implementation notes

## What First Draft builds

The Foundation Plan in `.firstdraft/foundation-plan.json` is the source of truth for records, links, access, forms,
and sample data. The gaps for each Compile are in the generated app's `.firstdraft/gaps.json` and its README's
"Behavior to write". The reviewed screens are in `sketches/` (see `sketches/board.json`).

## What is built otherwise

Done (Dec 1, 2026): forecast vs. actual on the crop page, the variety rollup across beds, the Crops and Bed
summaries, beds on the farm page, and stage-count bars on the scan page (`YieldSummary`,
`app/views/yields/`, `spec/requests/yield_views_spec.rb`). Also done: the English / Spanish toggle
(`LanguagesController`, `shared/_language_toggle`, `config/locales/*.es.yml`, `rails-i18n`;
`spec/requests/languages_spec.rb` and `spec/i18n_spec.rb` check it). The draft privacy and terms pages stay in
English (they fall back) until their real text is written; translate them then. Add a Spanish key beside every new
English key: `spec/i18n_spec.rb` fails otherwise.


- **Computer vision pipeline (later).** A scan starts as "Waiting for analysis" (`scan.status = uploaded`). When
  the model is connected, a background step sends the scan's photos to the model and writes `status`
  (`processing` → `processed` or `failed`), `stems_ready_to_cut` (a snapshot of stems ready or nearly ready to cut, not a forecast), `stage_counts` (JSON counts per bloom stage), and
  `model_version`. No form sets these. Acceptance examples:
  - A new scan with two photos shows "Waiting for analysis" and no counts.
  - After the model answers, the scan shows "Analyzed", its stems ready to cut, and one bar per stage.
  - A model error leaves the scan "Analysis failed", and its photos are kept.
- **Forecast vs. actual on a crop page.** For each forecast week, show the P10–P90 band, the P50 mark, and the
  stems cut that week (the sum of the crop's harvests dated in that week, all grades). See `sketches/crop.html`.
  Example: Potomac White in T1-B1, week of Nov 23: expected 520 (400–610), cut 470.
- **Variety rollup across beds.** On a variety's page, show expected stems (sum of P50 across that variety's
  crops) and stems cut, week by week, with the per-bed breakdown. See `sketches/variety.html`. Example: Potomac
  White, week of Dec 7: 1,400 expected (T1-B1 900, GA-B1 500).
- **Summaries.** Crops home: expected this week, cut last week, scans waiting (`sketches/crops.html`). Bed page:
  forecast to date, cut to date, stems per m², premium share (`sketches/bed.html`). A forecast that has been
  replaced by a newer one for the same crop and week should count only once: use the most recently issued.
- **Beds inline on the farm page** (each greenhouse with its bed chips), `sketches/farm.html`.
- **Crop status badges** on the crops list ("On track", "Below forecast", "In harvest"): rule still to agree.
- **Scan in one step (later).** Today a scan is created first and photos are added one at a time from the scan's
  page. A multi-photo upload on the New Scan page is a later improvement.
- **English / Spanish toggle.** Every page, label, button, flash message, validation error, enum label, date, and
  the sign-in and password pages are available in English and Spanish. The generated app ships English locale files
  only (`config/locales/*.en.yml`); add a matching `*.es.yml` for each, plus `rails-i18n` for Spanish dates and
  errors. The header shows an EN | ES toggle (`sketches/crops-es.html`, `sketches/harvest-new-es.html`).
  - A signed-in person's choice is saved in `user.language` (also editable on `/account`) and used on every
    request; a signed-out visitor's choice is kept in the session.
  - Examples: Leo (`language: es`) signs in and sees "Cultivos" and "Agregar cosecha"; he taps EN and the same page
    shows "Crops", and his account now says English. A visitor taps ES on the sign-in page and sees "Iniciar sesión".
  - Data people type, such as variety names and notes, is not translated.
  - The Spanish copy should read naturally for growers (tallos, cama, cosecha, grado); have a Spanish-speaking
    grower review it before launch.
- **Yearly benchmark report by FlorIA.** Each grower's data stays private to its team. FlorIA admins, who can open
  every grower's records, produce a yearly report of benchmarks across growers without naming any other grower.
  Candidate measures: stems per m² by flower type and variety, forecast accuracy (actual vs. P50, and how often
  actuals fall inside P10–P90), premium share, and season length. Details are open (below).

- **One grower per person (Dec 10, 2026).** `memberships.user_id` is unique. The Growers tab is for FlorIA admins
  only; owners add farms and varieties from the Farms and Varieties lists, filed under their grower. The Account
  page shows the person's team. Owners add field staff there (name, email, temporary password they share, language)
  and remove field staff; an existing account with no team just joins. Only admins create growers, add owners, or
  change roles. Later, once Resend is set up, replace the temporary password with an emailed set-password link.

## Feasibility findings and open questions

- Decided: field staff record harvests and scans and may fix or delete their own; only owners add plantings and
  forecasts. Growers never see each other's data. Web app only for now (no iPhone or Android app); phones use
  the browser, and its photo input can open the camera.
- Open: crop status badge rule; harvest grade names (Premium / Standard / Seconds proposed).
- Open (benchmark report): which measures; the minimum number of growers in a group before it is shown, so no one
  grower can be identified; whether each grower sees its own position against the anonymous group; whether it is a
  page in the app or a downloaded PDF; and whether growers must agree to be included.

## Local setup notes

- This laptop's default Ruby/Node (mise) are older than the app's; run commands through
  `mise exec ruby@4.0.10 node@24.22.3 -- …` (or enable mise's idiomatic version files for ruby and node).
- System specs (6) cannot start Chrome here: `libnss3`/`libnspr4` are missing. The other specs pass.

## After Compile

- Error tracking: Rollbar reports production errors once `ROLLBAR_ACCESS_TOKEN` is set in Render.
- Performance monitoring: Skylight stays off until `SKYLIGHT_AUTHENTICATION` is set in Render.
- Email: password reset and unlock mail goes through Resend. Until `RESEND_API_KEY` is set in Render and a sending
  domain is verified, those requests show the error page; follow `DEPLOY.md`'s Mail through Resend section.
- Accounts: there is no sign-up. Create each person's account as the README's Accounts section shows, then add
  them to a grower from the grower's page as a FlorIA admin. Read `DEPLOY.md`'s Failed sign-ins section.
- Photos: create a Cloudinary account and set `CLOUDINARY_URL` in `.env.development.local` and in Render.
- Deploy: create a separate Render Hobby workspace for this app (never a paid plan); follow `DEPLOY.md`.
- After the first production deploy, ask whether to check the app regularly for production problems and propose
  fixes in pull requests. Answer: (not asked yet).
