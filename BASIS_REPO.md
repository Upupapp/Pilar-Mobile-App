# Pilar City Mobile — basis repo

Copied on 2026-12-01 from **Esperanza Mobile** (`Upupapp/Esperanza-Mobile`, `main` at
`415520d`), working tree only.

## What was carried over, and what was not

- **Copied:** every tracked file at that commit, with the app directory renamed
  `Esperanza-Mobile-App/` → `Pilar-Mobile-App/`.
- **Not copied:** the git history (it holds real residents' data) and
  `Esperanza-Mobile-App/Reference_forms/` (real residents' scanned documents).

## The Pilar pass (owner, 2026-12-01)

- **Name:** Esperanza → Pilar throughout code, tests and docs. "Municipality of Esperanza"
  → "City of Pilar" (Filipino: "Lungsod ng Pilar"); "Esperanza, Masbate" → "Pilar, Sorsogon".
  Home-screen name **Pilar City**; full product name **Pilar City Mobile**.
  Package `pilar_mobile`; Android `ph.gov.pilar.pilar_mobile`; iOS `ph.gov.pilar.pilarMobile`.
- **Logo:** the Bayan ng Pilar seal with its outer white removed
  (`assets/images/Logo/pilar-seal.png`, `assets/images/pilar-seal.png`), the launcher-icon
  sources in `tool/icon/`, regenerated Android/iOS/web icons, and a new notification
  silhouette (`android/.../drawable/ic_stat_pilar.xml`).
- **Colours:** `lib/theme/app_colors.dart`, anchored on the Pilar palette (Municipal Navy
  `#09295F`, Pilar Blue `#3989D5`, Cloud Blue `#E8F2FF`, Harvest Gold `#D9A13D`, Ricefield
  Green `#16865B`, Alert Red `#D93636`, Soft White `#F7F9FC`).

## Deliberately left pointing at Esperanza

These are real upstream services and repositories, not branding:

- The API default, `https://esperanza.139-162-51-165.sslip.io/api/v1`
  (`lib/services/api_client.dart`). Override with `--dart-define=API_BASE_URL=...` once a
  Pilar backend exists.
- References to `esperanza-backend`, `esperanza-website` and
  `Esperanza-Web-Platform-frontend` (and its Netlify URL).
- Office names such as "Municipal Social Welfare and Development Office": they must match
  the names the backend sends.

## Placeholder posters

`Home_Banner.png` and the five tab promos (`Dokyu Tab.png`, `Tulong Tab.png`, `Balita Tab.png`,
`Balita tab_Events.png`, `Emergency.png`) are now **placeholders** drawn from the Pilar seal
and palette (2026-12-01; no on-image label since 2026-12-02). The Esperanza originals showed
Esperanza's seal, hall and mayor. The five event posters (`Event 1.png`, `Eventt 1.2.png`,
`Event 1.3.png`, `Event 2.jpg`, `Event 3.png`) are placeholders too, for Pilar's seed events.
Generator and notes: `Pilar-Mobile-App/tool/placeholder_posters/`.

## The opening film (2026-12-01)

Every launch now plays the owner's "Pilar Opening Animation" before the welcome pages (it
replaced the old seal-and-gold-rings splash): `lib/screens/splash/opening_film.dart`, with the
sea and wave as fragment shaders in `shaders/` and the map artwork in
`assets/images/opening/`. Five seconds, then a half-second hold; a tap skips to the last
frame; reduce motion shows the last frame briefly. The prototype's last scene (the tide
becoming a sign-up sheet) is left out by the owner's choice. The name reads "LUNGSOD NG
PILAR" (the prototype said "BAYAN NG PILAR"), and the seal is the app's `SealBadge` so it
flies into the welcome pages' header. The map outline was traced from paintmaps.com in the
prototype: swap it for a verified boundary before release.

## Status pop-ups and a lived-in demo (2026-12-02)

- **Status pop-ups:** the Milagros app's animated "clay" pop-ups for request steps (being
  checked, approved, ready to claim, released/completed, document flagged, rejected),
  ported and redrawn from Pilar's own colour tokens (`lib/widgets/status_popup/`,
  `lib/theme/status_popup_colors.dart`). Each step's accent is its status badge's colour.
  They open once per request and step, from a status notification.
- **Lived-in demo:** about eleven months of history in `lib/demo/` (22 requests, 30
  notifications, 18 Balita posts, 14 events, tickets, incidents, shelter records, papers),
  with no visible "demo"/"placeholder" wording anywhere, and no on-image poster labels.
- **City offices:** the catalogue's offices are now City offices (Office of the City Mayor,
  City Civil Registrar, CSWDO, CDRRMO, ...). National offices keep their real names
  (Municipal Trial Court, Municipal Agrarian Reform Office), as do PSA "Municipal Form" titles.
- **Emergency hotlines** list only real numbers (911, Red Cross 143, PNP Maritime); City
  Hall office numbers in the directory are non-dialable stand-ins, `(056) 000-01xx`.

## The demo account

"Try the demo account" on Sign In signs in as a synthetic verified resident against a
backend inside the app, with Pilar demo data everywhere (a gold DEMO ribbon shows while it
is on). See `Pilar-Mobile-App/lib/demo/README.md`.

## Removed because they were Esperanza's

Esperanza's officials' names and office numbers in the seed directory (now roles and
`(056) 000 #### (demo)`), the City Hall trunkline the claim card dialled (it now says
"Contact Pilar City Hall" with nothing to dial), and the Data Protection Officer's phone
and email in the bundled privacy policy. Put Pilar's verified numbers back in when known.

## Pilar material from the owner (2026-12-01)

- The Pilar Municipal Hall photo is now `municipal_hall.jpg` (sign-in), `pilar_town_hall.jpg`
  (Home's directory card) and `rectangle_cityhall.jpg` (unused, kept declared).
- Pilar's 49 barangays, with their official suffixes (`Dao (Pob.)`, `Del Rosario (Bual)`…),
  in `MockCatalog.barangays` (every picker's fallback) and the demo backend.

## Esperanza traces removed (2026-12-01)

- Deleted (unused Esperanza artwork): `pilar-aerial.jpg`, `News page section.png`, the three
  demo ID cards, the three old "Welcome Screen" composites, and the Labangtaytay barangay seal.
- Onboarding page 1 is now the Pilar Municipal Hall (it was Esperanza's coastline); page 2's
  uniform patch carries the Pilar seal.
- Esperanza's barangay names in code and tests became Pilar barangays (Agoho → Abucay,
  Baras → Bayasong, Domorog → Danlog, Labangtaytay → Lipason, Libertad → Leona,
  Santiago → Santa Fe, Tawad → Pudo); every `ESP-` id prefix became `PIL-`.
- The map opens over Pilar (approximate town centre, `lib/models/geo_point.dart`).
- "Esperanza" that remains as a name is Pilar's own Barangay Esperanza.

## A demo build: no backend (owner, 2026-12-01)

The app is a demo for now. With no `--dart-define=API_BASE_URL`, the whole app (guests,
sign-in, every screen) runs on the in-app demo backend (`lib/demo/`) and sends nothing to any
server; nothing points at Esperanza's servers any more.

- Sign in with **Try the demo account**. Registration and password reset say they are not
  open in the demo.
- `WEB_BASE_URL` is empty: a shared Balita post goes as text, with no link, and Android claims
  no website links (the old app-link filter for Esperanza's site was removed).
- When Pilar has a backend: build with `--dart-define=API_BASE_URL=https://.../api/v1` (and
  `WEB_BASE_URL` for its website). The demo account then still works, marked with a DEMO
  ribbon.

## Real Pilar data in the demo

- Map home point: Pilar City Hall, 12.9245 N, 123.6756 E (owner).
- The national agencies' local offices in the directory (DILG, PAO, Postal, MARO, COMELEC,
  Water District, MPP-PNP Maritime, Municipal Trial Court), with their real numbers and
  emails from lgu-pilarsor.ph/services. That site is not on .gov.ph: confirm them with the
  offices before a release. Contact persons are left out.
- City Hall's own offices and the trunkline are still demo numbers marked "(demo)": the
  site's Services page does not list them.
- The bundled privacy policy is the old app's published text renamed: Pilar must publish
  its own.
