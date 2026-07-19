import 'dart:async';
import 'package:http/http.dart' as http;

class InternetConnectionService {
  static const _urls = [
    'https://clients3.google.com/generate_204',
    'https://www.gstatic.com/generate_204',
    'http://connectivitycheck.gstatic.com/generate_204',
  ];
  static const _interval = Duration(seconds: 8);

  bool _connected = true;
  bool _hasChecked = false;
  StreamController<bool>? _controller;
  Timer? _timer;

  bool get isConnected => _connected;
  bool get hasChecked => _hasChecked;

  Stream<bool> get onStatusChange {
    _controller ??= StreamController<bool>.broadcast();
    return _controller!.stream;
  }

  void start() {
    if (_timer != null) return;
    _check();
    _timer = Timer.periodic(_interval, (_) => _check());
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _controller?.close();
    _controller = null;
  }

  Future<void> _check() async {
    for (final url in _urls) {
      try {
        final res = await http
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 3));
        if (res.statusCode == 204 || res.statusCode == 200) {
          _update(true);
          return;
        }
      } catch (_) {}
    }
    _update(false);
  }

  void _update(bool connected) {
    _hasChecked = true;
    if (connected != _connected) {
      _connected = connected;
      _controller?.add(connected);
    }
  }
}