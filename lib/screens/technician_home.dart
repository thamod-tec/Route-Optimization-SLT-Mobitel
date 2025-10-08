import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../providers/auth_provider.dart';
import '../providers/job_provider.dart';
import '../models/job_model.dart';
import '../widgets/job_map_view.dart';
import '../widgets/completed_jobs_list.dart';

class TechnicianHome extends StatefulWidget {
  const TechnicianHome({super.key});

  @override
  State<TechnicianHome> createState() => _TechnicianHomeState();
}

class _TechnicianHomeState extends State<TechnicianHome> {
  int _currentIndex = 0;
  Position? _currentPosition;
  bool _locationPermissionGranted = false;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
    _assignJobsToTechnician();
  }

  Future<void> _initializeLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final requested = await Geolocator.requestPermission();
        _locationPermissionGranted = requested == LocationPermission.whileInUse ||
            requested == LocationPermission.always;
      } else {
        _locationPermissionGranted = permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always;
      }

      if (_locationPermissionGranted) {
        final position = await Geolocator.getCurrentPosition();
        setState(() {
          _currentPosition = position;
        });
        if (mounted) {
          context.read<JobProvider>().updateCurrentPosition(position);
        }
      } else {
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
        title: Text(_currentIndex == 0 ? 'Job Map' : 'Completed Jobs'),
        actions: [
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
                JobMapView(
                  currentPosition: _currentPosition!,
                  technicianId: authProvider.currentUser!.id,
                ),
                CompletedJobsList(
                  technicianId: authProvider.currentUser!.id,
                ),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle),
            label: 'Completed',
          ),
        ],
      ),
    );
  }
}
