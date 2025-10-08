# SmartRoute - AI Route Optimization for Telecom Technicians

A Flutter mobile application for optimizing routes for telecom technicians in Sri Lanka with real-time job tracking and supervisor dashboard.

## Features

### For Technicians
- 📍 Interactive map with job locations marked by priority-based colored pins
- 🎯 AI-powered route optimization considering job priority and proximity
- ✅ Job completion tracking with timestamps
- 📊 Completed jobs history
- 🗺️ Real-time route updates after each job completion

### For Supervisors
- 👥 Dashboard with real-time view of all technicians
- 📈 Performance analytics and metrics
- 📊 Job completion tracking
- 📉 Priority-based job breakdown
- 🔄 Real-time synchronization

## Setup Instructions

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Android Studio / Xcode
- Google Maps API Key

### Installation Steps

1. **Clone the repository**
   ```bash
   cd your-project-folder
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Google Maps API Key**

   **For Android:**
   - Open `android/app/src/main/AndroidManifest.xml`
   - Replace `YOUR_GOOGLE_MAPS_API_KEY_HERE` with your actual Google Maps API key

   **For iOS:**
   - Open `ios/Runner/AppDelegate.swift`
   - Add your Google Maps API key

4. **Run the app**
   ```bash
   flutter run
   ```

## Getting Google Maps API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the following APIs:
   - Maps SDK for Android
   - Maps SDK for iOS
   - Directions API (for route optimization)
4. Create credentials (API Key)
5. Copy the API key and add it to the configuration files

## Default Credentials

### Technician Login
- Username: `technician1`
- Password: (any password)
- User Type: Technician

### Supervisor Login
- Username: `supervisor1`
- Password: (any password)
- User Type: Supervisor

You can also create new accounts using the Sign Up feature.

## Job Priority Levels

The app uses 5 priority levels for jobs:
1. **High Priority** (Red marker) - Urgent jobs requiring immediate attention
2. **Medium-High Priority** (Orange marker) - Important jobs
3. **Medium Priority** (Yellow marker) - Standard jobs
4. **Medium-Low Priority** (Light Blue marker) - Lower priority jobs
5. **Low Priority** (Green marker) - Non-urgent jobs

## Route Optimization Algorithm

The app uses a custom AI algorithm that:
- Calculates distance to all pending jobs from current location
- Weights the distance by priority level (higher priority = lower weight)
- Selects the optimal next job based on the weighted score
- Updates the route dynamically after each job completion

## Technologies Used

- **Flutter** - Cross-platform mobile framework
- **Google Maps Flutter** - Map integration
- **Provider** - State management
- **Geolocator** - Location services
- **SharedPreferences** - Local data persistence

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── user_model.dart
│   └── job_model.dart
├── providers/                # State management
│   ├── auth_provider.dart
│   └── job_provider.dart
├── screens/                  # App screens
│   ├── login_screen.dart
│   ├── technician_home.dart
│   └── supervisor_home.dart
└── widgets/                  # Reusable widgets
    ├── job_map_view.dart
    ├── completed_jobs_list.dart
    ├── supervisor_dashboard.dart
    └── analytics_view.dart
```

## Dummy Jobs (Sri Lankan Locations)

The app includes 10 pre-configured jobs at various locations in Colombo area:
- Galle Road, Colombo 03
- Kandy Road, Kadawatha
- Negombo Road, Wattala
- Rajagiriya, Colombo
- Dehiwala Junction
- Fort, Colombo 01
- Moratuwa University Area
- Nugegoda Town
- Maharagama
- Kotte, Sri Jayawardenepura

## Future Enhancements

- Integration with real-time traffic data
- Advanced analytics with fuel consumption estimates
- GPS tracking for real-time technician locations
- Push notifications for job assignments
- Database integration for dynamic job management
- Multi-area supervisor management

## License

This project is for educational and demonstration purposes.
