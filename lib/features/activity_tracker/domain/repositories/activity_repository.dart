import '../entities/activity_entity.dart';

abstract class ActivityRepository {
 
  Future<void> addActivity(ActivityEntity activity);
  Future<List<ActivityEntity>> getAllActivities();
  Future<List<ActivityEntity>> getActivitiesByDate(DateTime date);
  Future<List<ActivityEntity>> getActivitiesByCategory(String category);
  Future<void> updateActivity(ActivityEntity activity);
  Future<void> deleteActivity(String id);

  Future<Map<String, dynamic>> getDailyStats(DateTime date);
  Future<Map<String, dynamic>> getWeeklyStats(DateTime date);
  Future<Map<String, dynamic>> getCategoryStats();
  

  Future<void> clearAllActivities();
}