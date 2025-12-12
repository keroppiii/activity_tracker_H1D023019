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

  
  List<ActivityEntity> get activities => _activities;
  bool get isLoading => _isLoading;
  String? get error => _error;

 
  List<ActivityEntity> getActivitiesByDate(DateTime date) {
    return _activities.where((activity) {
      return activity.date.year == date.year &&
             activity.date.month == date.month &&
             activity.date.day == date.day;
    }).toList();
  }

  
  List<ActivityEntity> getTodayActivities() {
    final today = DateTime.now();
    return getActivitiesByDate(today);
  }


  Future<void> loadActivities() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _activities = await _repository.getAllActivities();
     
      try {
        print('[ActivityProvider] loadActivities: loaded ${_activities.length} activities.');
        for (final a in _activities) {
          print('[ActivityProvider] activity id: ${a.id}, title: ${a.title}');
        }
      } catch (e) {
        print('[ActivityProvider] Error printing activities: $e');
      }
   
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


  Future<bool> addActivity(ActivityEntity activity) async {
    try {
      await _repository.addActivity(activity);
      print('[ActivityProvider] addActivity: saved ${activity.id}');
      await loadActivities(); 
      print('[ActivityProvider] addActivity: loaded ${_activities.length} activities');
      return true;
    } catch (e) {
      _error = 'Gagal menambahkan aktivitas: $e';
      if (kDebugMode) print('[ActivityProvider] addActivity error: $e');
      notifyListeners();
      return false;
    }
  }

  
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

 
  Future<void> clearAllActivities() async {
    try {
      await _repository.clearAllActivities();
      await loadActivities();
    } catch (e) {
      _error = 'Gagal menghapus semua aktivitas: $e';
      notifyListeners();
    }
  }

 
  Map<String, int> getCategoryColors() {
    return {
      'Olahraga': 0xFF4CAF50,      
      'Membaca': 0xFF2196F3,       
      'Belajar': 0xFF9C27B0,       
      'Bekerja': 0xFFFF9800,       
      'Hiburan': 0xFFE91E63,       
      'Lainnya': 0xFF795548,       
    };
  }
}