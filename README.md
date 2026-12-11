# YummyAnime for iOS

Unofficial native SwiftUI client for YummyAnime (`yummyani.me`), by **xvoidead**. The app uses the official site mark for its icon and brand assets.

Browse current and popular anime, search and filter the catalog, check the release schedule, save favorites and lists, and continue watching from your saved playback position. The player supports the sources returned by the API, including embedded HTTPS players, episode switching, dubbing selection, picture in picture where available, and a compact mini-player.

Discovery and playback show only anime with a known age rating up to PG-13. Schedule entries and deep links are checked against the full anime record before episodes are loaded. Favorites and playback history from the previous YummyAnime iOS app are migrated on first launch after updating.

## Build

Local builds require macOS, Xcode 16 or newer, and XcodeGen:

```sh
brew install xcodegen
xcodegen generate
open YummyAnime.xcodeproj
```

Select an iPhone simulator and run the `YummyAnime` scheme. The minimum deployment target is iOS 17.

If the API requires an application key, set `YANI_APPLICATION_TOKEN` in the build environment. The app sends it in the `X-Application` header; the token is not stored in source files.

## GitHub Actions

`.github/workflows/ios.yml` builds an unsigned IPA on pushes and pull requests to `main` or `master`, and on manual workflow dispatch. The IPA is uploaded as the `YummyAnime-unsigned-ipa` artifact for 14 days. Add `YANI_APPLICATION_TOKEN` as a GitHub Actions secret if the API requires it. To install on a physical iPhone, sign the IPA with your Apple account using a compatible sideloading tool.

## Credits and scope

- Application author: **xvoidead**.
- Catalog, metadata, posters, and playback sources are provided by YummyAnime and its API.
- The app does not include a WidgetKit extension or widget targets.
- Playback availability depends on the third-party source returned by the service.
