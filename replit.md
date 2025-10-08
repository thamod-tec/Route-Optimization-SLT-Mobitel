# SmartRoute - AI Route Optimization for Telecom Technicians

## Overview

SmartRoute is a Flutter mobile application designed for telecom technicians in Sri Lanka to optimize their daily routes using AI-powered algorithms. The system includes two user roles: technicians who receive and complete jobs, and supervisors who monitor performance and track progress in real-time. The application uses interactive maps with priority-based visual indicators, automatic route optimization, and real-time synchronization between mobile devices and a supervisor dashboard.

## User Preferences

Preferred communication style: Simple, everyday language.

## System Architecture

### Frontend Architecture
- **Framework**: Flutter (cross-platform mobile framework)
- **Platform Support**: Android and iOS
- **State Management**: Implicit state management (specific solution not documented, likely Provider, Bloc, or Riverpod)
- **UI Components**: Material Design widgets with custom map-based interfaces

### Mobile Application Structure
- **Technician Interface**: Map-based job visualization with color-coded priority pins, route optimization controls, and job completion tracking
- **Supervisor Dashboard**: Real-time monitoring interface with performance analytics, job completion metrics, and priority-based job breakdowns
- **Navigation**: Job-specific route guidance with real-time updates after completion

### Route Optimization Engine
- **Algorithm**: AI-powered route optimization considering:
  - Job priority levels (high, medium, low)
  - Geographic proximity between job locations
  - Dynamic recalculation after each job completion
- **Optimization Goals**: Minimize travel time while respecting job priorities

### Data Persistence
- **Local Storage**: Job history and completed jobs tracking with timestamps
- **Sync Mechanism**: Real-time synchronization between technician apps and supervisor dashboard
- **Storage Solution**: Not explicitly documented (likely SharedPreferences, SQLite, or Hive for local storage)

### Location Services
- **Map Provider**: Google Maps SDK for both Android and iOS
- **Location Features**: 
  - Interactive map display
  - Pin-based job location markers
  - Route visualization
  - Real-time location tracking

### User Roles and Permissions
- **Technician Role**: Access to assigned jobs, route optimization, job completion actions
- **Supervisor Role**: Read-only access to all technician data, analytics dashboard, performance monitoring

## External Dependencies

### Google Cloud Platform APIs
- **Maps SDK for Android**: Required for map rendering on Android devices
- **Maps SDK for iOS**: Required for map rendering on iOS devices  
- **Directions API**: Used for route calculation and optimization between job locations
- **API Key**: Single API key used across both platforms, configured in platform-specific manifest files

### Flutter Ecosystem
- **Flutter SDK**: Version 3.0.0 or higher required
- **Package Dependencies**: Managed via `pubspec.yaml` (specific packages not documented but likely include google_maps_flutter, geolocator, http for API calls)

### Development Tools
- **Android Studio**: For Android development and testing
- **Xcode**: For iOS development and testing (macOS required)
- **Platform SDKs**: Android SDK and iOS SDK configured through Flutter

### Configuration Files
- **Android Manifest**: `android/app/src/main/AndroidManifest.xml` - Contains Google Maps API key and Android permissions
- **iOS AppDelegate**: `ios/Runner/AppDelegate.swift` - Contains Google Maps initialization and API key