# Taste Bud

## Student information

- **Name:** Mahato Shiv Chandra
- **Student ID:** 2024791050
- **App name:** Taste Bud
- **Flutter version:** Flutter 3.41.6 • channel stable • https://github.com/flutter/flutter.git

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

## Screenshots

### Home

![Home screen](assets/screenshots/home.png)

### Search

![Search screen](assets/screenshots/search.png)

### Recipe details

![Recipe detail screen](assets/screenshots/recipe_detail.png)

### Favorites

![Favorites screen](assets/screenshots/favorites.png)

## Optional extensions implemented

- **Random meal:** a button on the Home screen opens a random recipe.
- **Dark mode:** a switch in the app bar changes the theme, and the choice is
  saved on the device.
- **Pull-to-refresh:** pull down on the Home grid or a meal list to load it again.

## AI assistance

I used Claude (an AI tool) for help in some places:

- Fixing the meal list screen and completing the About dialog
- Moving the error message and Retry button into a shared widget
- Improving the search messages and adding pull-to-refresh
- Writing the tests and editing this README

The commits Claude helped with are labeled in the commit history.
