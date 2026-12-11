# YummyAnime visual direction

## Product task

Help someone find a suitable anime, understand what they are opening, choose a dubbing and episode, and start watching with as few uncertain steps as possible.

## Direction

Use a quiet cinema atmosphere: near-black warm surfaces keep attention on real cover art, while one red accent marks primary actions and selected state. The home screen should lead with discovery and a distinct featured title, then move into compact poster shelves. The detail screen should answer “what is this?” before offering episodes. The player should remove app chrome and keep only a clear close action and episode context.

## Hierarchy and components

- Keep the product name and search reachable at the top of discovery.
- Give featured art room to identify the title, rating, and one action. Avoid repeating generic eyebrow labels above every section.
- Use consistent portrait poster crops. Titles and ratings remain readable without relying on image overlays alone.
- Keep catalog search visible, preserve the entered query, and distinguish loading, no results, unavailable service, and populated results.
- Show schedule entries from the API, with episode and date information when available. Schedule records have no age rating, so fetch and validate full metadata before exposing playable episodes.
- Group episode choices by dubbing. Keep the player name as secondary information when several sources exist.
- Use native tab/navigation behavior, accessible action labels, and touch targets around 44 points or larger.

## Tokens

- Background: `YummyAnimeStyle.background` (near-black).
- Surfaces: `YummyAnimeStyle.surface` and `YummyAnimeStyle.surfaceRaised`.
- Primary action and selection: `YummyAnimeStyle.brandRed`.
- Secondary text: `YummyAnimeStyle.muted`, with sufficient contrast for essential metadata.
- Rating: `YummyAnimeStyle.lime`, only where an actual rating exists.
- Use system typography and let Dynamic Type grow text; use rounded system faces only for prominent display titles.

## Appearance and behavior

The app remains dark to support the cinema direction, but content and controls must retain readable contrast. Use native scrolling, sheets, navigation, text entry, and buttons. Prefer restrained transitions and honor Reduce Motion. Use real API artwork; keep layouts useful when artwork is absent.

## Intentional exception

The player embeds a third-party HTTPS iframe in `WKWebView` because that is the playback URL the API provides. Do not treat arbitrary returned URLs as trusted; validate HTTPS before loading.
