import 'package:flutter/material.dart';

import 'services/location_service.dart';
import 'services/location_queue_service.dart';

class LocationScreen
    extends StatefulWidget {
  const LocationScreen({
    super.key,
  });

  @override
  State<LocationScreen>
      createState() =>
          _LocationScreenState();
}

class _LocationScreenState
    extends State<LocationScreen> {
  final LocationService
      _locationService =
      LocationService();

  final LocationQueueService
      _queueService =
      LocationQueueService();

  bool _loading = true;

  String _gpsStatus =
      'Checking...';

  String _coordinates =
      'Unavailable';

  String _accuracy =
      'Unavailable';

  int _pending = 0;

  @override
  void initState() {
    super.initState();

    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
    });

    try {
      final allowed =
          await _locationService
              .ensurePermission();

      if (!allowed) {
        setState(() {
          _gpsStatus =
              'Disabled';
          _loading = false;
        });
        return;
      }

      final location =
          await _locationService
              .getCurrentLocation();

      final pending =
          await _queueService
              .count();

      if (!mounted) return;

      setState(() {
        _gpsStatus =
            'Available';
        _coordinates =
            '${location.latitude}, '
            '${location.longitude}';
        _accuracy =
            '${location.accuracy.toStringAsFixed(1)} m';
        _pending = pending;
        _loading = false;
      });
    } catch (e) {
      final pending =
          await _queueService
              .count();

      if (!mounted) return;

      setState(() {
        _gpsStatus =
            'Unavailable';
        _coordinates =
            'Unavailable';
        _accuracy =
            'Unavailable';
        _pending = pending;
        _loading = false;
      });
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Location'),
      ),
      body: _loading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding:
                    const EdgeInsets.all(16),
                children: [
                  _statusCard(),
                  const SizedBox(
                    height: 12,
                  ),
                  _infoTile(
                    Icons.gps_fixed,
                    'GPS',
                    _gpsStatus,
                  ),
                  _infoTile(
                    Icons.location_on,
                    'Coordinates',
                    _coordinates,
                  ),
                  _infoTile(
                    Icons.gps_fixed,
                    'Accuracy',
                    _accuracy,
                  ),
                  _infoTile(
                    Icons.cloud_upload,
                    'Pending uploads',
                    '$_pending',
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  const Card(
                    child: Padding(
                      padding:
                          EdgeInsets.all(16),
                      child: Text(
                        'If this phone loses Internet, '
                        'Webs can continue collecting '
                        'GPS locations locally. '
                        'They will be uploaded when '
                        'Internet connectivity returns.',
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _statusCard() {
    return Card(
      child: Padding(
        padding:
            const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              _gpsStatus ==
                      'Available'
                  ? Icons.gps_fixed
                  : Icons.gps_off,
              size: 50,
            ),
            const SizedBox(
              height: 12,
            ),
            Text(
              'GPS $_gpsStatus',
              style: Theme.of(
                context,
              )
                  .textTheme
                  .titleLarge,
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(
    IconData icon,
    String title,
    String value,
  ) {
    return Card(
      child: ListTile(
        leading:
            Icon(icon),
        title: Text(title),
        subtitle:
            Text(value),
      ),
    );
  }
}