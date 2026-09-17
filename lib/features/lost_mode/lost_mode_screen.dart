import 'package:flutter/material.dart';

import '../devices/services/device_service.dart';
import '../location/services/location_tracking_service.dart';

class LostModeScreen
    extends StatefulWidget {
  const LostModeScreen({
    super.key,
  });

  @override
  State<LostModeScreen>
      createState() =>
          _LostModeScreenState();
}

class _LostModeScreenState
    extends State<LostModeScreen> {
  final DeviceService
      _deviceService =
      DeviceService();

  final LocationTrackingService
      _trackingService =
      LocationTrackingService();

  bool _loading = false;

  int? _deviceId;

  bool _lostMode = false;

  @override
  void initState() {
    super.initState();

    _loadDevice();
  }

  Future<void> _loadDevice() async {
    try {
      final devices =
          await _deviceService
              .getDevices();

      if (devices.isEmpty) {
        return;
      }

      final device =
          devices.first;

      if (!mounted) return;

      setState(() {
        _deviceId =
            int.parse(
          device['id'].toString(),
        );

        _lostMode =
            device['is_lost'] == true;
      });
    } catch (e) {
      // UI remains usable.
    }
  }

  Future<void> _toggleLostMode() async {
    final id = _deviceId;

    if (id == null) {
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      if (_lostMode) {
        await _deviceService
            .disableLostMode(id);

        await _trackingService
            .stop();
      } else {
        await _deviceService
            .enableLostMode(id);

        await _trackingService
            .start(
          deviceId: id,
        );
      }

      if (!mounted) return;

      setState(() {
        _lostMode =
            !_lostMode;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            _lostMode
                ? 'Lost Mode enabled.'
                : 'Lost Mode disabled.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Lost Mode error: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Lost Mode'),
      ),
      body: ListView(
        padding:
            const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding:
                  const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    _lostMode
                        ? Icons.warning
                        : Icons.shield,
                    size: 70,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Text(
                    _lostMode
                        ? 'LOST MODE ACTIVE'
                        : 'Lost Mode Off',
                    style: Theme.of(
                      context,
                    )
                        .textTheme
                        .headlineSmall,
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  Text(
                    _lostMode
                        ? 'Webs is monitoring this device.'
                        : 'This device is operating normally.',
                    textAlign:
                        TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(
            height: 16,
          ),
          _statusTile(
            Icons.gps_fixed,
            'Location tracking',
            _trackingService.isTracking
                ? 'Active'
                : 'Inactive',
          ),
          _statusTile(
            Icons.cloud_off,
            'Offline support',
            'Location queue enabled',
          ),
          const SizedBox(
            height: 16,
          ),
          FilledButton.icon(
            onPressed:
                _loading
                    ? null
                    : _toggleLostMode,
            icon: Icon(
              _lostMode
                  ? Icons.stop
                  : Icons.warning,
            ),
            label: Text(
              _lostMode
                  ? 'Disable Lost Mode'
                  : 'Enable Lost Mode',
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusTile(
    IconData icon,
    String title,
    String value,
  ) {
    return Card(
      child: ListTile(
        leading:
            Icon(icon),
        title:
            Text(title),
        subtitle:
            Text(value),
      ),
    );
  }
}