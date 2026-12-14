# YummyAnime visual direction

## Product goal

Make the YummyAnime catalog feel like a polished, native companion to yummyani.me. Follow the site's restrained charcoal panels, coral separators, compact navigation, and poster shelves. Real anime artwork carries the visual identity.

## Visual system

- Use a charcoal canvas (#262626), flat gray section surfaces, and the site's coral red (#FF6666) for separators and selected states.
- Use the bundled Open Sans family, which matches the site's typography. Keep titles compact and readable instead of relying on oversized rounded display text.
- Keep posters in a consistent portrait crop. Use wide artwork only for a featured title or an ongoing release shelf.
- Use short, clear metadata chips for rating, year, format, and episode count. Never show a rating unless the API provides one.
- Use near-square corners, thin borders, and no ambient glow or glass effects on ordinary content. Use a single dark-tinted Liquid Glass capsule per floating tab bar or player control bar on iOS 26+. Keep the coral selection visible. On earlier systems refract the live backdrop at the capsule rim using a Core Animation mesh, falling back to system blur if private APIs are unavailable. Keep 12 points below the tab bar. Keep the same capsule geometry with opaque backgrounds when Reduce Transparency is enabled.

## Screen hierarchy

- Home: fixed brand header and search, current-season poster shelf, continue watching with progress when available, upcoming episodes, and compact release rows.
- Catalog: keep search and filters easy to reach; switch between grid and list; preserve query, filters, and recent searches across loading and errors.
- Schedule: make the date selector and release time clear. Schedule entries have no age value, so fetch full metadata before showing episodes or playback.
- Details: use a clear poster and metadata panel, show synopsis and facts before episode selection, group sources by dubbing, and keep secondary players easy to compare.
- Player: minimize app chrome during playback; keep close, episode context, source selection, and resume controls accessible. Use solid high contrast controls with generous touch areas and restrained artwork tint.
- Library: distinguish favorites, lists, and continue watching with consistent poster cards and progress indicators.
- Account and profile: use flat charcoal sections, coral rules, and the same compact action shapes as the catalog.

## Interaction and accessibility

- Use native SwiftUI navigation, sheets, scroll behavior, and text entry.
- Give icon-only buttons descriptive accessibility labels and touch areas of at least 44 points.
- Respect Dynamic Type, safe areas, Reduce Motion, and VoiceOver. Titles may wrap instead of truncating when they identify a screen or action.
- Provide distinct loading, empty, offline, and retry states. Do not replace live failures with sample content.
- Keep every episode/source action independent; do not nest interactive buttons.
- Prefer compact site-like section bars, horizontal poster shelves, and information rows over large hero cards or decorative gradients.

## Content safety

- Discovery shows records with a known API age rating up to PG-13 (`min_age.value <= 3`).
- Fetch full anime metadata before opening episodes for schedule entries or deep links. Block details and playback when the rating is unknown or above PG-13.
- Only load HTTPS player URLs. Treat API content as untrusted input.

## Assets

Use the official YummyAnime site icon and logo assets in the repository. Use API poster artwork as the only variable editorial imagery; do not invent poster URLs or add decorative filler.
