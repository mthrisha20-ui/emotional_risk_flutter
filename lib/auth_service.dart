import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static const String _nameKey = 'mindcare_user_name';
  static const String _emailKey = 'mindcare_user_email';
  static const String _saltKey = 'mindcare_password_salt';
  static const String _hashKey = 'mindcare_password_hash';
  static const String _sessionKey = 'mindcare_session_active';

  static final Pbkdf2 _algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 100000,
    bits: 256,
  );

  static Future<bool> isRegistered() async {
    final email = await _storage.read(key: _emailKey);
    final salt = await _storage.read(key: _saltKey);
    final hash = await _storage.read(key: _hashKey);

    return email != null &&
        email.trim().isNotEmpty &&
        salt != null &&
        hash != null;
  }

  static Future<bool> isLoggedIn() async {
    final session = await _storage.read(key: _sessionKey);
    return session == 'true';
  }

  static Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (await isRegistered()) {
      throw Exception(
        'An account already exists on this device.',
      );
    }

    final salt = _generateSalt();

    final secretKey = await _algorithm.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );

    final passwordHash = await secretKey.extractBytes();

    await _storage.write(
      key: _nameKey,
      value: name.trim(),
    );

    await _storage.write(
      key: _emailKey,
      value: email.trim().toLowerCase(),
    );

    await _storage.write(
      key: _saltKey,
      value: base64Encode(salt),
    );

    await _storage.write(
      key: _hashKey,
      value: base64Encode(passwordHash),
    );

    await _storage.write(
      key: _sessionKey,
      value: 'true',
    );
  }

  static Future<bool> login({
    required String email,
    required String password,
  }) async {
    final savedEmail = await _storage.read(key: _emailKey);
    final savedSalt = await _storage.read(key: _saltKey);
    final savedHash = await _storage.read(key: _hashKey);

    if (savedEmail == null ||
        savedSalt == null ||
        savedHash == null) {
      return false;
    }

    final enteredEmail = email.trim().toLowerCase();
    final storedEmail = savedEmail.trim().toLowerCase();

    if (enteredEmail != storedEmail) {
      return false;
    }

    try {
      final salt = base64Decode(savedSalt);

      final secretKey = await _algorithm.deriveKey(
        secretKey: SecretKey(utf8.encode(password)),
        nonce: salt,
      );

      final enteredHash = await secretKey.extractBytes();
      final originalHash = base64Decode(savedHash);

      final isCorrect = _constantTimeEquals(
        enteredHash,
        originalHash,
      );

      if (isCorrect) {
        await _storage.write(
          key: _sessionKey,
          value: 'true',
        );
      }

      return isCorrect;
    } catch (_) {
      return false;
    }
  }

  static Future<String> getUserName() async {
    return await _storage.read(key: _nameKey) ?? 'User';
  }

  static Future<String> getUserEmail() async {
    return await _storage.read(key: _emailKey) ?? '';
  }

  static Future<void> logout() async {
    await _storage.write(
      key: _sessionKey,
      value: 'false',
    );
  }

  static List<int> _generateSalt() {
    final random = Random.secure();

    return List<int>.generate(
      16,
      (_) => random.nextInt(256),
    );
  }

  static bool _constantTimeEquals(
    List<int> a,
    List<int> b,
  ) {
    if (a.length != b.length) return false;

    int difference = 0;

    for (int i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }

    return difference == 0;
  }
}