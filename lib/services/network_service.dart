import 'package:connectivity_plus/connectivity_plus.dart';

/// État du réseau de l'appareil.
///
/// « En ligne » signifie qu'une interface réseau est active ; cela ne garantit
/// pas qu'Internet ou un serveur soit joignable.
class NetworkService {
  NetworkService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Future<bool> isOnline() async {
    try {
      return _hasConnection(await _connectivity.checkConnectivity());
    } catch (_) {
      return false;
    }
  }

  Stream<bool> get onlineChanges =>
      _connectivity.onConnectivityChanged.map(_hasConnection);

  static bool _hasConnection(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}
