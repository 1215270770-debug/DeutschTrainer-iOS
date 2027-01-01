# DeutschTrainer Expo

This branch is a first Expo / React Native preview shell for iPhone.

## Preview with Expo Snack (iPhone only)

1. Open https://snack.expo.dev in Safari.
2. Create a new Snack.
3. Replace `App.js` with the contents of this file:
   https://raw.githubusercontent.com/1215270770-debug/DeutschTrainer-iOS/expo-migration/App.js
4. In Snack, add dependency `react-native-webview` (Expo Go includes this module).
5. Open Expo Go and run the Snack. On one iPhone, use Snack's share/open link or Expo Go's project list.

## What this version does

- Opens the existing German-learning website inside a native React Native WebView.
- Preserves the existing web app's current functions while we migrate screens to native React Native components.
- Adds reload and back controls.

## Important

This is a preview shell, not a fully native rewrite. The website must be reachable at https://victordeutsch.netlify.app.
Expo Go is for preview/testing; a standalone iOS app requires a separate build and signing process.
