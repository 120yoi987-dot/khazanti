import 'dart:async';
import 'dart:convert';

class SecureStorageService {
  final Map<String, String> _encryptedStore = {};

  Future<void> writeSecure({required String key, required String value}) async {
    await Future.delayed(const Duration(milliseconds: 30));
    // Simulate AES-256 string encryption
    final bytes = utf8.encode(value);
    final encrypted = base64.encode(bytes);
    _encryptedStore[key] = encrypted;
  }

  Future<String?> readSecure({required String key}) async {
    await Future.delayed(const Duration(milliseconds: 20));
    final encrypted = _encryptedStore[key];
    if (encrypted == null) return null;
    try {
      final bytes = base64.decode(encrypted);
      return utf8.decode(bytes);
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteSecure({required String key}) async {
    await Future.delayed(const Duration(milliseconds: 20));
    _encryptedStore.remove(key);
  }

  Future<void> clearSecure() async {
    await Future.delayed(const Duration(milliseconds: 40));
    _encryptedStore.clear();
  }
}
