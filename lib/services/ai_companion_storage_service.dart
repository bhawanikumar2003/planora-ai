import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ai_companion_profile.dart';

class AiCompanionStorageService {
  static const _prefix = 'planora_ai_profile_';

  Future<AiCompanionProfile> restoreProfile(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_prefix$userId');
    if (raw == null || raw.isEmpty) {
      return AiCompanionProfile.initial();
    }
    return AiCompanionProfile.fromMap(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveProfile(String userId, AiCompanionProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix$userId', jsonEncode(profile.toMap()));
  }
}
