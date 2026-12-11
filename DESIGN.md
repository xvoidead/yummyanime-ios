# YummyAnime visual direction

## Product goal

Make the YummyAnime catalog feel like a polished, native companion to yummyani.me. Real anime artwork carries the visual identity; navigation and metadata stay calm and readable.

## Visual system

- Use a deep black canvas with layered charcoal surfaces and the site's coral red for primary actions and selected states.
- Use the bundled Open Sans family consistently. Reserve the heaviest weights for screen titles and featured anime names.
- Keep posters in a consistent portrait crop. Use wide artwork only for a featured title or an ongoing release shelf.
- Use short, clear metadata chips for rating, year, format, and episode count. Never show a rating unless the API provides one.
- Keep borders subtle and shadows restrained. Avoid ambient color glow and glass effects behind ordinary content.

## Screen hierarchy

- Home: fixed brand header and search, a compact poster-led featured card, continue watching when available, then compact discovery shelves.
- Catalog: keep search and filters easy to reach; switch between grid and list; preserve query, filters, and recent searches across loading and errors.
- Schedule: make the date selector and release time clear. Schedule entries have no age value, so fetch full metadata before showing episodes or playback.
- Details: use a clear poster and metadata panel, show synopsis and facts before episode selection, group sources by dubbing, and keep secondary players easy to compare.
- Player: minimize app chrome during playback; keep close, episode context, source selection, and resume controls accessible. Use solid high contrast controls with generous touch areas and restrained artwork tint.
- Library: distinguish favorites, lists, and continue watching with consistent poster cards and progress indicators.

## Interaction and accessibility

- Use native SwiftUI navigation, sheets, scroll behavior, and text entry.
- Give icon-only buttons descriptive accessibility labels and touch areas of at least 44 points.
- Respect Dynamic Type, safe areas, Reduce Motion, and VoiceOver. Titles may wrap instead of truncating when they identify a screen or action.
- Provide distinct loading, empty, offline, and retry states. Do not replace live failures with sample content.
- Keep every episode/source action independent; do not nest interactive buttons.

## Content safety

- Discovery shows records with a known API age rating up to PG-13 (`min_age.value <= 3`).
- Fetch full anime metadata before opening episodes for schedule entries or deep links. Block details and playback when the rating is unknown or above PG-13.
- Only load HTTPS player URLs. Treat API content as untrusted input.

## Assets

Use the official YummyAnime site icon and logo assets in the repository. Use API poster artwork as the only variable editorial imagery; do not invent poster URLs or add decorative filler.
