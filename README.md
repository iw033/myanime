# MyAnime

A Flutter anime app on the real Kitsu API: pagination, search, login / sign up and per-user favourites.

Packages: `dio`, `go_router`, `shared_preferences` (nothing else).

## Project structure

```
lib/
  core/       api_client.dart (the ONE Dio), api_exception.dart (clear errors)
  models/     anime.dart (null-safe model)
  services/   anime_service.dart, auth_service.dart, favourites_service.dart
  pages/      login_page.dart, home_page.dart, fav_page.dart
  widgets/    anime_card.dart, app_drawer.dart
  router.dart, main.dart
```

## Screenshots

| Login | Home | Search (no results) |
|---|---|---|
| ![login](screenshots/login.png) | ![home](screenshots/home.png) | ![no results](screenshots/no_results.png) |

| Favourites | Empty favourites | No internet + Retry |
|---|---|---|
| ![fav](screenshots/fav.png) | ![empty](screenshots/fav_empty.png) | ![offline](screenshots/offline.png) |

## A6: The release build

**What was missing:** the `INTERNET` permission in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

**Why the debug build worked without it:** Flutter adds this permission automatically in the *debug* (and *profile*) manifest, `android/app/src/debug/AndroidManifest.xml`, because the Flutter tools need the network for hot reload and debugging. The *release* build only uses the main manifest. Without the permission, Android blocks every network call, so the app shows "No internet connection". After adding the line, `flutter build apk` loads data.

## Part C: Spot the problem

**1. Test 1 (`context.go`): why was the heart on Home updated?**
`context.go` replaces the whole stack. When we left Home, its State was disposed, and `go("/home")` created a brand new Home. The console printed `Home: initState` again, so Home reloaded the favourites from shared_preferences and the heart was correct.

**2. Test 2 (`push` / `pop`): why is the heart still filled?**
`push` puts Favourites on TOP of Home; Home stays alive underneath with its old State. `pop` just removes the top page: Home is not rebuilt from scratch, `initState` is NOT called (the console shows nothing new), so Home keeps its old `_favIds` copy.

**3. Which screen is right?**
The Favourites page (and shared_preferences) have the correct data. Home shows an old copy it loaded earlier.

**4. How to fix Test 2 with what we know?**
Wait for the pushed page to close, then reload on Home:

```dart
await context.push('/fav');
if (!mounted) return;
_loadFavourites();
```

It works, but it is ugly: every page that can change favourites needs us to remember to reload after it, we re-read the storage every time even when nothing changed, and the two pages are tied to each other.

**5. With 10 screens showing favourites?**
No. Every screen has its own copy, so after any change we would have to tell the other 9 screens (callbacks everywhere, `await push` everywhere) and it is easy to forget one. We need ONE shared source of truth that notifies all the screens by itself: this is what state management is for.

## How to run

```
flutter pub get
flutter run
flutter build apk
```
