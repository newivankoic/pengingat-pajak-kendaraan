import 'package:hive_ce/hive.dart';

/// Penanda kecil di box `settings`.
class SettingsStore {
  SettingsStore(this._box);
  final Box<dynamic> _box;

  bool get onboardingDone => (_box.get('onboardingDone') as bool?) ?? false;
  Future<void> setOnboardingDone() => _box.put('onboardingDone', true);

  bool get notificationsOn => (_box.get('notificationsOn') as bool?) ?? false;
  Future<void> setNotificationsOn(bool v) => _box.put('notificationsOn', v);
}
