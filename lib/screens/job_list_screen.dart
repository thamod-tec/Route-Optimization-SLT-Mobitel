import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/job_provider.dart';
import '../models/job_model.dart';
import 'package:intl/intl.dart'; // ✅ for formatting dates
import '../services/location_service.dart';
import 'package:url_launcher/url_launcher.dart';

class JobListScreen extends StatefulWidget {
  const JobListScreen({Key? key}) : super(key: key);

  @override
  State<JobListScreen> createState() => _JobListScreenState();
}

class _JobListScreenState extends State<JobListScreen> {
  Future<void> _openDirectionsToClosestJob() async {
    try {
      final locationService = LocationService();
      final currentPosition = await locationService.getCurrentLocation();

      if (currentPosition == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not get your current location')),
        );
        return;
      }

      // Find closest job
      final closest = await locationService.findClosestLocation();

      if (closest == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not find closest location')),
        );
        return;
      }

      // Open Google Maps with directions
      final String googleMapsUrl =
          'https://www.google.com/maps/dir/?api=1&origin=${currentPosition.latitude},${currentPosition.longitude}&destination=${closest.latitude},${closest.longitude}&travelmode=driving';

      final Uri uri = Uri.parse(googleMapsUrl);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Google Maps')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context);
    final jobs = jobProvider.getAllJobs();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job List'),
        backgroundColor: Colors.blueAccent,
        actions: [
          Tooltip(
            message: 'Navigate to closest job',
            child: IconButton(
              icon: const Icon(Icons.navigation),
              onPressed: _openDirectionsToClosestJob,
            ),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: jobs.length,
        itemBuilder: (context, index) {
          final job = jobs[index];
          final priorityString = job.priority.toString().split('.').last;
          final priorityColor = _getPriorityColor(job.priority);
          final ageText = _formatJobAge(job.receivedAt);

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            elevation: 3,
            child: ListTile(
              title: Text(
                job.problem,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Location: ${job.location}'),
                  Text(
                    'Priority: $priorityString',
                    style: TextStyle(
                      color: priorityColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Received: $ageText',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
            ),
          );
        },
      ),
    );
  }

  // ✅ Function to map priority to color
  Color _getPriorityColor(JobPriority priority) {
    switch (priority) {
      case JobPriority.high:
        return Colors.red;
      case JobPriority.mediumHigh:
        return Colors.orangeAccent;
      case JobPriority.medium:
        return Colors.orange;
      case JobPriority.mediumLow:
        return Colors.lightBlue;
      case JobPriority.low:
        return Colors.green;
    }
  }

  // ✅ Function to format job "age" display
  String _formatJobAge(DateTime receivedAt) {
    final duration = DateTime.now().difference(receivedAt);

    if (duration.inDays > 0) {
      return '${duration.inDays} day${duration.inDays > 1 ? 's' : ''} ago';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} hour${duration.inHours > 1 ? 's' : ''} ago';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes} minute${duration.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}
