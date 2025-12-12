import '../entities/activity_entity.dart';

abstract class ActivityRepository {
  // CRUD Operations
  Future<void> addActivity(ActivityEntity activity);
  Future<List<ActivityEntity>> getAllActivities();
  Future<List<ActivityEntity>> getActivitiesByDate(DateTime date);
  Future<List<ActivityEntity>> getActivitiesByCategory(String category);
  Future<void> updateActivity(ActivityEntity activity);
  Future<void> deleteActivity(String id);
  
  // Statistics
  Future<Map<String, dynamic>> getDailyStats(DateTime date);
  Future<Map<String, dynamic>> getWeeklyStats(DateTime date);
  Future<Map<String, dynamic>> getCategoryStats();
  
  // Utility
  Future<void> clearAllActivities();
}