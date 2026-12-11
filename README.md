# Taste Bud

## Student information

- **Name:** Your Mahato Shiv Chandra 
- **Student ID:** 2024791050
- **App name:** Taste Bud
- **Flutter version:** Run `flutter --version` and write the version here.

## About the app

Taste Bud is a beginner-friendly recipe app. It uses TheMealDB to browse recipe
categories, search for meals, and show ingredients and cooking instructions.
Favorite recipes are saved on the device with `shared_preferences`.

## Run the app

1. Install Flutter and an Android emulator or connect an Android phone.
2. Open a terminal in the project folder.
3. Run `flutter pub get` to download the packages.
4. Run `flutter run` to build and open the app.

The Android app needs the `INTERNET` permission to contact TheMealDB. The
permission is declared in `android/app/src/main/AndroidManifest.xml`.

## About dialog photo

Put your photo at `assets/profile.jpg`, then add these lines under the existing
`flutter:` section in `pubspec.yaml`:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/profile.jpg
```

Keep the indentation exactly as shown. Run `flutter pub get`, then stop and
restart the app so Flutter bundles the new image.

## Screenshots

Save screenshots in a `screenshots` folder and replace these placeholders:

### Home

![Home screen](screenshots/home.png)

### Meal details

![Meal detail screen](screenshots/meal-detail.png)

### Favorites

![Favorites screen](screenshots/favorites.png)

## Extensions I would like to add

- [ ] Random meal button
- [ ] Filter recipes by area or ingredient
- [ ] Open a recipe video when a YouTube link exists
- [ ] Add a light and dark theme switch
- [ ] Add a shopping list based on recipe ingredients
