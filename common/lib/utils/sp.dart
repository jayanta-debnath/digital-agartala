import 'package:shared_preferences/shared_preferences.dart';

class SP {
  static final SP _instance = SP._internal();

  factory SP() {
    return _instance;
  }

  SP._internal();

  Future<String?> read(String key) async =>
      SharedPreferences.getInstance().then(
        // ignore: await_only_futures
        (prefs) async => await prefs.getString(key),
      );

  Future<void> write(String key, String value) async =>
      SharedPreferences.getInstance().then(
        (prefs) async => await prefs.setString(key, value),
      );

  Future<void> delete(String key) async => SharedPreferences.getInstance().then(
    (prefs) async => await prefs.remove(key),
  );
}
