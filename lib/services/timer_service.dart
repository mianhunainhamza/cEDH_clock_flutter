
// lib/services/timer_service.dart
import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/services.dart';

class TimerService extends GetxService {
  static TimerService get to => Get.find();

  Timer? _activeTimer;
  final RxBool isRunning = false.obs;
  final RxInt currentTime = 0.obs;
  Function(int)? onTick;
  Function()? onTimeUp;

  void startTimer({
    required int initialTime,
    Function(int)? onTick,
    Function()? onTimeUp,
  }) {
    stopTimer();

    currentTime.value = initialTime;
    this.onTick = onTick;
    this.onTimeUp = onTimeUp;
    isRunning.value = true;

    _activeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (currentTime.value > 0) {
        currentTime.value--;
        onTick?.call(currentTime.value);

        // Haptic feedback for low time
        if (currentTime.value <= 30 && currentTime.value % 10 == 0) {
          HapticFeedback.mediumImpact();
        }

        // Time up
        if (currentTime.value <= 0) {
          stopTimer();
          onTimeUp?.call();
        }
      }
    });
  }

  void stopTimer() {
    _activeTimer?.cancel();
    _activeTimer = null;
    isRunning.value = false;
  }

  void pauseTimer() {
    if (isRunning.value) {
      _activeTimer?.cancel();
      isRunning.value = false;
    }
  }

  void resumeTimer() {
    if (!isRunning.value && currentTime.value > 0) {
      startTimer(
        initialTime: currentTime.value,
        onTick: onTick,
        onTimeUp: onTimeUp,
      );
    }
  }

  @override
  void onClose() {
    stopTimer();
    super.onClose();
  }
}