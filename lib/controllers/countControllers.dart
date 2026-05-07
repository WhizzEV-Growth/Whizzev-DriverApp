import 'dart:async';

import 'package:get/get.dart';

class CountController extends GetxController {
  var seconds = 0.obs;
  Timer? _timer;

  void startTimer(int duration) {
    if (_timer != null) {
      _timer?.cancel();
    }
    seconds.value = duration;
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (seconds.value == 0) {
        _timer?.cancel();
      } else {
        seconds.value--;
      }
    });
  }
}