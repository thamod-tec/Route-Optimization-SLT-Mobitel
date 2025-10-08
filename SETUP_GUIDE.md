# Setup Guide - SmartRoute Flutter App

## Quick Setup Steps

### 1. Install Flutter
If you don't have Flutter installed:
- Visit https://docs.flutter.dev/get-started/install
- Download Flutter SDK for your operating system
- Add Flutter to your PATH

### 2. Verify Flutter Installation
```bash
flutter doctor
```
This will show you what needs to be installed.

### 3. Install Dependencies
Navigate to the project folder and run:
```bash
flutter pub get
```

### 4. Configure Google Maps API Key

#### Get API Key:
1. Go to https://console.cloud.google.com/
2. Create a new project
3. Enable these APIs:
   - Maps SDK for Android
   - Maps SDK for iOS
   - Directions API
4. Go to "Credentials" and create an API Key

#### Add API Key to Android:
1. Open `android/app/src/main/AndroidManifest.xml`
2. Find line with `YOUR_GOOGLE_MAPS_API_KEY_HERE`
3. Replace it with your actual API key

#### Add API Key to iOS:
1. Open `ios/Runner/AppDelegate.swift`
2. Find line with `YOUR_GOOGLE_MAPS_API_KEY_HERE`
3. Replace it with your actual API key

### 5. Run the App

#### For Android:
```bash
flutter run
```

#### For iOS (Mac only):
```bash
cd ios
pod install
cd ..
flutter run
```

#### For specific device:
```bash
flutter devices  # List available devices
flutter run -d <device_id>
```

### 6. Build APK (Android)
```bash
flutter build apk --release
```
The APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

### 7. Build for iOS (Mac only)
```bash
flutter build ios --release
```

## Test Accounts

### Technician
- Username: `technician1`
- Password: any password
- Type: Select "Technician"

### Supervisor
- Username: `supervisor1`
- Password: any password
- Type: Select "Supervisor"

## Troubleshooting

### Location Permission Issues
- Make sure to grant location permissions when prompted
- On Android: Settings > Apps > SmartRoute > Permissions > Location
- On iOS: Settings > SmartRoute > Location

### Maps Not Showing
- Verify Google Maps API key is correctly added
- Ensure billing is enabled in Google Cloud Console
- Check API restrictions are not blocking the key

### Build Errors
```bash
flutter clean
flutter pub get
flutter run
```

### Gradle Issues (Android)
```bash
cd android
./gradlew clean
cd ..
flutter run
```

## Features to Test

1. **Login/Signup** - Create technician and supervisor accounts
2. **Technician Map** - View jobs on map with colored markers
3. **Job Details** - Click markers to see job information
4. **Complete Jobs** - Mark jobs as complete
5. **Route Optimization** - See next optimal job after completing current
6. **Supervisor Dashboard** - View all technicians and their progress
7. **Analytics** - Check performance metrics

## Project Structure

- `lib/main.dart` - App entry point
- `lib/models/` - Data models
- `lib/providers/` - State management
- `lib/screens/` - Main screens
- `lib/widgets/` - Reusable components
- `android/` - Android configuration
- `ios/` - iOS configuration

## Need Help?

- Flutter Documentation: https://docs.flutter.dev/
- Google Maps Flutter: https://pub.dev/packages/google_maps_flutter
- Provider Pattern: https://pub.dev/packages/provider
