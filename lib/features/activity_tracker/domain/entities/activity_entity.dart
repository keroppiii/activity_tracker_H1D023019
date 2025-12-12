import 'package:intl/intl.dart';

class ActivityEntity {
  final String id;
  final String title;
  final String category;
  final DateTime startTime;
  DateTime? endTime;
  final Duration duration;
  final String? notes;
  final DateTime date;

  ActivityEntity({
    required this.id,
    required this.title,
    required this.category,
    required this.startTime,
    this.endTime,
    required this.duration,
    this.notes,
    required this.date,
  });

  // Format duration untuk display
  String get formattedDuration {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  // Format waktu untuk display - PASTIKAN initializeDateFormatting() DIPANGGIL
  String get formattedTime {
    try {
      return DateFormat('HH:mm').format(startTime);
    } catch (e) {
      return '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
    }
  }

  // Format tanggal untuk display - PASTIKAN initializeDateFormatting() DIPANGGIL
  String get formattedDate {
    try {
      return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
    } catch (e) {
      // Fallback jika intl belum diinisialisasi
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  // Format tanggal singkat
  String get formattedDateShort {
    try {
      return DateFormat('dd/MM/yyyy', 'id_ID').format(date);
    } catch (e) {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  // Convert to Model
  Map<String, dynamic> toModel() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'durationInSeconds': duration.inSeconds,
      'notes': notes,
      'date': date.toIso8601String(),
    };
  }

  // Factory method from Model
  factory ActivityEntity.fromModel(Map<String, dynamic> map) {
    return ActivityEntity(
      id: map['id'],
      title: map['title'],
      category: map['category'],
      startTime: DateTime.parse(map['startTime']),
      endTime: map['endTime'] != null ? DateTime.parse(map['endTime']) : null,
      duration: Duration(seconds: map['durationInSeconds']),
      notes: map['notes'],
      date: DateTime.parse(map['date']),
    );
  }
}