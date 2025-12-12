import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';
import '../providers/timer_provider.dart';
import 'add_activity_page.dart';
import 'history_page.dart';
import 'statistics_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Palet Warna "Pop & Playful"
    final bgBase = const Color(0xFFF5F7FA);
    final cardYellow = const Color(0xFFFFF4CC);
    final cardGreen = const Color(0xFFD6F5E1);
    final cardBlue = const Color(0xFFE0E7FF);
    final accentDark = const Color(0xFF2D3748);

    return Scaffold(
      backgroundColor: bgBase,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              
              // HEADER DIPERBAIKI: Ada tombol History & Statistik
              _buildCustomHeader(context, accentDark),
              
              const SizedBox(height: 32),
              
              // Timer Section
              _buildPopTimerSection(context, cardYellow, accentDark),
              
              const SizedBox(height: 24),
              const Text(
                'Overview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.5),
              ),
              const SizedBox(height: 12),
              
              // Summary Cards
              Row(
                children: [
                  _buildPopSummaryCard(
                    context,
                    label: 'Total Aktivitas',
                    value: Provider.of<ActivityProvider>(context).activities.length.toString(),
                    color: cardBlue,
                    textColor: const Color(0xFF4338CA),
                    icon: Icons.folder_special_rounded,
                  ),
                  const SizedBox(width: 16),
                  _buildPopSummaryCard(
                    context,
                    label: 'Hari Ini',
                    value: Provider.of<ActivityProvider>(context).getTodayActivities().length.toString(),
                    color: cardGreen,
                    textColor: const Color(0xFF065F46),
                    icon: Icons.check_circle_rounded,
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              
              // Header Hari Ini
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Aktivitas Hari Ini',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                  ),
                  // Tombol teks ini tetap ada sebagai alternatif
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const HistoryPage()),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'Lihat Semua',
                        style: TextStyle(color: Colors.blue[700], fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // List Aktivitas
              _buildActivityList(context),
              
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      
      floatingActionButton: Container(
        height: 70,
        width: 70,
        margin: const EdgeInsets.only(bottom: 8),
        child: FloatingActionButton(
          elevation: 0,
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddActivityPage()),
            );
            if (result == true && context.mounted) {
              Provider.of<ActivityProvider>(context, listen: false).loadActivities();
            }
          },
          child: const Icon(Icons.add_rounded, size: 36, color: Colors.white),
        ),
      ),
    );
  }

  // --- Header Custom (UPDATED) ---
  Widget _buildCustomHeader(BuildContext context, Color accentColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, Fatim! 👋',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: accentColor,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tracker H1D023019',
              style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
            ),
          ],
        ),
        // Row untuk menampung kedua tombol (History & Statistik)
        Row(
          children: [
            _buildHeaderIconButton(
              context,
              icon: Icons.history_rounded,
              tooltip: 'Riwayat',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HistoryPage()),
                );
              },
            ),
            const SizedBox(width: 12),
            _buildHeaderIconButton(
              context,
              icon: Icons.bar_chart_rounded,
              tooltip: 'Statistik',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const StatisticsPage()),
                );
              },
            ),
          ],
        )
      ],
    );
  }

  // Helper baru untuk tombol header agar kodenya rapi
  Widget _buildHeaderIconButton(BuildContext context, {required IconData icon, required VoidCallback onTap, required String tooltip}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: IconButton(
        icon: Icon(icon),
        color: Colors.black87,
        tooltip: tooltip,
        onPressed: onTap,
      ),
    );
  }

  Widget _buildPopTimerSection(BuildContext context, Color bgColor, Color textColor) {
    final timerProvider = Provider.of<TimerProvider>(context);
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF6E05E).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.timer_rounded, color: Colors.orange[800], size: 20),
              const SizedBox(width: 8),
              Text(
                'FOCUS MODE',
                style: TextStyle(
                  color: Colors.orange[900], 
                  fontWeight: FontWeight.bold, 
                  letterSpacing: 1.2,
                  fontSize: 12
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            timerProvider.formattedTime,
            style: TextStyle(
              fontSize: 60,
              fontWeight: FontWeight.w900,
              color: textColor,
              fontFamily: 'monospace',
              letterSpacing: -2,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildCircleButton(
                icon: Icons.refresh_rounded,
                color: Colors.white,
                iconColor: Colors.grey,
                onTap: timerProvider.resetTimer,
              ),
              const SizedBox(width: 20),
              GestureDetector(
                onTap: timerProvider.isRunning ? timerProvider.pauseTimer : timerProvider.startTimer,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0,4))
                    ]
                  ),
                  child: Row(
                    children: [
                      Icon(
                        timerProvider.isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white, 
                        size: 28
                      ),
                      const SizedBox(width: 8),
                      Text(
                        timerProvider.isRunning ? 'Pause' : 'Start',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),
              _buildCircleButton(
                icon: Icons.save_alt_rounded,
                color: Colors.white,
                iconColor: Colors.grey,
                onTap: () async {
                   final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddActivityPage(useTimerDuration: true),
                    ),
                  );
                  if (result == true && context.mounted) {
                     Provider.of<ActivityProvider>(context, listen: false).loadActivities();
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton({required IconData icon, required Color color, required Color iconColor, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor),
      ),
    );
  }

  Widget _buildPopSummaryCard(BuildContext context, {required String label, required String value, required Color color, required Color textColor, required IconData icon}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: textColor.withOpacity(0.7), size: 28),
                Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: textColor)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 13),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildActivityList(BuildContext context) {
    final activityProvider = Provider.of<ActivityProvider>(context);
    final todayActivities = activityProvider.getTodayActivities();

    if (activityProvider.isLoading) return const Center(child: CircularProgressIndicator());
    
    if (todayActivities.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade200, width: 2),
        ),
        child: Column(
          children: [
            const Icon(Icons.rocket_launch_rounded, size: 48, color: Colors.orange),
            const SizedBox(height: 16),
            const Text(
              'Ayo mulai harimu!',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            Text(
              'Belum ada aktivitas tercatat',
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: todayActivities.length,
      itemBuilder: (context, index) {
        final activity = todayActivities[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade200,
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            leading: Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                color: _getCategoryColor(activity.category).withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _getCategoryIcon(activity.category),
                color: _getCategoryColor(activity.category),
                size: 24,
              ),
            ),
            title: Text(
              activity.title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.access_time_filled_rounded, size: 12, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        '${activity.formattedTime} • ${activity.formattedDuration}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[800], fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                if (activity.notes != null && activity.notes!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      activity.notes!,
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
            trailing: IconButton(
              icon: Icon(Icons.delete_rounded, color: Colors.red[300]),
              onPressed: () => _showDeleteDialog(context, activity.id),
            ),
          ),
        );
      },
    );
  }

  void _showDeleteDialog(BuildContext context, String activityId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus?', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('Aktivitas ini bakal hilang selamanya loh.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<ActivityProvider>().deleteActivity(activityId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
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