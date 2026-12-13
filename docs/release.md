# Release

What stands between the code and the first builds in TestFlight and in the internal testing of Google Play.
Everything in the code is ready; the steps below need the accounts of the owner.

## 1. Server (web repository)

Written and checked on the local database, not committed there yet:

- `supabase/migrations/20261213090000_account_deletion.sql` - the function `delete_account_data`
- `server/api/account/delete.post.ts` - the route the app calls
- `app/types/database.types.ts` - regenerated
- `supabase/migrations/20261212090000_app_versions.sql` - the minimum build, waiting since stage 0

Copies of the first two are in `docs/server/`. Still to do on the site:

- A page where an account can be deleted or its deletion requested without the app. Google Play asks for such a link
  in the Data safety form; the route above can serve it.
- Privacy Policy: mention the mobile app, sign-in with Apple, and what is deleted with an account.

How deletion works: a manager leaves and the records of the company stay (the sign-in is emptied, because records
name their author); the only owner deletes the company with all records and files after typing its name;
an owner with other members revokes their access first.

## 2. Sign-in with Google

1. Google Cloud, the project of the web client: create an OAuth client for iOS (bundle `com.tonlog.app`) and one for
   Android (package `com.tonlog.app`, SHA-1 of the upload key and of the Play app signing key).
2. Supabase, Auth, Google provider: add the iOS client ID to the allowed client IDs next to the web one.
3. `config/release.json`: `GOOGLE_WEB_CLIENT_ID` (the web client Supabase uses) and `GOOGLE_IOS_CLIENT_ID`.
4. `ios/Flutter/Google.xcconfig`: the reversed iOS client ID ("iOS URL scheme" in Google Cloud).

Without these values the app shows no Google button.

## 3. Sign-in with Apple

Apple asks for it next to Google sign-in on iPhone; on Android the app does not offer it.

1. Apple Developer: the App ID `com.tonlog.app` with the capability "Sign in with Apple" (the entitlement is already
   in `ios/Runner/Runner.entitlements`).
2. Supabase, Auth, Apple provider: enable it and put `com.tonlog.app` into the client IDs.
3. `config/release.json`: `"APPLE_SIGN_IN": "true"`.

## 4. Builds

Copy `config/release.example.json` to `config/release.json` (ignored by git) and fill it in.
Raise the build number in `pubspec.yaml` (`version: 1.0.0+N`) for every upload.

Android:

1. Create the upload key once and keep it outside the repository:
   `keytool -genkey -v -keystore ~/tonlog-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. `android/key.properties` (ignored by git):

       storeFile=/absolute/path/tonlog-upload.jks
       storePassword=...
       keyAlias=upload
       keyPassword=...

3. `flutter build appbundle --release --dart-define-from-file=config/release.json`
4. Upload `build/app/outputs/bundle/release/app-release.aab` to the internal testing track.

iPhone:

1. Open `ios/Runner.xcworkspace` in Xcode once and choose the team for the Runner target.
2. `flutter build ipa --release --dart-define-from-file=config/release.json`
3. Upload `build/ios/ipa/*.ipa` with Transporter or Xcode; the build appears in TestFlight.

## 5. Store forms

- Texts: `docs/store/listing.md`. Screenshots for Google Play: `docs/store/screenshots/android/`.
  Screenshots for the App Store are not made yet: it asks for the 6.9 inch size (iPhone Pro Max).
- A sign-in for the reviewers: a separate company with demo data on the production database.
- App Store: the privacy answers (email, name, the records of the company; no tracking), the export compliance
  answer (only standard HTTPS encryption).
- Google Play: Data safety, the account deletion link, the content rating. A new personal developer account may
  have to run a closed test before production: check the current rule in the console.
- Minimum build: after the first public release raise `min_build` in `app_versions` only when an old build must stop working.

## 6. Icon and launch screen

    python3 tool/make_brand_images.py
    dart run flutter_launcher_icons && dart run flutter_native_splash:create
