import 'package:hive/hive.dart';

part 'activity_model.g.dart';

@HiveType(typeId: 0)
class ActivityModel {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String title;
  
  @HiveField(2)
  final String category;
  
  @HiveField(3)
  final DateTime startTime;
  
  @HiveField(4)
  DateTime? endTime;
  
  @HiveField(5)
  final int durationInSeconds;
  
  @HiveField(6)
  final String? notes;
  
  @HiveField(7)
  final DateTime date;

  ActivityModel({
    required this.id,
    required this.title,
    required this.category,
    required this.startTime,
    this.endTime,
    required this.durationInSeconds,
    this.notes,
    required this.date,
  });

  // Factory method untuk membuat dari Map (optional)
  factory ActivityModel.fromMap(Map<String, dynamic> map) {
    return ActivityModel(
      id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: map['title'] ?? '',
      category: map['category'] ?? 'Lainnya',
      startTime: DateTime.parse(map['startTime']),
      endTime: map['endTime'] != null ? DateTime.parse(map['endTime']) : null,
      durationInSeconds: map['durationInSeconds'] ?? 0,
      notes: map['notes'],
      date: DateTime.parse(map['date']),
    );
  }

  // Convert to Map (optional)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'durationInSeconds': durationInSeconds,
      'notes': notes,
      'date': date.toIso8601String(),
    };
  }
}