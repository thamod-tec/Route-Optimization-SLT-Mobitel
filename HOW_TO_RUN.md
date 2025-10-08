# How to Run This Flutter App

## Important Note

**This is a Flutter mobile application that cannot be run directly in Replit.** You need to download these files and run them on your local machine with Flutter installed.

## Steps to Run on Your Computer

### 1. Download the Project
Download all the files from this Replit to your local computer.

### 2. Install Flutter
- Go to https://docs.flutter.dev/get-started/install
- Follow the installation guide for your operating system (Windows, Mac, or Linux)
- Add Flutter to your system PATH

### 3. Verify Flutter Installation
Open terminal/command prompt and run:
```bash
flutter doctor
```

### 4. Install Project Dependencies
Navigate to the project folder in terminal and run:
```bash
flutter pub get
```

### 5. Add Google Maps API Key

**IMPORTANT:** You must get a Google Maps API key before the app will work.

#### Get Your API Key:
1. Visit https://console.cloud.google.com/
2. Create a new project
3. Enable these APIs:
   - Maps SDK for Android
   - Maps SDK for iOS  
   - Directions API
4. Create an API Key under Credentials

#### Add the Key:
- **Android:** Edit `android/app/src/main/AndroidManifest.xml`
  - Replace `YOUR_GOOGLE_MAPS_API_KEY_HERE` with your key
  
- **iOS:** Edit `ios/Runner/AppDelegate.swift`
  - Replace `YOUR_GOOGLE_MAPS_API_KEY_HERE` with your key

### 6. Connect a Device or Emulator

#### Option A: Physical Device
- Android: Enable USB debugging and connect via USB
- iOS: Connect iPhone and trust computer

#### Option B: Emulator
- Android: Use Android Studio to create an emulator
- iOS: Use Xcode to run iOS Simulator (Mac only)

### 7. Run the App
```bash
flutter run
```

### 8. Build APK (Optional)
To build a standalone Android APK:
```bash
flutter build apk --release
```
Find the APK at: `build/app/outputs/flutter-apk/app-release.apk`

## Login Credentials

### Technician Account
- Username: `technician1`
- Password: (any password)
- User Type: Technician

### Supervisor Account  
- Username: `supervisor1`
- Password: (any password)
- User Type: Supervisor

## Features

✅ Login/Signup for technicians and supervisors  
✅ Interactive map with 10 dummy jobs at Sri Lankan locations  
✅ Priority-based colored job markers (5 levels)  
✅ AI route optimization algorithm  
✅ Job completion tracking with timestamps  
✅ Real-time supervisor dashboard  
✅ Performance analytics  
✅ Beautiful Material Design 3 UI  

## Need Help?

See `SETUP_GUIDE.md` for detailed setup instructions and troubleshooting.
