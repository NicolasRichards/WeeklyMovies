# WeeklyMovies

iOS, iPadOS and macOS app (SwiftUI, Swift 6, iOS 26.2+ / macOS 26.2+) that lists the current week's theatrical and streaming movie releases for a chosen country, with a watchlist, seen list and ratings. Live on the App Store. Data comes from the TMDb API, using one key built into the app.

## Workflow

The owner runs Claude Code locally on a Mac, in this folder, and opens the project in Xcode to find the latest changes. The owner does not use Terminal, so do not ask them to run git or shell commands; do the git work yourself. This folder is the only source; `~/Documents/Claude App Notes/WeeklyMovies/` holds the owner's notes and assets and is read-only reference, never code.

- Build from the command line with `xcodebuild -project WeeklyMovies.xcodeproj -scheme WeeklyMovies -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build` (verified on the owner's Mac, 2026-10-27). Do not report a build as passing unless one actually ran. There is no test target.
- Cloud sessions work on a fresh clone with no Xcode: say plainly that a change is unbuilt, push a `claude/...` branch, and merge it into `main` rather than copying its commits onto `main`.
- Most Swift files sit at the repo root and are listed in `project.pbxproj` by hand; only the `WeeklyMovies/` subfolder is a synchronized group. Adding a file at the root therefore needs a `project.pbxproj` edit; say so when you make one.
- Before committing, review your own diff for regressions. A fix commit is itself worth reviewing: one fix batch here introduced 15 new bugs. Commit and push to `main` when the work is done.

## Layout

- Repo root: `ContentView`, `MoviesViewModel`, `TMDbService`, `Models` (includes the shared `DateFormatter.tmdbDateOnly(timeZone:)`, `TMDbTimestamp` and `PosterSize`), `CacheService`, `MovieCardView`, `MovieDetailView`, `MyFilmsView`, `RateFilmSheet`, `WatchlistStore`, `UserFilm`, `CountryPickerView`, `AboutView`, `AppStoreSubmission.md`, `Secrets.swift.example`
- `WeeklyMovies/`: app entry (`WeeklyMoviesApp.swift`), entitlements, and the gitignored `Secrets.swift` holding the TMDb key
- `AppStoreScreenshots/`, `docs/` (GitHub Pages privacy and support page)

## Conventions and gotchas

- TMDb is the source of truth. Discrepancies against BoxOfficeMojo (missing titles, tiny releases with no votes) are TMDb data, not app bugs; don't add vote or popularity floors.
- Releases come from TMDb discover with `release_date.gte/lte` + `region` + `with_release_type`, not `primary_release_date`. Theatrical is types `1|2|3` (type 1 is needed for day-of-release premieres); streaming is type `4` with both `region` and `watch_region`. All pages are fetched.
- A movie is in the week if any of its releases in the country falls in the window, and the date shown is that in-window, country-specific date. Shorts (40 minutes or less) are dropped. Sorted by vote count, descending.
- TMDb dates are midnight UTC. Format and compare them in UTC with the Gregorian calendar (`DateFormatter.tmdbDateOnly`); local time zones shifted dates a day early west of UTC.
- Detail fetches are paced to TMDb's rate limit (batches of 8, 2 seconds apart). A failed fetch drops only that movie. Missing movies or a failed theatrical/streaming list show a notice row above the list. If the whole load fails (both lists, or every detail fetch), the app falls back to the cached week, or to the list already on screen, with a "Showing saved results" notice.
- The cache is keyed by week start and country code. Every load fetches fresh. When switching week or country, a cached complete week is shown while it refreshes. Only complete results are cached, and the cache is otherwise only an error fallback.
- Every user shares one TMDb API key, from a TMDb account used only for this app (not the owner's main account, whose key ReelRankings uses), so trouble with one key can't affect the other app. It lives in the gitignored `WeeklyMovies/Secrets.swift` (template: `Secrets.swift.example`); a fresh clone won't compile until that file is created, and with the placeholder still in it a Debug run stops at an assert in `TMDbService` (Release builds would quietly get 401s, so check the key before archiving). There is no per-user key setup and no tip jar: both were removed in 1.8.2 so the app is free with no revenue and works on first launch. The country syncs through `NSUbiquitousKeyValueStore`.
- This Week is a split view. Where there is room (regular width: iPad, Mac, an open iPhone Duo, a large iPhone held sideways) the film sits beside the list, starting with the top one; a phone pushes it over the list. `ContentView` holds the film shown (`selectedMovie`, `pickedByUser`), so a pick survives folding and turning, while a film shown only by default gives way to the list. Lay out by size class or available width, never by device.
- The list's toolbar buttons have to be new items for each size class (the odd-looking `if … { listButtons } else { listButtons }`). Kept as one set, they turn into an empty capsule on an iPhone Duo that is closed sideways, opened, turned and closed again. Test any toolbar change with that sequence.
- Version bumps are their own commits, titled like `Bump to 1.7 (8)`. The owner archives and uploads from Xcode, then creates the version in App Store Connect (uploading a build does not create it).
- The repo is public on purpose (GitHub Pages), so never commit secrets.
