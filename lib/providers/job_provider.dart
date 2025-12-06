import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:math';
import '../models/job_model.dart';

class JobProvider with ChangeNotifier {
  final List<Job> _allJobs = [];
  Position? _currentPosition;

  List<Job> get allJobs => _allJobs;
  Position? get currentPosition => _currentPosition;

  JobProvider() {
    _initializeDummyJobs();
  }

  void _initializeDummyJobs() {
    final now = DateTime.now();

    _allJobs.addAll([
      Job(
        id: 'job-1',
        problem: 'Fiber cable disconnection - Multiple customers affected',
        location: 'Galle Road, Colombo 03',
        coordinates: const LatLng(6.9271, 79.8612),
        priority: JobPriority.high,
        receivedAt: now.subtract(const Duration(hours: 5)),
      ),
      Job(
        id: 'job-2',
        problem: 'New broadband connection installation',
        location: 'Kandy Road, Kadawatha',
        coordinates: const LatLng(7.0000, 79.9500),
        priority: JobPriority.medium,
        receivedAt: now.subtract(const Duration(hours: 4, minutes: 30)),
      ),
      Job(
        id: 'job-3',
        problem: 'Router malfunction - No internet connectivity',
        location: 'Negombo Road, Wattala',
        coordinates: const LatLng(6.9897, 79.8912),
        priority: JobPriority.mediumHigh,
        receivedAt: now.subtract(const Duration(hours: 3, minutes: 20)),
      ),
      Job(
        id: 'job-4',
        problem: 'Signal strength issue in apartment complex',
        location: 'Rajagiriya, Colombo',
        coordinates: const LatLng(6.9147, 79.8900),
        priority: JobPriority.mediumLow,
        receivedAt: now.subtract(const Duration(hours: 2, minutes: 15)),
      ),
      Job(
        id: 'job-5',
        problem: 'Telephone line installation for new customer',
        location: 'Dehiwala Junction',
        coordinates: const LatLng(6.8520, 79.8650),
        priority: JobPriority.low,
        receivedAt: now.subtract(const Duration(hours: 1, minutes: 50)),
      ),
      Job(
        id: 'job-6',
        problem: 'Complete network outage - Business area',
        location: 'Fort, Colombo 01',
        coordinates: const LatLng(6.9344, 79.8428),
        priority: JobPriority.high,
        receivedAt: now.subtract(const Duration(hours: 4, minutes: 10)),
      ),
      Job(
        id: 'job-7',
        problem: 'Slow internet speed complaint',
        location: 'Moratuwa University Area',
        coordinates: const LatLng(6.7964, 79.9010),
        priority: JobPriority.medium,
        receivedAt: now.subtract(const Duration(hours: 3, minutes: 55)),
      ),
      Job(
        id: 'job-8',
        problem: 'Underground cable maintenance required',
        location: 'Nugegoda Town',
        coordinates: const LatLng(6.8649, 79.8997),
        priority: JobPriority.mediumHigh,
        receivedAt: now.subtract(const Duration(hours: 3, minutes: 40)),
      ),
      Job(
        id: 'job-9',
        problem: 'Equipment upgrade for existing customer',
        location: 'Maharagama',
        coordinates: const LatLng(6.8484, 79.9267),
        priority: JobPriority.mediumLow,
        receivedAt: now.subtract(const Duration(hours: 2, minutes: 30)),
      ),
      Job(
        id: 'job-10',
        problem: 'Intermittent connection drops',
        location: 'Kotte, Sri Jayawardenepura',
        coordinates: const LatLng(6.8905, 79.9185),
        priority: JobPriority.low,
        receivedAt: now.subtract(const Duration(hours: 2)),
      ),
    ]);
  }

  void assignJobsToTechnician(String technicianId) {
    for (var job in _allJobs) {
      if (job.technicianId == null && job.status == JobStatus.pending) {
        job.technicianId = technicianId;
      }
    }
    notifyListeners();
  }

  List<Job> getJobsForTechnician(String technicianId) {
    return _allJobs.where((job) => job.technicianId == technicianId).toList();
  }

  List<Job> getAllJobs() => _allJobs;

  List<Job> getPendingJobsForTechnician(String technicianId) {
    return _allJobs
        .where((job) =>
    job.technicianId == technicianId && job.status != JobStatus.completed)
        .toList();
  }

  List<Job> getCompletedJobsForTechnician(String technicianId) {
    return _allJobs
        .where((job) =>
    job.technicianId == technicianId && job.status == JobStatus.completed)
        .toList()
      ..sort((a, b) =>
          (b.completedAt ?? DateTime(0)).compareTo(a.completedAt ?? DateTime(0)));
  }

  double _calculateDistance(LatLng point1, LatLng point2) {
    const earthRadius = 6371;
    final lat1 = point1.latitude * pi / 180;
    final lat2 = point2.latitude * pi / 180;
    final dLat = (point2.latitude - point1.latitude) * pi / 180;
    final dLon = (point2.longitude - point1.longitude) * pi / 180;

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  // ✅ HYBRID WEIGHTED LOGIC
  Job? getNextOptimalJob(String technicianId, LatLng currentLocation) {
    final pendingJobs = getPendingJobsForTechnician(technicianId);
    if (pendingJobs.isEmpty) return null;

    Job? bestJob;
    double bestScore = double.infinity;

    for (var job in pendingJobs) {
      final distance = _calculateDistance(currentLocation, job.coordinates);

      // Convert priority to weight (lower = higher priority)
      final priorityWeight = job.priorityLevel.toDouble();

      // Age in hours (older = higher weight)
      final ageHours = DateTime.now().difference(job.receivedAt).inHours.toDouble();

      // Simulate traffic randomness (1.0 - 1.5)
      final trafficFactor = 1.0 + Random().nextDouble() * 0.5;

      // --- Weighted Hybrid Formula ---
      // Lower score = better job
      final score = (priorityWeight * 0.6) +
          (ageHours * 0.3) +
          (distance * trafficFactor * 0.1);

      if (score < bestScore) {
        bestScore = score;
        bestJob = job;
      }
    }

    return bestJob;
  }

  void completeJob(String jobId) {
    final jobIndex = _allJobs.indexWhere((job) => job.id == jobId);
    if (jobIndex != -1) {
      final completedCount = _allJobs
          .where((j) =>
      j.technicianId == _allJobs[jobIndex].technicianId &&
          j.status == JobStatus.completed)
          .length;

      _allJobs[jobIndex].status = JobStatus.completed;
      _allJobs[jobIndex].completedAt = DateTime.now();
      _allJobs[jobIndex].orderCompleted = completedCount + 1;
      notifyListeners();
    }
  }

  void updateCurrentPosition(Position position) {
    _currentPosition = position;
    notifyListeners();
  }

  Map<String, dynamic> getTechnicianStats(String technicianId) {
    final technicianJobs = getJobsForTechnician(technicianId);
    final completed =
        technicianJobs.where((j) => j.status == JobStatus.completed).length;
    final pending =
        technicianJobs.where((j) => j.status == JobStatus.pending).length;

    return {
      'total': technicianJobs.length,
      'completed': completed,
      'pending': pending,
      'completionRate': technicianJobs.isEmpty
          ? 0.0
          : (completed / technicianJobs.length) * 100,
    };
  }

  Map<String, dynamic> getAllTechniciansStats() {
    final allTechnicianIds = _allJobs
        .where((j) => j.technicianId != null)
        .map((j) => j.technicianId!)
        .toSet();

    int totalCompleted = 0;
    int totalPending = 0;

    for (var techId in allTechnicianIds) {
      final stats = getTechnicianStats(techId);
      totalCompleted += stats['completed'] as int;
      totalPending += stats['pending'] as int;
    }

    return {
      'totalJobs': _allJobs.length,
      'totalCompleted': totalCompleted,
      'totalPending': totalPending,
      'activeTechnicians': allTechnicianIds.length,
    };
  }
}




