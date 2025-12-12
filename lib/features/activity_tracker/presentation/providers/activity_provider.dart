import 'package:flutter/foundation.dart';
import '../../domain/entities/activity_entity.dart';
import '../../domain/repositories/activity_repository.dart';
import '../../data/repositories/activity_repository_impl.dart';
import '../../data/datasources/local_datasource.dart';

class ActivityProvider with ChangeNotifier {
  late ActivityRepository _repository;
  List<ActivityEntity> _activities = [];
  bool _isLoading = false;
  String? _error;

  ActivityProvider() {
    _initRepository();
  }

  Future<void> _initRepository() async {
    try {
      final dataSource = LocalDataSource();
      await dataSource.init();
      _repository = ActivityRepositoryImpl(dataSource);
      await loadActivities();
    } catch (e) {
      _error = 'Gagal menginisialisasi repository: $e';
      notifyListeners();
    }
  }

  // Getters
  List<ActivityEntity> get activities => _activities;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Filter activities by date
  List<ActivityEntity> getActivitiesByDate(DateTime date) {
    return _activities.where((activity) {
      return activity.date.year == date.year &&
             activity.date.month == date.month &&
             activity.date.day == date.day;
    }).toList();
  }

  // Get today's activities
  List<ActivityEntity> getTodayActivities() {
    final today = DateTime.now();
    return getActivitiesByDate(today);
  }

  // Load all activities
  Future<void> loadActivities() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _activities = await _repository.getAllActivities();
      // Debug: print activity ids loaded
      try {
        print('[ActivityProvider] loadActivities: loaded ${_activities.length} activities.');
        for (final a in _activities) {
          print('[ActivityProvider] activity id: ${a.id}, title: ${a.title}');
        }
      } catch (e) {
        print('[ActivityProvider] Error printing activities: $e');
      }
      // Sort by date descending (newest first)
      _activities.sort((a, b) => b.date.compareTo(a.date));
    } catch (e) {
      _error = 'Gagal memuat aktivitas: $e';
      if (kDebugMode) {
        print('Error loading activities: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add new activity
  Future<bool> addActivity(ActivityEntity activity) async {
    try {
      await _repository.addActivity(activity);
      print('[ActivityProvider] addActivity: saved ${activity.id}');
      await loadActivities(); // Reload data
      print('[ActivityProvider] addActivity: loaded ${_activities.length} activities');
      return true;
    } catch (e) {
      _error = 'Gagal menambahkan aktivitas: $e';
      if (kDebugMode) print('[ActivityProvider] addActivity error: $e');
      notifyListeners();
      return false;
    }
  }

  // Update activity
  Future<bool> updateActivity(ActivityEntity activity) async {
    try {
      await _repository.updateActivity(activity);
      await loadActivities();
      return true;
    } catch (e) {
      _error = 'Gagal memperbarui aktivitas: $e';
      notifyListeners();
      return false;
    }
  }

  // Delete activity
  Future<bool> deleteActivity(String id) async {
    try {
      await _repository.deleteActivity(id);
      await loadActivities();
      return true;
    } catch (e) {
      _error = 'Gagal menghapus aktivitas: $e';
      notifyListeners();
      return false;
    }
  }

  // Get statistics
  Future<Map<String, dynamic>> getDailyStats(DateTime date) async {
    try {
      return await _repository.getDailyStats(date);
    } catch (e) {
      return {
        'totalActivities': 0,
        'totalDuration': Duration.zero,
        'byCategory': {},
        'mostActiveHour': null,
      };
    }
  }

  Future<Map<String, dynamic>> getWeeklyStats(DateTime date) async {
    try {
      return await _repository.getWeeklyStats(date);
    } catch (e) {
      return {
        'startDate': date.subtract(Duration(days: date.weekday - 1)),
        'endDate': date.add(Duration(days: 7 - date.weekday)),
        'dailyStats': {},
        'weeklyTotal': Duration.zero,
      };
    }
  }

  Future<Map<String, dynamic>> getCategoryStats() async {
    try {
      return await _repository.getCategoryStats();
    } catch (e) {
      return {
        'totalByCategory': {},
        'percentageByCategory': {},
      };
    }
  }

  // Clear all activities
  Future<void> clearAllActivities() async {
    try {
      await _repository.clearAllActivities();
      await loadActivities();
    } catch (e) {
      _error = 'Gagal menghapus semua aktivitas: $e';
      notifyListeners();
    }
  }

  // Get categories with colors
  Map<String, int> getCategoryColors() {
    return {
      'Olahraga': 0xFF4CAF50,      // Green
      'Membaca': 0xFF2196F3,       // Blue
      'Belajar': 0xFF9C27B0,       // Purple
      'Bekerja': 0xFFFF9800,       // Orange
      'Hiburan': 0xFFE91E63,       // Pink
      'Lainnya': 0xFF795548,       // Brown
    };
  }
}