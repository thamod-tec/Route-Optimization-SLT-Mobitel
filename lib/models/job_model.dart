import 'package:google_maps_flutter/google_maps_flutter.dart';

enum JobPriority { high, mediumHigh, medium, mediumLow, low }

enum JobStatus { pending, inProgress, completed }

class Job {
  final String id;
  final String problem;
  final String location;
  final LatLng coordinates;
  final JobPriority priority;
  JobStatus status;
  String? technicianId;
  DateTime? completedAt;
  int? orderCompleted;

  Job({
    required this.id,
    required this.problem,
    required this.location,
    required this.coordinates,
    required this.priority,
    this.status = JobStatus.pending,
    this.technicianId,
    this.completedAt,
    this.orderCompleted,
  });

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
    };
  }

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
    );
  }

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
    );
  }
}
