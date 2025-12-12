import 'package:hive/hive.dart';
import '../models/activity_model.dart';

class LocalDataSource {
  static const String _boxName = 'activities_box';
  late Box<ActivityModel> _box;

  // Initialize Hive box
  Future<void> init() async {
    if (!Hive.isAdapterRegistered(0)) {
      print('[LocalDataSource] Warning: ActivityModel adapter is not registered.');
    }
    _box = await Hive.openBox<ActivityModel>(_boxName);
    print('[LocalDataSource] Hive box opened: ${_box.name}, length: ${_box.length}');
  }

  // Add activity
  Future<void> addActivity(ActivityModel activity) async {
    await _box.put(activity.id, activity);
    await _box.flush();
    // Debug: print box length and item added
    try {
      final len = _box.length;
      print('[LocalDataSource] Activity added. box length: $len');
      final saved = _box.get(activity.id);
      print('[LocalDataSource] Saved item (id=${activity.id}): $saved');
    } catch (e) {
      print('[LocalDataSource] Error printing box contents: $e');
    }
  }

  // Get all activities
  Future<List<ActivityModel>> getAllActivities() async {
    final list = _box.values.toList();
    try {
      print('[LocalDataSource] getAllActivities returned ${list.length} items.');
    } catch (e) {
      print('[LocalDataSource] Error printing getAllActivities output: $e');
    }
    return list;
  }

  // Get activities by date
  Future<List<ActivityModel>> getActivitiesByDate(DateTime date) async {
    final allActivities = _box.values.toList();
    return allActivities.where((activity) {
      return activity.date.year == date.year &&
             activity.date.month == date.month &&
             activity.date.day == date.day;
    }).toList();
  }

  // Get activities by category
  Future<List<ActivityModel>> getActivitiesByCategory(String category) async {
    final allActivities = _box.values.toList();
    return allActivities
        .where((activity) => activity.category == category)
        .toList();
  }

  // Update activity
  Future<void> updateActivity(ActivityModel activity) async {
    await _box.put(activity.id, activity);
    await _box.flush();
    try {
      print('[LocalDataSource] updateActivity: updated ${activity.id}, new length: ${_box.length}');
    } catch (e) {
      print('[LocalDataSource] Error printing box after update: $e');
    }
  }

  // Delete activity
  Future<void> deleteActivity(String id) async {
    await _box.delete(id);
    await _box.flush();
    try {
      print('[LocalDataSource] Deleted activity with id: $id, new length: ${_box.length}');
    } catch (e) {
      print('[LocalDataSource] Error printing box after delete: $e');
    }
  }

  // Clear all activities
  Future<void> clearAll() async {
    await _box.clear();
  }

  // Close box
  Future<void> close() async {
    await _box.close();
  }
}