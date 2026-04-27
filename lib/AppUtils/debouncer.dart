import 'dart:async';
import 'dart:ui';

class Debouncer {
  VoidCallback? action;
  Timer? _timer;


  void run(VoidCallback action) {
    if (null != _timer) {
      _timer!.cancel();
    }
    _timer = Timer(Duration(milliseconds: 800), action);
  }
}