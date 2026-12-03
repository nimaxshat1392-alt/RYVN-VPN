import 'dart:async';

/// ابزار Debounce برای جلوگیری از اجرای مکرر عملیات (مثل جستجو)
class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({this.delay = const Duration(milliseconds: 300)});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() {
    _timer?.cancel();
  }
}

typedef VoidCallback = void Function();
