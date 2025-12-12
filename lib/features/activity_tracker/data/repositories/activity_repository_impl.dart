import '../../domain/entities/activity_entity.dart';
import '../../domain/repositories/activity_repository.dart';
import '../datasources/local_datasource.dart';
import '../models/activity_model.dart';

class ActivityRepositoryImpl implements ActivityRepository {
  final LocalDataSource _localDataSource;

  ActivityRepositoryImpl(this._localDataSource);

  @override
  Future<void> addActivity(ActivityEntity activity) async {
    final model = ActivityModel(
      id: activity.id,
      title: activity.title,
      category: activity.category,
      startTime: activity.startTime,
      endTime: activity.endTime,
      durationInSeconds: activity.duration.inSeconds,
      notes: activity.notes,
      date: activity.date,
    );
    await _localDataSource.addActivity(model);
  }

  @override
  Future<List<ActivityEntity>> getAllActivities() async {
    final models = await _localDataSource.getAllActivities();
    return models.map((model) => ActivityEntity(
      id: model.id,
      title: model.title,
      category: model.category,
      startTime: model.startTime,
      endTime: model.endTime,
      duration: Duration(seconds: model.durationInSeconds),
      notes: model.notes,
      date: model.date,
    )).toList();
  }

  @override
  Future<List<ActivityEntity>> getActivitiesByDate(DateTime date) async {
    final models = await _localDataSource.getActivitiesByDate(date);
    return models.map((model) => ActivityEntity(
      id: model.id,
      title: model.title,
      category: model.category,
      startTime: model.startTime,
      endTime: model.endTime,
      duration: Duration(seconds: model.durationInSeconds),
      notes: model.notes,
      date: model.date,
    )).toList();
  }

  @override
  Future<List<ActivityEntity>> getActivitiesByCategory(String category) async {
    final models = await _localDataSource.getActivitiesByCategory(category);
    return models.map((model) => ActivityEntity(
      id: model.id,
      title: model.title,
      category: model.category,
      startTime: model.startTime,
      endTime: model.endTime,
      duration: Duration(seconds: model.durationInSeconds),
      notes: model.notes,
      date: model.date,
    )).toList();
  }

  @override
  Future<void> updateActivity(ActivityEntity activity) async {
    final model = ActivityModel(
      id: activity.id,
      title: activity.title,
      category: activity.category,
      startTime: activity.startTime,
      endTime: activity.endTime,
      durationInSeconds: activity.duration.inSeconds,
      notes: activity.notes,
      date: activity.date,
    );
    await _localDataSource.updateActivity(model);
  }

  @override
  Future<void> deleteActivity(String id) async {
    await _localDataSource.deleteActivity(id);
  }

  @override
  Future<Map<String, dynamic>> getDailyStats(DateTime date) async {
    final activities = await getActivitiesByDate(date);
    
    if (activities.isEmpty) {
      return {
        'totalActivities': 0,
        'totalDuration': Duration.zero,
        'byCategory': {},
        'mostActiveHour': null,
      };
    }

    // Total duration
    final totalDuration = activities.fold<Duration>(
      Duration.zero,
      (total, activity) => total + activity.duration,
    );

    // Group by category
    final byCategory = <String, Duration>{};
    for (final activity in activities) {
      byCategory[activity.category] =
          (byCategory[activity.category] ?? Duration.zero) + activity.duration;
    }

    // Find most active hour
    final hourCount = <int, int>{};
    for (final activity in activities) {
      final hour = activity.startTime.hour;
      hourCount[hour] = (hourCount[hour] ?? 0) + 1;
    }
    
    final mostActiveHour = hourCount.isNotEmpty
        ? hourCount.entries.reduce((a, b) => a.value > b.value ? a : b).key
        : null;

    return {
      'totalActivities': activities.length,
      'totalDuration': totalDuration,
      'byCategory': byCategory,
      'mostActiveHour': mostActiveHour,
    };
  }

  @override
  Future<Map<String, dynamic>> getWeeklyStats(DateTime date) async {
    final startOfWeek = date.subtract(Duration(days: date.weekday - 1));
    final dailyStats = <DateTime, Map<String, dynamic>>{};

    for (int i = 0; i < 7; i++) {
      final currentDate = startOfWeek.add(Duration(days: i));
      final stats = await getDailyStats(currentDate);
      dailyStats[currentDate] = stats;
    }

    return {
      'startDate': startOfWeek,
      'endDate': startOfWeek.add(const Duration(days: 6)),
      'dailyStats': dailyStats,
      'weeklyTotal': dailyStats.values.fold<Duration>(
        Duration.zero,
        (total, stats) => total + (stats['totalDuration'] as Duration),
      ),
    };
  }

  @override
  Future<Map<String, dynamic>> getCategoryStats() async {
    final activities = await getAllActivities();
    
    if (activities.isEmpty) {
      return {
        'totalByCategory': {},
        'percentageByCategory': {},
      };
    }

    final totalByCategory = <String, Duration>{};
    for (final activity in activities) {
      totalByCategory[activity.category] =
          (totalByCategory[activity.category] ?? Duration.zero) +
          activity.duration;
    }

    final totalDuration = totalByCategory.values.fold<Duration>(
      Duration.zero,
      (total, duration) => total + duration,
    );

    final percentageByCategory = <String, double>{};
    totalByCategory.forEach((category, duration) {
      percentageByCategory[category] =
          duration.inSeconds / totalDuration.inSeconds * 100;
    });

    return {
      'totalByCategory': totalByCategory,
      'percentageByCategory': percentageByCategory,
    };
  }

  @override
  Future<void> clearAllActivities() async {
    await _localDataSource.clearAll();
  }
}