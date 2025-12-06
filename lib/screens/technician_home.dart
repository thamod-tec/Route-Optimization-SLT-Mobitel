import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../providers/auth_provider.dart';
import '../providers/job_provider.dart';
import '../models/job_model.dart';
import '../widgets/job_map_view.dart';
import '../widgets/completed_jobs_list.dart';
import '../screens/job_list_screen.dart';

class TechnicianHome extends StatefulWidget {
  const TechnicianHome({super.key});

  @override
  State<TechnicianHome> createState() => _TechnicianHomeState();
}

class _TechnicianHomeState extends State<TechnicianHome> {
  int _currentIndex = 0;
  Position? _currentPosition;
  bool _locationPermissionGranted = false;
  late final LocationSettings _locationSettings;

  @override
  void initState() {
    super.initState();
    _locationSettings = const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );
    _initializeLocation();
    _assignJobsToTechnician();
  }

  Future<void> _initializeLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        _locationPermissionGranted = true;

        // ✅ Get initial live position
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        setState(() {
          _currentPosition = position;
        });

        if (mounted) {
          context.read<JobProvider>().updateCurrentPosition(position);
        }

        // ✅ Continuously update location in real time
        Geolocator.getPositionStream(locationSettings: _locationSettings)
            .listen((Position position) {
          setState(() {
            _currentPosition = position;
          });
          if (mounted) {
            context.read<JobProvider>().updateCurrentPosition(position);
          }
        });
      } else {
        // ❌ Fallback: default Sri Lanka location if permission denied
        final defaultPosition = Position(
          latitude: 6.9271,
          longitude: 79.8612,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
        setState(() {
          _currentPosition = defaultPosition;
        });
        if (mounted) {
          context.read<JobProvider>().updateCurrentPosition(defaultPosition);
        }
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
    }
  }

  void _assignJobsToTechnician() {
    final authProvider = context.read<AuthProvider>();
    final jobProvider = context.read<JobProvider>();
    if (authProvider.currentUser != null) {
      jobProvider.assignJobsToTechnician(authProvider.currentUser!.id);
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentIndex == 0
              ? 'Job Map'
              : _currentIndex == 1
              ? 'Completed Jobs'
              : 'Job List',
        ),
        actions: [
          // 🔹 Logout button stays in the AppBar
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _currentPosition == null
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
        index: _currentIndex,
        children: [
          // 🗺️ Map View
          JobMapView(
            currentPosition: _currentPosition!,
            technicianId: authProvider.currentUser!.id,
          ),
          // ✅ Completed Jobs
          CompletedJobsList(
            technicianId: authProvider.currentUser!.id,
          ),
          // 📋 Job List
          const JobListScreen(),
        ],
      ),
      // ✅ Updated Bottom Navigation Bar
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.map), label: 'Map'),
          NavigationDestination(icon: Icon(Icons.check_circle), label: 'Completed'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Job List'),
        ],
      ),
    );
  }
}
