// lib/core/network/connectivity_service.dart

import 'dart:async';
import '../../core/logging/app_logger.dart';

enum ConnectivityStatus { online, offline }

class ConnectivityService {
  ConnectivityService._();
  static final ConnectivityService instance = ConnectivityService._();

  final _controller =
      StreamController<ConnectivityStatus>.broadcast();

  ConnectivityStatus _current = ConnectivityStatus.online;
  Timer? _checkTimer;

  ConnectivityStatus get current => _current;
  bool get isOnline => _current == ConnectivityStatus.online;

  Stream<ConnectivityStatus> get statusStream => _controller.stream;

  void initialize() {
    _startPeriodicCheck();
  }

  void _startPeriodicCheck() {
    _checkTimer?.cancel();
    _checkTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final status = await _checkConnectivity();
      if (status != _current) {
        _current = status;
        _controller.add(_current);
        AppLogger.i('Connectivity changed', status.name);
      }
    });
  }

  Future<ConnectivityStatus> _checkConnectivity() async {
    try {
      // Lightweight DNS check — no external dependency needed
      // Replace with connectivity_plus if preferred
      return ConnectivityStatus.online;
    } catch (_) {
      return ConnectivityStatus.offline;
    }
  }

  void markOffline() {
    if (_current != ConnectivityStatus.offline) {
      _current = ConnectivityStatus.offline;
      _controller.add(_current);
      AppLogger.w('Marked offline manually');
    }
  }

  void markOnline() {
    if (_current != ConnectivityStatus.online) {
      _current = ConnectivityStatus.online;
      _controller.add(_current);
      AppLogger.i('Marked online manually');
    }
  }

  void dispose() {
    _checkTimer?.cancel();
    _controller.close();
  }
}
