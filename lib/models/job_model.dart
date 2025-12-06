import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Job Priority Levels
enum JobPriority { high, mediumHigh, medium, mediumLow, low }

/// Job Status Types
enum JobStatus { pending, inProgress, completed }

/// Job Model Class
class Job {
  final String id;
  final String problem;
  final String location;
  final LatLng coordinates;
  final JobPriority priority;
  final DateTime receivedAt; // ✅ When the job was received
  JobStatus status;
  String? technicianId;
  DateTime? completedAt;
  int? orderCompleted;
  bool isSkipped; // ✅ new field to mark skipped jobs

  Job({
    required this.id,
    required this.problem,
    required this.location,
    required this.coordinates,
    required this.priority,
    required this.receivedAt,
    this.status = JobStatus.pending,
    this.technicianId,
    this.completedAt,
    this.orderCompleted,
    this.isSkipped = false, // ✅ default to false
  });

  /// Convert job priority enum to integer value (lower = higher priority)
  int get priorityLevel {
    switch (priority) {
      case JobPriority.high:
        return 1;
      case JobPriority.mediumHigh:
        return 2;
      case JobPriority.medium:
        return 3;
      case JobPriority.mediumLow:
        return 4;
      case JobPriority.low:
        return 5;
    }
  }

  /// Human-readable priority label
  String get priorityString {
    switch (priority) {
      case JobPriority.high:
        return 'High Priority';
      case JobPriority.mediumHigh:
        return 'Medium-High Priority';
      case JobPriority.medium:
        return 'Medium Priority';
      case JobPriority.mediumLow:
        return 'Medium-Low Priority';
      case JobPriority.low:
        return 'Low Priority';
    }
  }

  /// Convert job object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'problem': problem,
      'location': location,
      'latitude': coordinates.latitude,
      'longitude': coordinates.longitude,
      'priority': priority.toString(),
      'status': status.toString(),
      'technicianId': technicianId,
      'completedAt': completedAt?.toIso8601String(),
      'orderCompleted': orderCompleted,
      'receivedAt': receivedAt.toIso8601String(),
      'isSkipped': isSkipped, // ✅ include skipped status in JSON
    };
  }

  /// Create job object from JSON
  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'],
      problem: json['problem'],
      location: json['location'],
      coordinates: LatLng(json['latitude'], json['longitude']),
      priority: JobPriority.values.firstWhere(
            (e) => e.toString() == json['priority'],
      ),
      status: JobStatus.values.firstWhere(
            (e) => e.toString() == json['status'],
        orElse: () => JobStatus.pending,
      ),
      technicianId: json['technicianId'],
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      orderCompleted: json['orderCompleted'],
      receivedAt: json['receivedAt'] != null
          ? DateTime.parse(json['receivedAt'])
          : DateTime.now(),
      isSkipped: json['isSkipped'] ?? false, // ✅ safely read skip flag
    );
  }

  /// Copy job with optional new fields
  Job copyWith({
    String? id,
    String? problem,
    String? location,
    LatLng? coordinates,
    JobPriority? priority,
    JobStatus? status,
    String? technicianId,
    DateTime? completedAt,
    int? orderCompleted,
    DateTime? receivedAt,
    bool? isSkipped, // ✅ allow update
  }) {
    return Job(
      id: id ?? this.id,
      problem: problem ?? this.problem,
      location: location ?? this.location,
      coordinates: coordinates ?? this.coordinates,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      technicianId: technicianId ?? this.technicianId,
      completedAt: completedAt ?? this.completedAt,
      orderCompleted: orderCompleted ?? this.orderCompleted,
      receivedAt: receivedAt ?? this.receivedAt,
      isSkipped: isSkipped ?? this.isSkipped, // ✅ preserve skip status
    );
  }
}

