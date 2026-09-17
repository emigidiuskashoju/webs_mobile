import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../shared/widgets/webs_background.dart';
import '../auth/services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  Map<String, dynamic>? _user;
  bool _loading = true;

  static const Color _darkGreen = Color(0xFF1B5E20);
  static const Color _primaryGreen = Color(0xFF2E7D32);
  static const Color _lightGreen = Color(0xFFE8F5E9);
  static const Color _textDark = Color(0xFF1B1B1B);
  static const Color _textLight = Color(0xFF666666);

  @override
  void initState() { super.initState(); _loadProfile(); }

  Future<void> _loadProfile() async {
    try {
      final user = await _authService.me();
      if (!mounted) return;
      setState(() { _user = user; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    try { await _authService.logout(); } catch (_) {}
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, WebsRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Profile',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: _darkGreen.withOpacity(0.95),
        elevation: 0,
        centerTitle: false,
      ),
      body: WebsBackground(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: _primaryGreen))
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 100, 20, 20),
                children: [
                  _buildProfileHeader(),
                  const SizedBox(height: 24),
                  _buildFeatureCard(Icons.security, 'Security',
                      'Webs device identity and authentication are enabled.'),
                  const SizedBox(height: 12),
                  _buildFeatureCard(Icons.devices, 'Device Recovery',
                      'GPS, Lost Mode, background tracking and offline synchronization.'),
                  const SizedBox(height: 32),
                  _buildLogoutButton(),
                  const SizedBox(height: 16),
                ],
              ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final name = _user?['name']?.toString() ?? 'Webs User';
    final email = _user?['email']?.toString() ?? '';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _darkGreen,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: _darkGreen.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
          ),
          child: const Icon(Icons.person, size: 40, color: Colors.white),
        ),
        const SizedBox(width: 20),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: const TextStyle(fontSize: 22,
              fontWeight: FontWeight.bold, color: Colors.white),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 6),
          Text(email, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.8)),
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ])),
      ]),
    );
  }

  Widget _buildFeatureCard(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: _darkGreen.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
        border: Border.all(color: _lightGreen, width: 2),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: _lightGreen, shape: BoxShape.circle),
            child: Icon(icon, color: _primaryGreen, size: 24)),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textDark)),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(fontSize: 13, color: _textLight, height: 1.4)),
        ])),
      ]),
    );
  }

  Widget _buildLogoutButton() {
    return OutlinedButton.icon(
      onPressed: _logout,
      icon: const Icon(Icons.logout, color: Colors.redAccent),
      label: const Text('Logout',
          style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16)),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Colors.redAccent, width: 2),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}