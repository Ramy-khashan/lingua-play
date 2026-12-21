import 'package:shared_preferences/shared_preferences.dart';

class PreferenceUtils {
  static SharedPreferences? _prefsInstance;

  static Future<SharedPreferences> init() async {
    _prefsInstance ??= await SharedPreferences.getInstance();
    return _prefsInstance!;
  }

  SharedPreferences get raw => _prefsInstance!;

  Future<bool> setBool(String key, bool value) =>
      _prefsInstance!.setBool(key, value);

  bool? getBool(String key) => _prefsInstance!.getBool(key);

  Future<bool> setString(String key, String value) =>
      _prefsInstance!.setString(key, value);

  String? getString(String key) => _prefsInstance!.getString(key);

  Future<bool> setInt(String key, int value) =>
      _prefsInstance!.setInt(key, value);

  int? getInt(String key) => _prefsInstance!.getInt(key);

  Future<bool> setDouble(String key, double value) =>
      _prefsInstance!.setDouble(key, value);

  double? getDouble(String key) => _prefsInstance!.getDouble(key);

  Future<bool> clear(String key) => _prefsInstance!.remove(key);

  Future<bool> clearAll() => _prefsInstance!.clear();
}
