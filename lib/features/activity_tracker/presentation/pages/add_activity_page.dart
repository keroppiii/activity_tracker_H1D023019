import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/activity_entity.dart';
import '../providers/activity_provider.dart';
import '../providers/timer_provider.dart';

class AddActivityPage extends StatefulWidget {
  final bool useTimerDuration;
  
  const AddActivityPage({
    Key? key,
    this.useTimerDuration = false,
  }) : super(key: key);

  @override
  _AddActivityPageState createState() => _AddActivityPageState();
}

class _AddActivityPageState extends State<AddActivityPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _selectedCategory = 'Olahraga';
  Duration _duration = Duration.zero;
  DateTime _startTime = DateTime.now();
  DateTime? _endTime;
  
  final List<String> _categories = [
    'Olahraga',
    'Membaca',
    'Belajar',
    'Bekerja',
    'Hiburan',
    'Lainnya'
  ];

  // Palet Warna Pop
  final bgBase = const Color(0xFFF5F7FA);
  final inputFill = Colors.white;
  final accentBlack = const Color(0xFF2D3748);

  @override
  void initState() {
    super.initState();
    if (widget.useTimerDuration) {
      final timerProvider = context.read<TimerProvider>();
      _duration = timerProvider.elapsedTime;
      _endTime = DateTime.now();
      _startTime = _endTime!.subtract(_duration);
    }
  }

  @override
  Widget build(BuildContext context) {
    final timerProvider = context.watch<TimerProvider>();
    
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
          'Aktivitas Baru',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800),
        ),
        actions: [
          if (widget.useTimerDuration && timerProvider.isRunning)
            Container(
              margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
              decoration: BoxDecoration(
                color: Colors.orange[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: Icon(Icons.sync_rounded, color: Colors.orange[900]),
                onPressed: () {
                  setState(() {
                    _duration = timerProvider.elapsedTime;
                    _endTime = DateTime.now();
                    _startTime = _endTime!.subtract(_duration);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Waktu disinkronkan!'), duration: Duration(seconds: 1)),
                  );
                },
                tooltip: 'Update durasi dari timer',
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionLabel('Mau ngapain hari ini?'),
              const SizedBox(height: 12),
              
              // Title Input Card
              Container(
                decoration: _boxDecoration(),
                child: TextFormField(
                  controller: _titleController,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  decoration: InputDecoration(
                    labelText: 'Judul Aktivitas',
                    labelStyle: TextStyle(color: Colors.grey[500]),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    prefixIcon: const Icon(Icons.edit_note_rounded, color: Colors.black54),
                    filled: true,
                    fillColor: inputFill,
                    hintText: 'Misal: Jogging Sore',
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Isi judul dulu ya!' : null,
                ),
              ),
              
              const SizedBox(height: 24),
              _buildSectionLabel('Kategori'),
              const SizedBox(height: 12),

              // Category Dropdown Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: _boxDecoration(),
                child: DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.category_rounded, color: Colors.black54),
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: _getCategoryColor(category).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              _getCategoryIcon(category),
                              color: _getCategoryColor(category),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(category, style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedCategory = value!),
                ),
              ),

              const SizedBox(height: 24),
              _buildSectionLabel('Berapa lama?'),
              const SizedBox(height: 12),

              // Duration Section (Playful Style)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E7FF), // Periwinkle Blue background
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Text(
                      '${_duration.inHours.toString().padLeft(2, '0')}:'
                      '${(_duration.inMinutes % 60).toString().padLeft(2, '0')}:'
                      '${(_duration.inSeconds % 60).toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'monospace',
                        color: Color(0xFF312E81),
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildDurationControl('Jam', _duration.inHours, (val) {
                          setState(() {
                            _duration = Duration(hours: _duration.inHours + val, minutes: _duration.inMinutes % 60, seconds: _duration.inSeconds % 60);
                            if (_duration.isNegative) _duration = Duration.zero;
                          });
                        }),
                        Container(width: 1, height: 40, color: Colors.white.withOpacity(0.5)),
                        _buildDurationControl('Menit', _duration.inMinutes % 60, (val) {
                          setState(() {
                            // Logic tambah kurang menit handling overflow manual sederhana
                             int totalMinutes = _duration.inMinutes + (val * 5); // step 5 menit
                             if (totalMinutes < 0) totalMinutes = 0;
                             
                             _duration = Duration(
                               minutes: totalMinutes,
                               seconds: _duration.inSeconds % 60
                             );
                          });
                        }, isMinute: true),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              _buildSectionLabel('Catatan Tambahan'),
              const SizedBox(height: 12),

              // Notes Input
              Container(
                decoration: _boxDecoration(),
                child: TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Ada hal menarik saat aktivitas ini?',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: inputFill,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Save Button (Big Black Button)
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _saveActivity,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shadowColor: Colors.black.withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.save_rounded),
                      SizedBox(width: 8),
                      Text(
                        'Simpan Aktivitas',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget untuk label section
  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16, 
        fontWeight: FontWeight.w700, 
        color: Color(0xFF2D3748)
      ),
    );
  }

  // Helper Decoration untuk card putih
  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.05),
          spreadRadius: 2,
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // Widget kontrol durasi (+/-)
  Widget _buildDurationControl(String label, int value, Function(int) onChange, {bool isMinute = false}) {
    return Column(
      children: [
        Text(label.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4338CA))),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildRoundBtn(Icons.remove, () => onChange(-1)),
            const SizedBox(width: 12),
            Text(
              value.toString(),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF312E81)),
            ),
            const SizedBox(width: 12),
            _buildRoundBtn(Icons.add, () => onChange(1)),
          ],
        ),
      ],
    );
  }

  Widget _buildRoundBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.indigo.withOpacity(0.1)),
          ),
          child: Icon(icon, size: 20, color: const Color(0xFF4338CA)),
        ),
      ),
    );
  }

  Future<void> _saveActivity() async {
    if (_formKey.currentState!.validate()) {
      if (_duration.inSeconds == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Waktu minimal 1 detik dong! 😅'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        return;
      }

      final activity = ActivityEntity(
        id: const Uuid().v4(),
        title: _titleController.text,
        category: _selectedCategory,
        startTime: _startTime,
        endTime: _endTime ?? DateTime.now(),
        duration: _duration,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        date: DateTime.now(),
      );

      final success = await context.read<ActivityProvider>().addActivity(activity);

      if (success) {
        if (widget.useTimerDuration) {
          context.read<TimerProvider>().resetTimer();
        }
        
        if(mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Yey! Aktivitas berhasil disimpan 🎉'),
              backgroundColor: Colors.black, // Match theme
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        if(mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal menyimpan aktivitas 😔'), backgroundColor: Colors.red),
          );
        }
      }
    }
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

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}