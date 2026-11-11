import 'dart:async';

import 'package:get/get.dart';

class InterviewTimer extends GetxService {
  Timer? _timer;

  final RxInt remainingSeconds = 0.obs;

  final RxBool isRunning = false.obs;

  void start({
    required int minutes,
  }) {
    stop();

    remainingSeconds.value =
        minutes * 60;

    isRunning.value = true;

    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (_) {
        if (remainingSeconds.value <= 0) {
          stop();
          return;
        }

        remainingSeconds.value--;
      },
    );
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    isRunning.value = false;
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
    isRunning.value = false;
  }

  void resume() {
    if (remainingSeconds.value <= 0) {
      return;
    }

    if (isRunning.value) {
      return;
    }

    isRunning.value = true;

    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (_) {
        if (remainingSeconds.value <= 0) {
          stop();
          return;
        }

        remainingSeconds.value--;
      },
    );
  }

  void reset() {
    stop();
    remainingSeconds.value = 0;
  }

  String get formattedTime {
    final minutes =
        remainingSeconds.value ~/ 60;

    final seconds =
        remainingSeconds.value % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  bool get isAlmostFinished =>
      remainingSeconds.value <= 60;

  bool get isFinished =>
      remainingSeconds.value <= 0;

  @override
  void onClose() {
    stop();
    super.onClose();
  }
}