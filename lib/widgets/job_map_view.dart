import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:intl/intl.dart';
import '../providers/job_provider.dart';
import '../models/job_model.dart';

class JobMapView extends StatefulWidget {
  final Position currentPosition;
  final String technicianId;

  const JobMapView({
    super.key,
    required this.currentPosition,
    required this.technicianId,
  });

  @override
  State<JobMapView> createState() => _JobMapViewState();
}

class _JobMapViewState extends State<JobMapView> {
  GoogleMapController? _mapController;
  Job? _selectedJob;
  Job? _nextJob;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  LatLng? _currentLocation;

  // ⭐ ADDED — store rejected job IDs
  Set<String> _rejectedJobs = {};

  @override
  void initState() {
    super.initState();
    _currentLocation = LatLng(
        widget.currentPosition.latitude, widget.currentPosition.longitude);
    _updateNextJob();
  }

  void _updateNextJob() {
    final jobProvider = context.read<JobProvider>();

    if (_currentLocation == null) return;

    // Try provider's recommended next job first
    Job? candidate =
        jobProvider.getNextOptimalJob(widget.technicianId, _currentLocation!);

    // If the provider returned a job that was rejected, ignore it
    if (candidate != null && _rejectedJobs.contains(candidate.id)) {
      candidate = null;
    }

    // If provider didn't return anything usable, scan all jobs and pick the first non-rejected, non-completed one
    if (candidate == null) {
      final jobs = jobProvider.getJobsForTechnician(widget.technicianId);
      for (final job in jobs) {
        if (!_rejectedJobs.contains(job.id) &&
            job.status != JobStatus.completed) {
          candidate = job;
          break;
        }
      }
    }

    _nextJob = candidate;

    _updateMarkers();
    if (_nextJob != null) {
      _drawRoute(_currentLocation!, _nextJob!.coordinates);
    } else {
      // If no next job, clear any existing route
      setState(() {
        _polylines.clear();
      });
    }
  }

  Color _getMarkerColor(Job job) {
    if (job.status == JobStatus.completed) {
      return Colors.grey;
    }

    switch (job.priority) {
      case JobPriority.high:
        return Colors.red;
      case JobPriority.mediumHigh:
        return Colors.orange;
      case JobPriority.medium:
        return Colors.yellow;
      case JobPriority.mediumLow:
        return Colors.lightBlue;
      case JobPriority.low:
        return Colors.green;
    }
  }

  void _updateMarkers() {
    final jobProvider = context.read<JobProvider>();
    final jobs = jobProvider.getJobsForTechnician(widget.technicianId);

    _markers = jobs.map((job) {
      final color = _getMarkerColor(job);
      final isNext = _nextJob?.id == job.id;

      return Marker(
        markerId: MarkerId(job.id),
        position: job.coordinates,
        icon: BitmapDescriptor.defaultMarkerWithHue(
          color == Colors.red
              ? BitmapDescriptor.hueRed
              : color == Colors.orange
                  ? BitmapDescriptor.hueOrange
                  : color == Colors.yellow
                      ? BitmapDescriptor.hueYellow
                      : color == Colors.lightBlue
                          ? BitmapDescriptor.hueAzure
                          : color == Colors.green
                              ? BitmapDescriptor.hueGreen
                              : BitmapDescriptor.hueViolet,
        ),
        onTap: () => _onMarkerTapped(job),
        infoWindow: InfoWindow(
          title: job.location,
          snippet: isNext ? 'Next Job' : job.priorityString,
        ),
      );
    }).toSet();

    if (_currentLocation != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: _currentLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'You are here'),
        ),
      );
    }

    setState(() {});
  }

  void _onMarkerTapped(Job job) {
    setState(() {
      _selectedJob = job;
    });
    _showJobDetails(job);
  }

  void _showJobDetails(Job job) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _getMarkerColor(job).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.location_on,
                        color: _getMarkerColor(job),
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            job.location,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Chip(
                            label: Text(job.priorityString),
                            backgroundColor:
                                _getMarkerColor(job).withOpacity(0.2),
                            labelStyle: TextStyle(
                              color: _getMarkerColor(job),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Text(
                  'Received: ${DateFormat('yyyy-MM-dd hh:mm a').format(job.receivedAt)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                ),

                const SizedBox(height: 24),

                Text(
                  'Problem Description',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),

                const SizedBox(height: 8),
                Text(job.problem, style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 24),

                // ⭐ ADDED: Accept / Reject Buttons
                if (_nextJob?.id == job.id &&
                    job.status != JobStatus.completed) ...[
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content:
                                      Text("Accepted job: ${job.location}")),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("Accept"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            // ⭐ Reject logic
                            _rejectedJobs.add(job.id);
                            Navigator.pop(context);
                            _updateNextJob();

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text("Rejected: ${job.location}")),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("Reject"),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],

                // Existing "Complete job" logic (unchanged)
                if (job.status != JobStatus.completed)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _completeJob(job);
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.check_circle),
                      label: const Text('Mark as Complete'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.grey),
                        const SizedBox(width: 12),
                        Text(
                          'Completed',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.grey,
                                  ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _completeJob(Job job) {
    final jobProvider = context.read<JobProvider>();
    jobProvider.completeJob(job.id);

    setState(() {
      _currentLocation = job.coordinates;
      _selectedJob = null;
      _polylines.clear();
    });

    _updateNextJob();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Job completed: ${job.location}'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _drawRoute(LatLng start, LatLng end) {
    final polylinePoints = [start, end];

    setState(() {
      _polylines = {
        Polyline(
          polylineId: const PolylineId('route'),
          points: polylinePoints,
          color: Colors.blue,
          width: 5,
        ),
      };
    });
  }

  Future<void> _refreshCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final newLatLng = LatLng(position.latitude, position.longitude);

      setState(() {
        _currentLocation = newLatLng;
      });

      _mapController?.animateCamera(CameraUpdate.newLatLng(newLatLng));

      if (mounted) {
        context.read<JobProvider>().updateCurrentPosition(position);
      }

      _updateNextJob();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location refreshed!')),
      );
    } catch (e) {
      debugPrint('Error refreshing location: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to refresh location: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<JobProvider>(
      builder: (context, jobProvider, _) {
        return Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _currentLocation ?? const LatLng(6.9271, 79.8612),
                zoom: 12,
              ),
              markers: _markers,
              polylines: _polylines,
              onMapCreated: (controller) {
                _mapController = controller;
              },
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              mapType: MapType.normal,
            ),
            if (_nextJob != null)
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.navigation,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Next Optimal Job',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(_nextJob!.location,
                            style: Theme.of(context).textTheme.bodyLarge),
                        Text(
                          _nextJob!.priorityString,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: _getMarkerColor(_nextJob!),
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Received: ${DateFormat('yyyy-MM-dd hh:mm a').format(_nextJob!.receivedAt)}',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[700],
                                    fontStyle: FontStyle.italic,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton(
                backgroundColor: Colors.blueAccent,
                onPressed: _refreshCurrentLocation,
                child: const Icon(Icons.my_location, color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
