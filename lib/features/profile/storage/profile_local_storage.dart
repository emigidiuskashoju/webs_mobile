import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/local_profile.dart';

class ProfileLocalStorage {
  static const String _profileKey = 'webs_local_profile';

  Future<void> saveProfile(LocalProfile profile) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<LocalProfile?> getProfile() async {
    final preferences = await SharedPreferences.getInstance();

    final value = preferences.getString(_profileKey);

    if (value == null || value.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(value);

      if (decoded is! Map<String, dynamic>) {
        return null;
      }

      return LocalProfile.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteProfile() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_profileKey);
  }

  Future<bool> hasProfile() async {
    final profile = await getProfile();

    return profile != null;
  }
}
