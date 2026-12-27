import 'dart:async';

class LocalStorageService {
  final Map<String, dynamic> _memoryStorage = {};

  Future<void> saveString(String key, String value) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _memoryStorage[key] = value;
  }

  Future<String?> getString(String key) async {
    await Future.delayed(const Duration(milliseconds: 30));
    return _memoryStorage[key] as String?;
  }

  Future<void> saveBool(String key, bool value) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _memoryStorage[key] = value;
  }

  Future<bool?> getBool(String key) async {
    await Future.delayed(const Duration(milliseconds: 30));
    return _memoryStorage[key] as bool?;
  }

  Future<void> remove(String key) async {
    await Future.delayed(const Duration(milliseconds: 30));
    _memoryStorage.remove(key);
  }

  Future<void> clearAll() async {
    await Future.delayed(const Duration(milliseconds: 50));
    _memoryStorage.clear();
  }
}
