
import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static const String _saltKey = 'archive_pin_salt';
  static const String _hashKey = 'archive_pin_hash';

  static const int _iterations = 100000;

  final Pbkdf2 _algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: _iterations,
    bits: 256,
  );

  Future<bool> hasPin() async {
    final salt = await _storage.read(key: _saltKey);
    final hash = await _storage.read(key: _hashKey);

    return salt != null && hash != null;
  }

  Future<void> setPin(String pin) async {
    if (!_isValidPin(pin)) {
      throw ArgumentError('PIN must contain exactly 6 digits.');
    }

    final random = Random.secure();
    final salt = List<int>.generate(
      16,
      (_) => random.nextInt(256),
    );

    final verifier = await _derivePinHash(pin, salt);

    await _storage.write(
      key: _saltKey,
      value: base64Encode(salt),
    );

    await _storage.write(
      key: _hashKey,
      value: base64Encode(verifier),
    );
  }

  Future<bool> verifyPin(String pin) async {
    if (!_isValidPin(pin)) return false;

    final storedSalt = await _storage.read(key: _saltKey);
    final storedHash = await _storage.read(key: _hashKey);

    if (storedSalt == null || storedHash == null) {
      return false;
    }

    try {
      final salt = base64Decode(storedSalt);
      final expectedHash = base64Decode(storedHash);
      final actualHash = await _derivePinHash(pin, salt);

      return _constantTimeEquals(actualHash, expectedHash);
    } catch (_) {
      return false;
    }
  }

  Future<List<int>> _derivePinHash(
    String pin,
    List<int> salt,
  ) async {
    final key = await _algorithm.deriveKey(
      secretKey: SecretKey(utf8.encode(pin)),
      nonce: salt,
    );

    return key.extractBytes();
  }

  bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;

    var difference = 0;

    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }

    return difference == 0;
  }

  bool _isValidPin(String pin) {
    return RegExp(r'^\d{6}$').hasMatch(pin);
  }
}
