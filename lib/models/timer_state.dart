import 'dart:async';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TimerState with ChangeNotifier {
  final Stopwatch _stopwatch = Stopwatch()..stop();
  int _secondsPassed = 0;
  Timer? ticker;

  TimerState();

  @override
  void dispose() {
    ticker?.cancel();
    ticker = null;
    super.dispose();
  }

  int get secondsPassed {
    return _secondsPassed + _stopwatch.elapsed.inSeconds;
  }

  set secondsPassed(val) {
    _secondsPassed = val;
    _stopwatch.reset();
  }

  saveTimer() {
    Isolate.spawn((int secs) {
      SharedPreferences.getInstance().then((p) {
        p.setInt("_secondsPassed", secs);
      });
    }, _secondsPassed);
  }

  restoreTimer() async {
    _stopwatch.reset();
    await SharedPreferences.getInstance().then((p) {
      _secondsPassed = p.getInt("_secondsPassed") ?? 0;
    });
  }

  restartTimer() {
    _stopwatch.reset();
    _secondsPassed = 0;
  }

  bool get isPaused => !_stopwatch.isRunning;
  set isPaused(hasToPause) {
    if (hasToPause) {
      _stopwatch.stop();
      ticker?.cancel();
      ticker = null;
    } else {
      _stopwatch.start();
      ticker = Timer.periodic(const Duration(seconds: 1), ((timer) {
        notifyListeners();
        saveTimer();
      }));
    }
    notifyListeners();
  }
}
