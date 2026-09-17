import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../shared/widgets/webs_background.dart';
import '../auth/services/auth_service.dart';
import '../devices/services/device_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final DeviceService _deviceService = DeviceService();

  Map<String, dynamic>? _user;
  List<Map<String, dynamic>> _devices = [];
  bool _loading = true;
  bool _deviceRegistrationRunning = false;

  static const Color _darkGreen = Color(0xFF1B5E20);
  static const Color _primaryGreen = Color(0xFF2E7D32);
  static const Color _lightGreen = Color(0xFFE8F5E9);
  static const Color _accentGreen = Color(0xFF4CAF50);
  static const Color _textDark = Color(0xFF1B1B1B);
  static const Color _textLight = Color(0xFF666666);

  @override
  void initState() {
    super.initState();
    _loadHome();
  }

  Future<void> _loadHome() async {
    try {
      final user = await _authService.me();
      if (!mounted) return;
      setState(() {
        _user = _extractUser(user);
      });
      await _loadDevices();
      await _ensureDeviceRegistered();
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
    if (mounted) setState(() => _loading = false);
  }

  Map<String, dynamic> _extractUser(Map<String, dynamic> response) {
    final user = response['user'];
    if (user is Map) return Map<String, dynamic>.from(user);
    return response;
  }

  Future<void> _loadDevices() async {
    try {
      final devices = await _deviceService.getDevices();
      if (!mounted) return;
      setState(() => _devices = devices);
    } catch (_) {}
  }

  Future<void> _ensureDeviceRegistered() async {
    if (_deviceRegistrationRunning) return;
    _deviceRegistrationRunning = true;
    try {
      await _deviceService.registerDevice();
    } catch (e) {
      print('WEBS DEVICE REGISTRATION: $e');
    } finally {
      _deviceRegistrationRunning = false;
    }
  }

  Future<void> _refresh() async => await _loadHome();

  @override
  Widget build(BuildContext context) {
    final name = _user?['name']?.toString();

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Webs',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: _darkGreen.withOpacity(0.95),
        elevation: 0,
        centerTitle: false,
      ),
      body: WebsBackground(
        child: _loading && _user == null
            ? const Center(child: CircularProgressIndicator(color: _primaryGreen))
            : RefreshIndicator(
                color: _primaryGreen,
                onRefresh: _refresh,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 100, 20, 20),
                  children: [
                    _buildWelcome(name),
                    const SizedBox(height: 24),
                    _buildProtectionCard(),
                    const SizedBox(height: 16),
                    _buildDevicesCard(),
                    const SizedBox(height: 16),
                    _buildRecoveryCard(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildWelcome(String? name) {
    final displayName = name != null && name.trim().isNotEmpty ? name.trim() : 'User';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome, $displayName',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: _darkGreen)),
              const SizedBox(height: 8),
              const Text('Protect and find your devices.',
                  style: TextStyle(fontSize: 16, color: _textLight)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(color: _lightGreen, shape: BoxShape.circle),
          child: const Icon(Icons.shield, color: _primaryGreen, size: 28),
        ),
      ],
    );
  }

  Widget _buildProtectionCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: _darkGreen.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
        border: Border.all(color: _lightGreen, width: 2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: _lightGreen, shape: BoxShape.circle),
            child: const Icon(Icons.shield, size: 36, color: _primaryGreen),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Protection Active',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textDark)),
                const SizedBox(height: 4),
                Text('${_devices.length} device(s) registered',
                    style: const TextStyle(fontSize: 14, color: _textLight)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: _textLight),
        ],
      ),
    );
  }

  Widget _buildDevicesCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: _darkGreen.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('My Devices',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _textDark)),
              Text('View All',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _primaryGreen)),
            ],
          ),
          const SizedBox(height: 12),
          if (_devices.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: Text('No devices registered yet.',
                  style: TextStyle(color: _textLight))),
            )
          else
            ..._devices.take(3).map((device) {
              final name = device['name']?.toString() ?? 'Webs Device';
              final isLost = device['is_lost'] == true;
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isLost ? const Color(0xFFFFEBEE) : _lightGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.phone_android,
                          color: isLost ? Colors.red : _primaryGreen, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: const TextStyle(fontSize: 16,
                                  fontWeight: FontWeight.w600, color: _textDark)),
                          const SizedBox(height: 2),
                          Text(isLost ? 'LOST MODE' : 'Protected',
                              style: TextStyle(fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isLost ? Colors.red : _accentGreen)),
                        ],
                      ),
                    ),
                    if (isLost)
                      const Icon(Icons.warning_amber_rounded, color: Colors.red)
                    else
                      const Icon(Icons.check_circle, color: _accentGreen),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildRecoveryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _darkGreen,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: _darkGreen.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Recovery',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          const Text('Find a lost device, view its location, and control Lost Mode.',
              style: TextStyle(fontSize: 14, color: Colors.white70)),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => Navigator.pushNamed(context, WebsRoutes.finding),
            icon: const Icon(Icons.radar, color: _darkGreen),
            label: const Text('Find Device',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _darkGreen)),
            style: FilledButton.styleFrom(
              backgroundColor: _accentGreen,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }
}