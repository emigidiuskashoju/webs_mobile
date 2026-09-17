import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../models/device_location.dart';
import 'location_service.dart';

class LocationTrackingService {
  final LocationService _locationService;

  StreamSubscription<Position>? _subscription;

  int? _deviceId;

  bool _isTracking = false;

  LocationTrackingService({
    LocationService? locationService,
  }) : _locationService =
            locationService ?? LocationService();

  // ============================================================
  // STATE
  // ============================================================

  bool get isTracking => _isTracking;

  int? get deviceId => _deviceId;

  // ============================================================
  // START TRACKING
  // ============================================================

  Future<void> start({
    required int deviceId,
  }) async {
    /*
     * Do not create multiple GPS subscriptions.
     */
    if (_isTracking &&
        _deviceId == deviceId) {
      return;
    }

    await stop();

    _deviceId = deviceId;

    // ----------------------------------------------------------
    // LOCATION PERMISSION
    // ----------------------------------------------------------

    final allowed =
        await _locationService.ensurePermission();

    if (!allowed) {
      _deviceId = null;

      throw Exception(
        'Location permission or location services are disabled.',
      );
    }

    // ----------------------------------------------------------
    // IMMEDIATE LOCATION
    // ----------------------------------------------------------

    /*
     * This is extremely important.
     *
     * We do not wait for the GPS stream to produce
     * its first location.
     *
     * Get the current location immediately and upload it.
     */
    try {
      final location =
          await _locationService
              .getCurrentLocation();

      await _locationService.sendLocation(
        deviceId: deviceId,
        location: location,
      );
    } catch (e) {
      /*
       * GPS stream can still start even if the
       * immediate request failed.
       *
       * We keep tracking alive.
       */
    }

    // ----------------------------------------------------------
    // GPS STREAM
    // ----------------------------------------------------------

    _subscription =
        _locationService
            .watchPosition(
      lostMode: false,
    )
            .listen(
      (position) async {
        await _uploadPosition(
          deviceId,
          position,
        );
      },
      onError: (_) {
        /*
         * Keep the service alive.
         *
         * Android/GPS can temporarily stop producing
         * positions.
         */
      },
    );

    _isTracking = true;
  }

  // ============================================================
  // UPLOAD POSITION
  // ============================================================

  Future<void> _uploadPosition(
    int deviceId,
    Position position,
  ) async {
    final location = DeviceLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      altitude: position.altitude,
      speed: position.speed,
      heading: position.heading,
      timestamp:
          position.timestamp ??
          DateTime.now(),
    );

    try {
      await _locationService.sendLocation(
        deviceId: deviceId,
        location: location,
      );
    } catch (_) {
      /*
       * Temporary network failure.
       *
       * We do not kill tracking.
       */
    }
  }

  // ============================================================
  // STOP
  // ============================================================

  Future<void> stop() async {
    await _subscription?.cancel();

    _subscription = null;

    _isTracking = false;

    _deviceId = null;
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  Future<void> dispose() async {
    await stop();
  }
}