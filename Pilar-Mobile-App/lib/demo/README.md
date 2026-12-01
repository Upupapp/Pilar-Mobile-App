# The demo account

**Try the demo account** on the Sign In screen signs in as a verified Pilar resident
(synthetic: Juan Santos Dela Cruz, Barangay Dao) so the whole signed-in app can be seen
without a real account or a Pilar backend (owner, 2026-12-01).

## How it works

- `demo_mode.dart`: `DemoMode.start()` swaps the global `api` (services/api_client.dart)
  for an `ApiClient` whose HTTP client is `DemoBackend`, then signs in through the real
  `CitizenSessionService.loginWithCredentials`. The demo is remembered across launches
  (`pilar_demo_mode` in shared preferences, read by `DemoMode.restore()` in `main()`).
  Signing out, or a 401, calls `DemoMode.stop()`, which puts the real backend back.
- `demo_backend.dart`: an in-process `MockClient` that answers the real API's routes in
  the real envelope (`{"data", "meta"}` / `{"error"}`). Its base URL is
  `https://demo.pilar.invalid/api/v1`; `.invalid` cannot resolve, so nothing can leak to a
  real server. A route no handler knows answers `[]` (GET) or `{}` (a write), never a 401.
- `data/`: the handlers, by area. Each returns `null` for a route that is not its own.
  - `services_demo.dart`: the Dokyu and Tulong catalogue, requests, appointments, uploads,
    certificates.
  - `records_demo.dart`: the resident's records: resident profile, Digital ID, wallet,
    Papeles, notifications, support, data requests, Sakuna household and incidents.
  - `content_demo.dart`: public content: Balita, events (with the bundled placeholder
    posters, via the demo-only `image_asset` field), directory, hotlines, barangays,
    alerts, evacuation centres, site content.
- `demo_clock.dart`: every demo date is relative to today, so the demo never goes stale.
- `demo_identity.dart`: the demo resident and the city facts every handler shares.

While the demo is on, a gold **DEMO** ribbon shows in the corner of every screen
(`main.dart`), and every screen, public ones included, shows demo data. Writes (a new
request, a comment, a read notification) last until the app closes.

## Rules

- Everything here is **synthetic**. No real resident, official or phone number: offices
  name roles, not people; local phone numbers are fake and say so. Only `911` is real.
- Never point the demo at a network image or a real URL.
- The barangay list is demo data: check it against the PSA's PSGC before any of it is
  presented as official.
- `test/demo_account_test.dart` covers sign-in, sign-out and the backend's guarantees.
