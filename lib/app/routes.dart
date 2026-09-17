import 'package:flutter/material.dart';

import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/devices/devices_screen.dart';
import '../features/finding/finding_screen.dart';
import '../features/location/location_screen.dart';
import '../features/lost_mode/lost_mode_screen.dart';
import '../features/profile/profile_screen.dart';
import 'app_shell.dart';

class WebsRoutes {
  static const String home = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String devices = '/devices';
  static const String location = '/location';
  static const String lostMode = '/lost-mode';
  static const String finding = '/finding';
  static const String profile = '/profile';

  static final Map<String, WidgetBuilder>
      routes = {
    home: (_) =>
        const WebsAppShell(),

    login: (_) =>
        const LoginScreen(),

    register: (_) =>
        const RegisterScreen(),

    devices: (_) =>
        const DevicesScreen(),

    location: (_) =>
        const LocationScreen(),

    lostMode: (_) =>
        const LostModeScreen(),

    finding: (_) =>
        const FindingScreen(),

    profile: (_) =>
        const ProfileScreen(),
  };
}