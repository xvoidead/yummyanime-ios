# YummyAnime iOS

## Product goal

Build a native SwiftUI app for discovering anime and watching available episodes from YummyAnime (`yummyani.me`) through its public API at `https://api.yani.tv`. Prioritize fast discovery, readable details, clear dubbing and episode selection, and a dependable full-screen player.

## Project constraints

- Keep the app native in SwiftUI. The embedded third-party player may use WebKit because the API returns iframe URLs.
- Preserve the iOS 17 deployment target and avoid new third-party dependencies unless the user asks for them.
- Keep API networking in `AnimeAPI.swift`, put each model or SwiftUI view in its own file, and keep persistent library state in `LibraryStore.swift`.
- API requests use `https://api.yani.tv`, JSON, and Russian (`Lang: ru`). The documented application header is `X-Application`; do not commit a private or user-specific token. Public read endpoints currently respond without that header, but handle authorization and rate-limit errors clearly.
- Use the documented routes: `GET /anime?limit=&offset=&sort=top`, `GET /anime?q=&limit=&sort=top` for search (the legacy `/search` route is deprecated), `GET /anime/{id}`, `GET /anime/{id}/videos`, and `GET /anime/schedule`.
- Do not substitute sample records in production UI when the service fails. Show an honest retry state. Samples are allowed only in previews.
- Hide anime with an unknown age rating from discovery and do not play content rated above PG-13 (API record `min_age.value > 3`). Schedule entries omit age ratings, so their metadata may be listed, but always fetch the full record and apply the same check before showing episodes or playback.
- Only load `https` player URLs. Treat remote API content as untrusted input.
- Keep favorites and any locally implemented viewing progress on-device unless the user asks to add account sync.

## Design and interaction

- Read `DESIGN.md` before changing visual direction. Match the site's charcoal section surfaces, coral dividers, poster-led shelves, compact information rows, and contrast.
- Use supplied poster artwork as the primary visual variety; do not invent poster URLs or use decorative imagery as filler.
- Prefer native controls and navigation. Every icon-only action needs an accessibility label and a comfortably tappable area.
- Support text wrapping, Dynamic Type, safe areas, loading, empty, offline, and API error states. Preserve search text and navigation state when requests fail.
- Keep episode selection understandable when the same episode has multiple dubbings or players. Keep each action independent and do not nest buttons.

## Verification

- When changing API decoding, compare models with live documented response shapes for anime, search, schedule, and videos.
- For visual or interaction changes, use an available iOS simulator or rendered screenshot when possible; a successful compile alone does not prove usability.
- This project requires macOS and Xcode for a native build. If the current environment cannot run Xcode, state that limit rather than claiming the app was built.
