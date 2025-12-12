import 'dart:async';
import 'package:flutter/foundation.dart';

class TimerProvider with ChangeNotifier {
  Timer? _timer;
  Duration _elapsedTime = Duration.zero;
  bool _isRunning = false;
  DateTime? _startTime;
  String? _currentActivityId;

  // Getters
  Duration get elapsedTime => _elapsedTime;
  bool get isRunning => _isRunning;
  DateTime? get startTime => _startTime;
  String? get currentActivityId => _currentActivityId;

  // Format durasi untuk display
  String get formattedTime {
    final hours = _elapsedTime.inHours.toString().padLeft(2, '0');
    final minutes = (_elapsedTime.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (_elapsedTime.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  // Start timer dengan activity ID
  void startTimer({String? activityId}) {
    if (!_isRunning) {
      _currentActivityId = activityId;
      _startTime = DateTime.now();
      _isRunning = true;
      
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        _elapsedTime = DateTime.now().difference(_startTime!);
        notifyListeners();
      });
      
      notifyListeners();
    }
  }

  // Pause timer
  void pauseTimer() {
    if (_isRunning) {
      _timer?.cancel();
      _isRunning = false;
      notifyListeners();
    }
  }

  // Resume timer
  void resumeTimer() {
    if (!_isRunning && _startTime != null) {
      _isRunning = true;
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        _elapsedTime = DateTime.now().difference(_startTime!);
        notifyListeners();
      });
      notifyListeners();
    }
  }

  // Reset timer
  void resetTimer() {
    _timer?.cancel();
    _elapsedTime = Duration.zero;
    _isRunning = false;
    _startTime = null;
    _currentActivityId = null;
    notifyListeners();
  }

  // Update activity ID
  void updateActivityId(String? activityId) {
    _currentActivityId = activityId;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}