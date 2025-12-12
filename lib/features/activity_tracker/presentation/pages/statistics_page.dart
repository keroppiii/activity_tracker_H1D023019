import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/activity_provider.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({Key? key}) : super(key: key);

  // Palet Warna
  final Color bgBase = const Color(0xFFF5F7FA);
  final Color accentDark = const Color(0xFF2D3748);

  @override
  Widget build(BuildContext context) {
    final activityProvider = context.watch<ActivityProvider>();
    final activities = activityProvider.activities;
    
    // Loading State
    if (activityProvider.isLoading) {
      return Scaffold(
        backgroundColor: bgBase,
        appBar: _buildAppBar(context),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: bgBase,
      appBar: _buildAppBar(context),
      body: activities.isEmpty
          ? _buildEmptyState()
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Ringkasan Data'),
                  const SizedBox(height: 16),
                  _buildSummaryCards(activities),
                  
                  const SizedBox(height: 32),
                  
                  _buildSectionTitle('Distribusi Kategori'),
                  const SizedBox(height: 16),
                  _buildCategorySection(activities),
                  
                  const SizedBox(height: 32),
                  
                  _buildSectionTitle('Baru Ditambahkan'),
                  const SizedBox(height: 16),
                  _buildRecentActivities(activities),

                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Statistik',
        style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade200, width: 2),
            ),
            child: Icon(Icons.bar_chart_rounded, size: 64, color: Colors.grey[300]),
          ),
          const SizedBox(height: 24),
          const Text(
            'Belum ada statistik',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          Text(
            'Yuk mulai beraktivitas!',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: accentDark, letterSpacing: -0.5),
    );
  }

  Widget _buildSummaryCards(List<dynamic> activities) {
    final totalActivities = activities.length;
    final totalDuration = activities.fold<Duration>(
      Duration.zero,
      (total, activity) => total + activity.duration,
    );
    
    final todayActivities = activities.where((activity) {
      final now = DateTime.now();
      return activity.date.year == now.year &&
             activity.date.month == now.month &&
             activity.date.day == now.day;
    }).toList();

    return Row(
      children: [
        _buildStatCard(
          'Total',
          totalActivities.toString(),
          Icons.folder_open_rounded,
          Colors.blueAccent,
          const Color(0xFFE3F2FD),
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          'Hari Ini',
          todayActivities.length.toString(),
          Icons.today_rounded,
          Colors.green,
          const Color(0xFFE8F5E9),
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          'Jam',
          '${totalDuration.inHours}',
          Icons.timer_rounded,
          Colors.orange,
          const Color(0xFFFFF3E0),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color iconColor, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.05),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: accentDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(List<dynamic> activities) {
    // Calculate category statistics
    final categoryStats = <String, Map<String, dynamic>>{};
    
    for (final activity in activities) {
      if (!categoryStats.containsKey(activity.category)) {
        categoryStats[activity.category] = {
          'count': 0,
          'duration': Duration.zero,
        };
      }
      
      final stats = categoryStats[activity.category]!;
      stats['count'] = (stats['count'] as int) + 1;
      stats['duration'] = (stats['duration'] as Duration) + activity.duration;
    }
    
    final categories = categoryStats.keys.toList();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: categories.map((category) {
          final stats = categoryStats[category]!;
          final count = stats['count'] as int;
          final duration = stats['duration'] as Duration;
          final percentageVal = count / activities.length;
          final percentageText = (percentageVal * 100).toStringAsFixed(1);
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _getCategoryIcon(category),
                          color: _getCategoryColor(category),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          category,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                      ],
                    ),
                    Text(
                      '$percentageText%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getCategoryColor(category),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                
                // Custom Rounded Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: percentageVal,
                    minHeight: 10,
                    backgroundColor: Colors.grey[100],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getCategoryColor(category),
                    ),
                  ),
                ),
                
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$count aktivitas',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                    Text(
                      '${duration.inHours}j ${duration.inMinutes.remainder(60)}m',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRecentActivities(List<dynamic> activities) {
    final recentActivities = activities.take(5).toList();
    
    return Column(
      children: recentActivities.map((activity) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.04),
                spreadRadius: 2,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _getCategoryColor(activity.category).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getCategoryIcon(activity.category),
                  color: _getCategoryColor(activity.category),
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.title,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${DateFormat('dd MMM').format(activity.date)} • ${activity.formattedDuration}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Olahraga': return Icons.directions_run_rounded;
      case 'Membaca': return Icons.book_rounded;
      case 'Belajar': return Icons.school_rounded;
      case 'Bekerja': return Icons.laptop_mac_rounded;
      case 'Hiburan': return Icons.gamepad_rounded;
      default: return Icons.category_rounded;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Olahraga': return const Color(0xFF10B981);
      case 'Membaca': return const Color(0xFF3B82F6);
      case 'Belajar': return const Color(0xFF8B5CF6);
      case 'Bekerja': return const Color(0xFFF59E0B);
      case 'Hiburan': return const Color(0xFFEC4899);
      default: return Colors.blueGrey;
    }
  }
}