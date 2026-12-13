# Tonlog mobile

The Tonlog cabinet for iPhone and Android on Flutter. A second client of the same Supabase project as the web cabinet;
the spec lives in the web repository under `docs/mobile/`.

## Run

The app talks to the local Supabase of the web repository (`npx supabase start` there).

1. Copy `config/local.example.json` to `config/local.json` and put the publishable key from `npx supabase status` into it.
   Only the project address and the publishable key ever go into the app.
2. `flutter run --dart-define-from-file=config/local.json`

The iOS simulator reaches the database at `127.0.0.1`; on the Android emulator the app swaps it for `10.0.2.2` itself.

## Texts

Texts are never edited here. They come from the web cabinet:

    python3 tool/import_texts.py            # reads ../tonlog/docs/mobile/reference/ui-texts.json
    flutter gen-l10n

Texts that exist only in the app live in `lib/l10n/app_only.json`, always in English, Thai and Russian.

## Release

Sign-in with Google and Apple, account deletion, the icon and the builds for the stores: see `docs/release.md`.

## Checks

    flutter analyze
    flutter test

`test/logic/web_formats.json` holds what `Intl` of the web cabinet prints for sample dates and amounts;
the format tests compare the app against it.

## Layout

- `lib/logic` - calculations ported one to one from `app/utils` of the web cabinet, covered by tests
- `lib/theme`, `lib/widgets` - the "Paper" design system; the showcase screen (debug builds, "More") shows every widget
- `lib/data` - account, language, version check
- `lib/screens` - screens; `lib/router.dart` - navigation and redirects by account state
- `docs/server` - proposals for the web repository that the app depends on
