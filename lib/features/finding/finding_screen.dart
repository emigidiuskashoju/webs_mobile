import 'package:flutter/material.dart';

import '../../shared/widgets/webs_background.dart';
import '../devices/services/device_heartbeat_service.dart';
import '../devices/services/device_service.dart';
import '../devices/services/device_command_service.dart';
import '../location/services/location_tracking_service.dart';

import 'models/recovery_device.dart';
import 'recovery_map.dart';
import 'services/recovery_service.dart';
import 'location_history_screen.dart';
import 'command_screen.dart';

class FindingScreen extends StatefulWidget {
  const FindingScreen({
    super.key,
  });

  @override
  State<FindingScreen> createState() =>
      _FindingScreenState();
}

class _FindingScreenState
    extends State<FindingScreen> {
  // ============================================================
  // SERVICES
  // ============================================================

  final RecoveryService _recoveryService =
      RecoveryService();

  final DeviceService _deviceService =
      DeviceService();

  final DeviceCommandService _commandService =
      DeviceCommandService();

  final DeviceHeartbeatService
      _heartbeatService =
      DeviceHeartbeatService();

  final LocationTrackingService
      _trackingService =
      LocationTrackingService();

  // ============================================================
  // DATA
  // ============================================================

  List<RecoveryDevice> _devices = [];

  RecoveryDevice? _selectedDevice;

  // ============================================================
  // STATE
  // ============================================================

  bool _loading = true;

  bool _refreshing = false;

  bool _commandLoading = false;

  String? _error;

  String? _trackingError;

  // ============================================================
  // COLORS
  // ============================================================

  static const Color _darkGreen =
      Color(0xFF1B5E20);

  static const Color _primaryGreen =
      Color(0xFF2E7D32);

  static const Color _lightGreen =
      Color(0xFFE8F5E9);

  static const Color _textDark =
      Color(0xFF1B1B1B);

  static const Color _textLight =
      Color(0xFF666666);

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _loadDevices();
  }

  // ============================================================
  // LOAD DEVICES
  // ============================================================

  Future<void> _loadDevices() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final devices =
          await _recoveryService
              .getRecoveryDevices();

      if (!mounted) {
        return;
      }

      RecoveryDevice? selected;

      if (_selectedDevice != null) {
        for (final device in devices) {
          if (device.id ==
              _selectedDevice!.id) {
            selected = device;
            break;
          }
        }
      }

      selected ??=
          devices.isNotEmpty
              ? devices.first
              : null;

      setState(() {
        _devices = devices;
        _selectedDevice = selected;
        _loading = false;
      });

      /*
       * Start heartbeat and GPS for the selected
       * physical device.
       *
       * During the current self-device testing this
       * makes the phone immediately communicate with
       * Laravel and upload its GPS location.
       */
      if (selected != null) {
        await _startDeviceServices(
          selected,
        );
      }
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loading = false;
        _error = _cleanError(e);
      });
    }
  }

  // ============================================================
  // START DEVICE SERVICES
  // ============================================================

  Future<void> _startDeviceServices(
    RecoveryDevice device,
  ) async {
    /*
     * HEARTBEAT
     */
    try {
      await _heartbeatService.start(
        deviceId: device.id,
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _error =
              'Heartbeat could not start: '
              '${_cleanError(e)}';
        });
      }
    }

    /*
     * GPS TRACKING
     */
    try {
      setState(() {
        _trackingError = null;
      });

      await _trackingService.start(
        deviceId: device.id,
      );

      /*
       * The location was uploaded.
       *
       * Reload from Laravel so the new
       * latest_location appears immediately.
       */
      await _reloadRecoveryDataSilently();
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _trackingError =
            _cleanError(e);
      });
    }
  }

  // ============================================================
  // SILENT SERVER RELOAD
  // ============================================================

  Future<void>
      _reloadRecoveryDataSilently() async {
    try {
      final devices =
          await _recoveryService
              .getRecoveryDevices();

      if (!mounted) {
        return;
      }

      RecoveryDevice? selected;

      if (_selectedDevice != null) {
        for (final device in devices) {
          if (device.id ==
              _selectedDevice!.id) {
            selected = device;
            break;
          }
        }
      }

      selected ??=
          devices.isNotEmpty
              ? devices.first
              : null;

      setState(() {
        _devices = devices;
        _selectedDevice = selected;
      });
    } catch (_) {
      /*
       * Do not replace good screen data with an
       * error during a silent refresh.
       */
    }
  }

  // ============================================================
  // REFRESH
  // ============================================================

Future<void> _refresh() async {
  if (_refreshing) {
    return;
  }

  setState(() {
    _refreshing = true;
    _error = null;
  });

  try {
    final device = _selectedDevice;

    if (device != null) {
      // Fresh heartbeat.
      try {
        await _deviceService.heartbeat(
          device.id,
        );
      } catch (_) {
        // Background heartbeat will retry.
      }
    }

    // Reload newest server data.
    final devices =
        await _recoveryService
            .getRecoveryDevices();

    if (!mounted) {
      return;
    }

    RecoveryDevice? selected;

    if (_selectedDevice != null) {
      for (final d in devices) {
        if (d.id == _selectedDevice!.id) {
          selected = d;
          break;
        }
      }
    }

    selected ??=
        devices.isNotEmpty
            ? devices.first
            : null;

    setState(() {
      _devices = devices;
      _selectedDevice = selected;
    });
  } catch (e) {
    if (!mounted) {
      return;
    }

    setState(() {
      _error = _cleanError(e);
    });
  } finally {
    if (mounted) {
      setState(() {
        _refreshing = false;
      });
    }
  }
}
  
  // ============================================================
  // COMMANDS
  // ============================================================

  Future<void> _sendCommand(
    String command,
  ) async {
    final device =
        _selectedDevice;

    if (device == null) {
      return;
    }

    setState(() {
      _commandLoading = true;
    });

    try {
      await _commandService.createCommand(
        deviceId: device.id,
        command: command,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            _commandMessage(command),
          ),
          backgroundColor:
              _primaryGreen,
        ),
      );

      await _loadDevices();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
              Text('Command failed: $e'),
          backgroundColor:
              Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _commandLoading = false;
        });
      }
    }
  }

  String _commandMessage(
    String command,
  ) {
    switch (command) {
      case 'request_location':
        return 'Locate Now command sent.';

      case 'start_tracking':
        return 'Start Tracking command sent.';

      case 'stop_tracking':
        return 'Stop Tracking command sent.';

      case 'enable_lost_mode':
        return 'Lost Mode command sent.';

      case 'disable_lost_mode':
        return 'Disable Lost Mode command sent.';

      default:
        return 'Command sent.';
    }
  }

  // ============================================================
  // ERROR CLEANING
  // ============================================================

  String _cleanError(
    Object error,
  ) {
    return error
        .toString()
        .replaceFirst(
          'Exception: ',
          '',
        )
        .replaceFirst(
          'ApiException: ',
          '',
        );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          Colors.transparent,

      extendBodyBehindAppBar: true,

      appBar: AppBar(
        title: const Text(
          'Finding',
          style: TextStyle(
            fontWeight:
                FontWeight.bold,
            color: Colors.white,
          ),
        ),

        backgroundColor:
            _darkGreen.withOpacity(0.95),

        elevation: 0,

        actions: [
          IconButton(
            onPressed:
                _refreshing
                    ? null
                    : _refresh,
            icon: _refreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(
                    Icons.refresh,
                    color: Colors.white,
                  ),
          ),
        ],
      ),

      body: WebsBackground(
        child: _buildBody(),
      ),
    );
  }

  // ============================================================
  // BODY
  // ============================================================

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child:
            CircularProgressIndicator(
          color: _primaryGreen,
        ),
      );
    }

    if (_error != null &&
        _devices.isEmpty) {
      return Center(
        child: Padding(
          padding:
              const EdgeInsets.all(24),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 60,
                color: Colors.redAccent,
              ),

              const SizedBox(
                height: 16,
              ),

              Text(
                _error!,
                textAlign:
                    TextAlign.center,
              ),

              const SizedBox(
                height: 24,
              ),

              FilledButton(
                onPressed:
                    _loadDevices,
                child:
                    const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_devices.isEmpty) {
      return const Center(
        child: Text(
          'No Webs devices found.',
          style: TextStyle(
            fontSize: 16,
            color: _textLight,
          ),
        ),
      );
    }

    final device =
        _selectedDevice!;

    return RefreshIndicator(
      color: _primaryGreen,

      onRefresh: _refresh,

      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),

        padding:
            const EdgeInsets.fromLTRB(
          16,
          100,
          16,
          24,
        ),

        children: [
          _buildDeviceSelector(),

          const SizedBox(
            height: 16,
          ),

          _buildStatusCard(device),

          const SizedBox(
            height: 16,
          ),

          _buildMap(device),

          const SizedBox(
            height: 16,
          ),

          _buildLocationCard(device),

          if (_trackingError != null) ...[
            const SizedBox(
              height: 12,
            ),
            _buildTrackingError(),
          ],

          const SizedBox(
            height: 16,
          ),

          _buildActions(device),

          const SizedBox(
            height: 16,
          ),

          _buildHistoryButton(device),

          const SizedBox(
            height: 8,
          ),

          _buildCommandsButton(device),
        ],
      ),
    );
  }

  // ============================================================
  // DEVICE SELECTOR
  // ============================================================

  Widget _buildDeviceSelector() {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 4,
      ),

      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _darkGreen
                .withOpacity(0.05),
            blurRadius: 10,
            offset:
                const Offset(0, 4),
          ),
        ],
      ),

      child:
          DropdownButtonFormField<
              RecoveryDevice>(
        initialValue:
            _selectedDevice,

        decoration:
            const InputDecoration(
          labelText: 'Device',

          prefixIcon:
              Icon(
            Icons.devices,
            color: _primaryGreen,
          ),

          border:
              InputBorder.none,

          contentPadding:
              EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),

        dropdownColor:
            Colors.white,

        isExpanded: true,

        icon: const Icon(
          Icons.keyboard_arrow_down,
          color: _primaryGreen,
        ),

        items: _devices
            .map(
              (device) =>
                  DropdownMenuItem<
                      RecoveryDevice>(
                value: device,

                child: Text(
                  device.name,

                  maxLines: 1,

                  overflow:
                      TextOverflow.ellipsis,

                  style:
                      const TextStyle(
                    color:
                        _textDark,
                  ),
                ),
              ),
            )
            .toList(),

        onChanged:
            (device) async {
          if (device == null) {
            return;
          }

          setState(() {
            _selectedDevice =
                device;
          });

          await _startDeviceServices(
            device,
          );
        },
      ),
    );
  }

  // ============================================================
  // STATUS CARD
  // ============================================================

  Widget _buildStatusCard(
    RecoveryDevice device,
  ) {
    final online =
        device.isOnline;

    final recentlySeen =
        device.wasRecentlySeen;

    IconData icon;

    String message;

    Color cardColor;

    if (online) {
      icon = Icons.wifi;
      message = 'Device Online';
      cardColor = _darkGreen;
    } else if (recentlySeen) {
      icon = Icons.schedule;
      message = 'Recently Seen';
      cardColor =
          Colors.orange.shade800;
    } else {
      icon = Icons.cloud_off;
      message = 'Device Offline';
      cardColor =
          Colors.grey.shade800;
    }

    if (device.isLost) {
      cardColor =
          Colors.red.shade900;
    }

    return Container(
      padding:
          const EdgeInsets.all(20),

      decoration:
          BoxDecoration(
        color: cardColor,
        borderRadius:
            BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: cardColor
                .withOpacity(0.3),
            blurRadius: 15,
            offset:
                const Offset(0, 5),
          ),
        ],
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Container(
            padding:
                const EdgeInsets.all(12),

            decoration:
                BoxDecoration(
              color: Colors.white
                  .withOpacity(0.2),
              shape:
                  BoxShape.circle,
            ),

            child: Icon(
              icon,
              size: 36,
              color: Colors.white,
            ),
          ),

          const SizedBox(
            width: 16,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  message,

                  maxLines: 1,

                  overflow:
                      TextOverflow.ellipsis,

                  style:
                      const TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.bold,
                    color:
                        Colors.white,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  device.name,

                  maxLines: 1,

                  overflow:
                      TextOverflow.ellipsis,

                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white
                        .withOpacity(
                      0.8,
                    ),
                  ),
                ),

                const SizedBox(
                  height: 6,
                ),

                Text(
                  'Last seen: '
                  '${device.lastSeenText}',

                  maxLines: 1,

                  overflow:
                      TextOverflow.ellipsis,

                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white
                        .withOpacity(
                      0.75,
                    ),
                  ),
                ),

                if (device.isLost)
                  Padding(
                    padding:
                        const EdgeInsets
                            .only(
                      top: 8,
                    ),

                    child: Container(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),

                      decoration:
                          BoxDecoration(
                        color:
                            Colors.redAccent,
                        borderRadius:
                            BorderRadius
                                .circular(
                          8,
                        ),
                      ),

                      child:
                          const Text(
                        'LOST MODE ACTIVE',
                        style:
                            TextStyle(
                          fontSize: 11,
                          fontWeight:
                              FontWeight.bold,
                          color:
                              Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MAP
  // ============================================================

  Widget _buildMap(
    RecoveryDevice device,
  ) {
    if (!device.hasLocation) {
      return Container(
        height: 320,

        decoration:
            BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(20),
          border: Border.all(
            color: _lightGreen,
            width: 2,
          ),
        ),

        child: const Center(
          child: Column(
            mainAxisSize:
                MainAxisSize.min,

            children: [
              Icon(
                Icons.location_searching,
                size: 60,
                color: _primaryGreen,
              ),

              SizedBox(
                height: 16,
              ),

              Text(
                'Waiting for device location...',
                style: TextStyle(
                  color: _textLight,
                  fontSize: 16,
                ),
              ),

              SizedBox(
                height: 6,
              ),

              Text(
                'Webs is requesting a fresh GPS location.',
                textAlign:
                    TextAlign.center,
                style: TextStyle(
                  color: _textLight,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius:
          BorderRadius.circular(20),

      child: SizedBox(
        height: 320,

        child: RecoveryMap(
          latitude:
              device.latitude!,
          longitude:
              device.longitude!,
          accuracy:
              device.accuracy,
        ),
      ),
    );
  }

  // ============================================================
  // LOCATION CARD
  // ============================================================

  Widget _buildLocationCard(
    RecoveryDevice device,
  ) {
    if (!device.hasLocation) {
      return Container(
        padding:
            const EdgeInsets.all(16),

        decoration:
            BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(20),
          border: Border.all(
            color: _lightGreen,
            width: 2,
          ),
        ),

        child: Row(
          children: [
            Container(
              padding:
                  const EdgeInsets.all(12),

              decoration:
                  const BoxDecoration(
                color: _lightGreen,
                shape:
                    BoxShape.circle,
              ),

              child: const Icon(
                Icons.location_off,
                color:
                    _primaryGreen,
              ),
            ),

            const SizedBox(
              width: 16,
            ),

            const Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [
                  Text(
                    'No location yet',
                    style:
                        TextStyle(
                      fontWeight:
                          FontWeight.bold,
                      fontSize: 16,
                      color:
                          _textDark,
                    ),
                  ),

                  SizedBox(
                    height: 4,
                  ),

                  Text(
                    'Waiting for the phone to upload its GPS location.',
                    style:
                        TextStyle(
                      color:
                          _textLight,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _darkGreen
                .withOpacity(0.05),
            blurRadius: 15,
            offset:
                const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        children: [
          _buildDetailRow(
            Icons.location_on,
            'Last known location',
            '${device.latitude}, '
                '${device.longitude}',
          ),

          if (device.accuracy != null)
            _buildDetailRow(
              Icons.gps_fixed,
              'Accuracy',
              '${device.accuracy!.toStringAsFixed(1)} m',
            ),

          if (device.locationRecordedAt !=
              null)
            _buildDetailRow(
              Icons.access_time,
              'Recorded',
              _formatDate(
                device.locationRecordedAt,
              ),
              isLast: true,
            ),
        ],
      ),
    );
  }

  // ============================================================
  // DETAIL ROW
  // ============================================================

  Widget _buildDetailRow(
    IconData icon,
    String title,
    String subtitle, {
    bool isLast = false,
  }) {
    return Column(
      children: [
        Padding(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),

          child: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.all(10),

                decoration:
                    const BoxDecoration(
                  color: _lightGreen,
                  shape:
                      BoxShape.circle,
                ),

                child: Icon(
                  icon,
                  color:
                      _primaryGreen,
                  size: 20,
                ),
              ),

              const SizedBox(
                width: 16,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [
                    Text(
                      title,

                      maxLines: 1,

                      overflow:
                          TextOverflow.ellipsis,

                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight.w600,
                        fontSize: 14,
                        color:
                            _textDark,
                      ),
                    ),

                    const SizedBox(
                      height: 2,
                    ),

                    Text(
                      subtitle,

                      maxLines: 2,

                      overflow:
                          TextOverflow.ellipsis,

                      style:
                          const TextStyle(
                        fontSize: 13,
                        color:
                            _textLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        if (!isLast)
          const Divider(
            height: 1,
            indent: 70,
            endIndent: 16,
          ),
      ],
    );
  }

  // ============================================================
  // TRACKING ERROR
  // ============================================================

  Widget _buildTrackingError() {
    return Container(
      padding:
          const EdgeInsets.all(14),

      decoration:
          BoxDecoration(
        color:
            Colors.orange.withOpacity(
          0.08,
        ),
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color:
              Colors.orange.withOpacity(
            0.25,
          ),
        ),
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          const Icon(
            Icons.location_disabled,
            color:
                Colors.orange,
          ),

          const SizedBox(
            width: 10,
          ),

          Expanded(
            child: Text(
              'Location tracking: '
              '$_trackingError',

              style:
                  const TextStyle(
                color:
                    Colors.orange,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ACTIONS
  // ============================================================

  Widget _buildActions(
    RecoveryDevice device,
  ) {
    return Container(
      padding:
          const EdgeInsets.all(20),

      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _darkGreen
                .withOpacity(0.05),
            blurRadius: 15,
            offset:
                const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment
                .stretch,

        children: [
          const Text(
            'Remote Control',
            style:
                TextStyle(
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
              color:
                  _darkGreen,
            ),
          ),

          const SizedBox(
            height: 16,
          ),

          FilledButton.icon(
            onPressed:
                _commandLoading
                    ? null
                    : () =>
                        _sendCommand(
                          'request_location',
                        ),

            icon:
                const Icon(
              Icons.my_location,
            ),

            label:
                const Text(
              'Locate Now',
            ),

            style:
                FilledButton.styleFrom(
              backgroundColor:
                  _primaryGreen,
              padding:
                  const EdgeInsets
                      .symmetric(
                vertical: 14,
              ),
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  12,
                ),
              ),
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          OutlinedButton.icon(
            onPressed:
                _commandLoading
                    ? null
                    : () =>
                        _sendCommand(
                          'start_tracking',
                        ),

            icon:
                const Icon(
              Icons.gps_fixed,
              color:
                  _primaryGreen,
            ),

            label:
                const Text(
              'Start Tracking',
              style:
                  TextStyle(
                color:
                    _primaryGreen,
              ),
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          OutlinedButton.icon(
            onPressed:
                _commandLoading
                    ? null
                    : () =>
                        _sendCommand(
                          'stop_tracking',
                        ),

            icon:
                const Icon(
              Icons.gps_off,
              color:
                  _textLight,
            ),

            label:
                const Text(
              'Stop Tracking',
              style:
                  TextStyle(
                color:
                    _textLight,
              ),
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          FilledButton.tonalIcon(
            onPressed:
                _commandLoading
                    ? null
                    : () =>
                        _sendCommand(
                          device.isLost
                              ? 'disable_lost_mode'
                              : 'enable_lost_mode',
                        ),

            icon:
                const Icon(
              Icons.warning_amber,
              color:
                  Colors.red,
            ),

            label:
                Text(
              device.isLost
                  ? 'Disable Lost Mode'
                  : 'Enable Lost Mode',

              style:
                  const TextStyle(
                color:
                    Colors.red,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HISTORY
  // ============================================================

  Widget _buildHistoryButton(
    RecoveryDevice device,
  ) {
    return OutlinedButton.icon(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                LocationHistoryScreen(
              device: device,
            ),
          ),
        );
      },

      icon:
          const Icon(
        Icons.timeline,
        color:
            _primaryGreen,
      ),

      label:
          const Text(
        'Location History',
        style:
            TextStyle(
          color:
              _primaryGreen,
          fontWeight:
              FontWeight.w600,
        ),
      ),
    );
  }

  // ============================================================
  // COMMAND STATUS
  // ============================================================

  Widget _buildCommandsButton(
    RecoveryDevice device,
  ) {
    return OutlinedButton.icon(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                CommandScreen(
              device: device,
            ),
          ),
        );
      },

      icon:
          const Icon(
        Icons.terminal,
        color:
            _primaryGreen,
      ),

      label:
          const Text(
        'Command Status',
        style:
            TextStyle(
          color:
              _primaryGreen,
          fontWeight:
              FontWeight.w600,
        ),
      ),
    );
  }

  // ============================================================
  // DATE FORMAT
  // ============================================================

  String _formatDate(
    DateTime? date,
  ) {
    if (date == null) {
      return 'Unknown';
    }

    final local =
        date.toLocal();

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}:'
        '${local.second.toString().padLeft(2, '0')}';
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    /*
     * Stop only the services created by this Finding screen.
     *
     * The actual Lost Mode service has its own lifecycle.
     */
    _heartbeatService.dispose();

    _trackingService.stop();

    super.dispose();
  }
}