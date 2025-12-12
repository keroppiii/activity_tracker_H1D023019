import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/activity_provider.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({Key? key}) : super(key: key);

  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  DateTime? _selectedDate;
  String? _selectedCategory;

  // Palet Warna seirama dengan Homepage
  final Color bgBase = const Color(0xFFF5F7FA);
  final Color accentDark = const Color(0xFF2D3748);
  final Color accentIndigo = const Color(0xFF4338CA);

  @override
  Widget build(BuildContext context) {
    final activityProvider = context.watch<ActivityProvider>();
    final activities = activityProvider.activities;

    // Grouping activities by date
    final Map<String, List<dynamic>> groupedActivities = {};
    for (final activity in activities) {
      final dateKey = DateFormat('yyyy-MM-dd').format(activity.date);
      if (!groupedActivities.containsKey(dateKey)) {
        groupedActivities[dateKey] = [];
      }
      groupedActivities[dateKey]!.add(activity);
    }

    final sortedDates = groupedActivities.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return Scaffold(
      backgroundColor: bgBase,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Riwayat Aktivitas',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: IconButton(
              icon: const Icon(Icons.filter_list_rounded, color: Colors.black87),
              onPressed: _showFilterDialog,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Info (Pop Style)
          if (_selectedDate != null || _selectedCategory != null)
            _buildActiveFilterIndicator(),

          // Activities List
          Expanded(
            child: activityProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : sortedDates.isEmpty
                    ? _buildEmptyHistory()
                    : _buildHistoryList(sortedDates, groupedActivities),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveFilterIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentIndigo.withOpacity(0.2), width: 2),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome_rounded, color: accentIndigo, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _selectedDate != null
                  ? 'Tanggal: ${DateFormat('dd MMM yyyy').format(_selectedDate!)}'
                  : 'Kategori: $_selectedCategory',
              style: TextStyle(fontWeight: FontWeight.bold, color: accentDark),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _selectedDate = null;
                _selectedCategory = null;
              });
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHistory() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade200, width: 2)),
            child: Icon(Icons.history_toggle_off_rounded, size: 64, color: Colors.grey[300]),
          ),
          const SizedBox(height: 24),
          const Text(
            'Belum ada riwayat',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          Text('Catat aktivitas pertamamu sekarang!', style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildHistoryList(List<String> sortedDates, Map<String, List<dynamic>> groupedActivities) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      physics: const BouncingScrollPhysics(),
      itemCount: sortedDates.length,
      itemBuilder: (context, index) {
        final dateKey = sortedDates[index];
        final date = DateFormat('yyyy-MM-dd').parse(dateKey);
        final dateActivities = groupedActivities[dateKey]!;

        // Filter logic
        List<dynamic> filteredActivities = dateActivities;
        if (_selectedDate != null) {
          if (DateFormat('yyyy-MM-dd').format(date) != DateFormat('yyyy-MM-dd').format(_selectedDate!)) {
            return const SizedBox.shrink();
          }
        }
        if (_selectedCategory != null) {
          filteredActivities = dateActivities.where((a) => a.category == _selectedCategory).toList();
          if (filteredActivities.isEmpty) return const SizedBox.shrink();
        }

        final totalDuration = filteredActivities.fold<Duration>(
          Duration.zero, (total, activity) => total + activity.duration);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Header
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 24, bottom: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: accentDark, borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      DateFormat('dd MMM').format(date).toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _formatDate(date),
                    style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ],
              ),
            ),
            
            // Activities under this date
            ...filteredActivities.map((activity) => _buildActivityItem(activity)).toList(),
            
            // Daily Summary Badge
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 8, bottom: 12),
              child: Text(
                'Total: ${totalDuration.inHours}j ${totalDuration.inMinutes.remainder(60)}m',
                style: TextStyle(color: accentIndigo, fontWeight: FontWeight.w800, fontSize: 12),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActivityItem(dynamic activity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        onTap: () => _showActivityDetails(context, activity),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _getCategoryColor(activity.category).withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(_getCategoryIcon(activity.category), color: _getCategoryColor(activity.category)),
        ),
        title: Text(activity.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${activity.formattedDuration} • ${_formatTime(activity.startTime)}',
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
      ),
    );
  }

  // --- Dialog & Helper Functions ---

  void _showActivityDetails(BuildContext context, dynamic activity) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Row(
          children: [
            Icon(_getCategoryIcon(activity.category), color: _getCategoryColor(activity.category)),
            const SizedBox(width: 12),
            Expanded(child: Text(activity.title, style: const TextStyle(fontWeight: FontWeight.w900))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDetailRow(Icons.calendar_month_rounded, 'Tanggal', _formatDate(activity.date)),
            _buildDetailRow(Icons.access_time_filled_rounded, 'Waktu', '${_formatTime(activity.startTime)} - ${_formatTime(activity.endTime ?? DateTime.now())}'),
            _buildDetailRow(Icons.hourglass_bottom_rounded, 'Durasi', activity.formattedDuration),
            if (activity.notes != null) ...[
              const Divider(height: 32),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('CATATAN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[400], letterSpacing: 1.2)),
              ),
              const SizedBox(height: 8),
              Align(alignment: Alignment.centerLeft, child: Text(activity.notes!, style: const TextStyle(fontStyle: FontStyle.italic))),
            ]
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showDeleteConfirmation(context, activity.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[50], foregroundColor: Colors.red, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Hapus', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 12),
          Text('$label:', style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Future<void> _showFilterDialog() async {
    final activityProvider = context.read<ActivityProvider>();
    final categories = ['Olahraga', 'Membaca', 'Belajar', 'Bekerja', 'Hiburan', 'Lainnya'];

    await showModalBottomSheet( // Ganti ke ModalBottomSheet agar lebih modern
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filter Riwayat', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.calendar_month_rounded, color: Colors.blue),
              title: const Text('Pilih Tanggal', style: TextStyle(fontWeight: FontWeight.bold)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setState(() { _selectedDate = picked; _selectedCategory = null; });
                  Navigator.pop(context);
                }
              },
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Kategori', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            ),
            Wrap(
              spacing: 8,
              children: categories.map((cat) => ChoiceChip(
                label: Text(cat),
                selected: _selectedCategory == cat,
                onSelected: (selected) {
                  setState(() { _selectedCategory = selected ? cat : null; _selectedDate = null; });
                  Navigator.pop(context);
                },
              )).toList(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String activityId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Data aktivitas ini akan hilang selamanya.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<ActivityProvider>().deleteActivity(activityId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final days = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${days[date.weekday % 7]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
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