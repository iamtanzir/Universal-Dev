import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Reports connectivity changes so the UI can show an offline banner.
///
/// The app never needs a connection — this is informational only. Everything
/// works offline on every platform, including Web (where the browser reports
/// `none` while the PWA is served from its service-worker cache).
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  bool _isOnline = true;
  bool get isOnline => _isOnline;
  Stream<bool> get onStatusChanged => _controller.stream;

  Future<void> initialize() async {
    try {
      _isOnline = await _check();
      _controller.add(_isOnline);
      _subscription =
          _connectivity.onConnectivityChanged.listen((results) async {
        _isOnline = await _check(results);
        _controller.add(_isOnline);
      });
    } catch (_) {
      // A platform without a connectivity implementation must not break the
      // app: assume online and stay silent.
      _isOnline = true;
      _controller.add(true);
    }
  }

  Future<bool> _check([List<ConnectivityResult>? results]) async {
    final list = results ?? await _connectivity.checkConnectivity();
    if (list.isEmpty) return true;
    return !list.every((r) => r == ConnectivityResult.none);
  }

  void dispose() {
    _subscription?.cancel();
    _controller.close();
  }
}
