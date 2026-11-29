import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class NetworkStatusBanner extends StatefulWidget {
  final Widget child;

  const NetworkStatusBanner({
    super.key,
    required this.child,
  });

  @override
  State<NetworkStatusBanner> createState() => _NetworkStatusBannerState();
}

class _NetworkStatusBannerState extends State<NetworkStatusBanner> {
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _subscription;
  bool _isOffline = false;
  bool _showBackOnline = false;
  Timer? _backOnlineTimer;

  @override
  void initState() {
    super.initState();
    _checkInitialConnectivity();
    _subscription = _connectivity.onConnectivityChanged.listen(_updateStatus);
  }

  Future<void> _checkInitialConnectivity() async {
    final results = await _connectivity.checkConnectivity();
    _updateStatus(results, isInitial: true);
  }

  void _updateStatus(
    List<ConnectivityResult> results, {
    bool isInitial = false,
  }) {
    final offlineNow =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);

    if (!mounted) return;

    if (offlineNow != _isOffline) {
      final wasOffline = _isOffline;
      setState(() {
        _isOffline = offlineNow;
        if (!offlineNow && wasOffline && !isInitial) {
          _showBackOnline = true;
          _backOnlineTimer?.cancel();
          _backOnlineTimer = Timer(const Duration(seconds: 3), () {
            if (mounted) {
              setState(() => _showBackOnline = false);
            }
          });
        } else if (offlineNow) {
          _showBackOnline = false;
        }
      });
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    _backOnlineTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showBanner = _isOffline || _showBackOnline;

    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeInOut,
          height: showBanner ? null : 0,
          width: double.infinity,
          color: _isOffline ? Colors.red.shade700 : Colors.green.shade700,
          child: showBanner
              ? SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isOffline
                              ? Icons.wifi_off_rounded
                              : Icons.wifi_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _isOffline
                                ? 'Offline Mode — Changes saved locally & will sync when reconnected'
                                : 'Back Online — Campus Cafeteria connected',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        Expanded(child: widget.child),
      ],
    );
  }
}
