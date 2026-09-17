import 'package:flutter/material.dart';

import '../../shared/widgets/webs_background.dart';
import 'services/device_service.dart';
import 'device_details_screen.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  final DeviceService _deviceService = DeviceService();
  List<Map<String, dynamic>> _devices = [];
  bool _loading = true;

  static const Color _darkGreen = Color(0xFF1B5E20);
  static const Color _primaryGreen = Color(0xFF2E7D32);
  static const Color _lightGreen = Color(0xFFE8F5E9);
  static const Color _accentGreen = Color(0xFF4CAF50);
  static const Color _textDark = Color(0xFF1B1B1B);
  static const Color _textLight = Color(0xFF666666);

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    setState(() => _loading = true);
    try {
      final devices = await _deviceService.getDevices();
      if (!mounted) return;
      setState(() { _devices = devices; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Unable to load devices: $e'),
        backgroundColor: Colors.redAccent,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('My Devices',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: _darkGreen.withOpacity(0.95),
        elevation: 0,
        centerTitle: false,
      ),
      body: WebsBackground(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: _primaryGreen))
            : RefreshIndicator(
                color: _primaryGreen,
                onRefresh: _loadDevices,
                child: _devices.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 100, 16, 16),
                        itemCount: _devices.length,
                        itemBuilder: (context, i) => _buildDevice(_devices[i]),
                      ),
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.25),
        const Icon(Icons.devices_other, size: 80, color: _lightGreen),
        const SizedBox(height: 16),
        const Center(child: Text('No devices registered.',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: _textLight))),
        const SizedBox(height: 8),
        const Center(child: Text('Pull down to refresh.',
            style: TextStyle(fontSize: 14, color: _textLight))),
      ],
    );
  }

  Widget _buildDevice(Map<String, dynamic> data) {
    final id = int.parse(data['id'].toString());
    final name = data['name']?.toString() ?? 'Webs Device';
    final platform = data['platform']?.toString() ?? 'unknown';
    final lost = data['is_lost'] == true;

    IconData platformIcon = Icons.devices;
    if (platform == 'android') platformIcon = Icons.android;
    else if (platform == 'ios') platformIcon = Icons.phone_iphone;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: _darkGreen.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
        border: Border.all(color: lost ? Colors.red.withOpacity(0.2) : _lightGreen, width: 2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => DeviceDetailsScreen(deviceId: id, deviceName: name),
          )),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: lost ? const Color(0xFFFFEBEE) : _lightGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(platformIcon, color: lost ? Colors.red : _primaryGreen, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textDark),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: lost ? const Color(0xFFFFEBEE) : _lightGreen,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(lost ? 'LOST MODE' : 'PROTECTED',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold,
                                    color: lost ? Colors.red : _accentGreen)),
                          ),
                          const SizedBox(width: 8),
                          Text(platform.toUpperCase(),
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _textLight)),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: _textLight),
              ],
            ),
          ),
        ),
      ),
    );
  }
}