import 'package:hive_ce/hive.dart';

import '../models/vehicle.dart';

/// Akses data kendaraan. Screen hanya bicara dengan interface ini.
abstract class VehicleRepository {
  /// Diurutkan dari jatuh tempo terdekat (yang terlambat paling lama di atas).
  List<Vehicle> getAll();
  Vehicle? getById(String id);
  Future<void> save(Vehicle v);
  Future<void> delete(String id);
  bool plateExists(String plate, {String? exceptId});
  Future<int> nextNotificationId();
}

class HiveVehicleRepository implements VehicleRepository {
  HiveVehicleRepository(this._box, this._settings);

  final Box<dynamic> _box;
  final Box<dynamic> _settings;

  static Map<String, dynamic> _cast(dynamic raw) => Map<String, dynamic>.from(raw as Map);

  @override
  List<Vehicle> getAll() {
    final list = _box.values.map((e) => Vehicle.fromMap(_cast(e))).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  @override
  Vehicle? getById(String id) {
    final raw = _box.get(id);
    return raw == null ? null : Vehicle.fromMap(_cast(raw));
  }

  @override
  Future<void> save(Vehicle v) => _box.put(v.id, v.toMap());

  @override
  Future<void> delete(String id) => _box.delete(id);

  @override
  bool plateExists(String plate, {String? exceptId}) => getAll().any((v) => v.plateNumber == plate && v.id != exceptId);

  @override
  Future<int> nextNotificationId() async {
    final id = (_settings.get('nextNotificationId') as int?) ?? 1;
    await _settings.put('nextNotificationId', id + 1);
    return id;
  }
}
