# Broker Vault

Offline property listing manager for real estate agents and brokers.
Flutter · SQLite (sqflite) · Firebase Auth (Google Sign-In) · Provider

## What's in this drop (v0.1)

- Green/white theme built from the brand palette (`lib/core/theme/`)
- Google login with Firebase; the session stays cached so the app opens offline
- SQLite schema: `properties` + `property_media`, UUID keys, `sync_status`/`deleted_at` ready for cloud backup later
- Listings: infinite scroll, search (title, city, district, address, description, owner name, phone), type chips, filter & sort sheet
- Property details: photo/video gallery, full-screen zoom, video player, price card, key facts, Google Maps link, call / SMS / WhatsApp owner, share (owner phone is never shared)
- Add / edit: photos (gallery + camera), videos (gallery + record), cover photo, reorder, remove, validation, discard-changes guard
- Images compressed to about 1600px at 80% JPEG; limits of 20 photos and 3 videos (90 s) per property
- Favorites tab, status (Available / Reserved / Sold), delete (removes the media files too)
- Profile: Google account, property count, storage used, "Cloud Backup – coming soon" card, sign out

## v0.2 changes

- 22 property types in three groups (Residential, Land, Commercial); the form shows only the fields that fit the type (e.g. no bedrooms for tea land, no land size for apartments)
- Home screen chips filter by group; the filter sheet picks an exact type
- Existing data is migrated automatically (database v2: `land` becomes Bare Land, `commercial` becomes Commercial Building, `other` becomes House)
- Map pin on each property: "My location" (GPS) or "Pick on map" (drag the map under a fixed pin), shown as a mini map on the details screen with Open map and Directions (Google Maps)
- Maps use OpenStreetMap tiles through `flutter_map`, so no API key or billing account is needed. Tiles need internet; saved coordinates work offline.

Add these to `AndroidManifest.xml` (outside `<application>`) for GPS:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

## Setup (Windows, Android)

### 1. Create the Flutter project and copy these files in

```bash
flutter create --org com.thanula --platforms android,ios broker_vault
```

Replace the generated `lib/`, `pubspec.yaml` and `analysis_options.yaml` with the ones from this zip. Then run:

```bash
cd broker_vault
flutter pub get
```

The package ID will be `com.thanula.broker_vault`. Change `--org` if you want something else; you can't change it after publishing.

### 2. Firebase + Google Sign-In

1. Create a project at https://console.firebase.google.com and name it "Broker Vault".
2. Go to **Build → Authentication → Sign-in method** and enable **Google**.
3. Install the CLIs and connect the project:
   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure --platforms=android
   ```
   This generates `lib/firebase_options.dart`, which `main.dart` imports, and `android/app/google-services.json`.
4. **Add your SHA keys.** Google login fails without them (the usual error is `ApiException: 10`).
   ```bash
   cd android
   ./gradlew signingReport
   ```
   Copy the **SHA-1** and **SHA-256** of the `debug` variant into Firebase → Project settings → Your Android app → Add fingerprint. Later, add the release key and the **Play App Signing** key from Play Console the same way.
5. Download `google-services.json` again after adding the SHAs and replace the one in `android/app/`.

### 3. Android config

**`android/app/build.gradle.kts`** (or `build.gradle`):

```kotlin
android {
    defaultConfig {
        minSdk = 23          // required by firebase_auth
    }
}
```

**`android/app/src/main/AndroidManifest.xml`**: set the app label, and add this inside `<manifest>` (outside `<application>`) so call, SMS, WhatsApp and Maps links work on Android 11+:

```xml
<application android:label="Broker Vault" ...>

<queries>
    <intent>
        <action android:name="android.intent.action.DIAL" />
        <data android:scheme="tel" />
    </intent>
    <intent>
        <action android:name="android.intent.action.SENDTO" />
        <data android:scheme="smsto" />
    </intent>
    <intent>
        <action android:name="android.intent.action.VIEW" />
        <data android:scheme="https" />
    </intent>
    <intent>
        <action android:name="android.intent.action.VIEW" />
        <data android:scheme="sms" />
    </intent>
</queries>
```

Add camera permission for "Take a photo" and "Record a video":

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
```

The gallery uses Android's Photo Picker, so no storage permission is needed.

### 4. Run

```bash
flutter run
```

If `flutter pub get` reports a version conflict with your Flutter version, run `flutter pub upgrade`. Do **not** jump `google_sign_in` to 7.x without updating `auth_service.dart`, because v7 changed its API.

## Project structure

```
lib/
├── main.dart                     Firebase init, app start
├── app.dart                      Providers, theme, AuthGate (login vs home)
├── core/
│   ├── constants.dart            Property types, SL districts, limits
│   ├── theme/                    AppColors (brand palette) + ThemeData
│   └── utils/                    Price formatting, phone/WhatsApp/Maps helpers
├── data/
│   ├── db/app_database.dart      SQLite schema + migrations
│   ├── models/                   Property, PropertyMedia, PropertyFilter
│   └── repositories/             All SQL lives here
├── services/
│   ├── auth_service.dart         Google → Firebase sign-in
│   └── media_service.dart        Pick, compress, store and delete media files
├── state/
│   ├── property_list_controller.dart  Search, filters, pagination
│   └── data_changes.dart              App-wide "refresh lists" signal
├── features/
│   ├── auth/       login_screen
│   ├── home/       home_shell (bottom nav)
│   ├── listings/   listings_screen, property_card, filter_sheet
│   ├── property/   details, add/edit form, image/video viewers
│   └── profile/    profile_screen
└── widgets/common.dart           LocalImage, badges, empty state, confirm dialog
```

## Data notes

- Each user's listings are tied to their Firebase `uid`, so two Google accounts on one phone don't see each other's data.
- Media files are saved in the app's private folder under `media/<propertyId>/`. The database stores **relative** paths, which keeps the future backup/restore simple.
- Data stays until the app is uninstalled. Cloud backup (phase 2) will fix this.

## Next phases

1. App icon, splash screen (`flutter_launcher_icons`, `flutter_native_splash`), official Google sign-in button asset
2. GPS / map pin for location (`geolocator` + `flutter_map`)
3. Free local export/import backup (.zip)
4. Play Store release: privacy policy, Data Safety form, closed testing with 12 testers for 14 days
5. Paid cloud backup: Firebase Storage/Firestore + Google Play Billing
