import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  AuthService(this._storage);
  final FlutterSecureStorage _storage;

  static const _kEmail = 'auth_email';
  static const _kPin = 'auth_pin';
  static const _kRemember = 'remember_me';

  Future<bool> isSignedIn() async {
    final remember = await _storage.read(key: _kRemember);
    if (remember != 'true') return false;
    final email = await _storage.read(key: _kEmail);
    final pin = await _storage.read(key: _kPin);
    return email != null && pin != null && email.isNotEmpty && pin.isNotEmpty;
  }

  Future<void> signIn({required String email, required String pin, required bool rememberMe}) async {
    if (rememberMe) {
      await _storage.write(key: _kEmail, value: email);
      await _storage.write(key: _kPin, value: pin);
      await _storage.write(key: _kRemember, value: 'true');
    } else {
      await _storage.delete(key: _kEmail);
      await _storage.delete(key: _kPin);
      await _storage.write(key: _kRemember, value: 'false');
    }
  }

  Future<void> signOut() async {
    await _storage.delete(key: _kEmail);
    await _storage.delete(key: _kPin);
    await _storage.write(key: _kRemember, value: 'false');
  }

  Future<String?> currentEmail() => _storage.read(key: _kEmail);
}
