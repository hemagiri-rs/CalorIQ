import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';

class UserProvider extends ChangeNotifier {
  static const String _profileKey = 'user_profile';

  UserProfile? _profile;
  bool _loading = true;

  UserProfile? get profile => _profile;
  bool get isLoading => _loading;
  bool get hasProfile => _profile != null;
  double get dailyCaloriesTarget => _profile?.dailyCaloriesTarget ?? 0;
  MacroTargets get macroTargets => _profile?.macroTargets ?? const MacroTargets(protein: 0, carbs: 0, fat: 0);

  Future<void> load() async {
    _loading = true;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw != null) {
      _profile = UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
    _profile = profile;
    notifyListeners();
  }

  Future<void> clearProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
    _profile = null;
    notifyListeners();
  }
}