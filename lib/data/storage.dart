import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenService {
  static const _storage = FlutterSecureStorage();

  static const _tokenKey = 'jwt_token';
  static const _firstName = 'first_name';


  // Save token
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  // Read token
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Delete token
  static Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }


  /////////////
  ///For First Name
  static Future<void> saveName(String name) async {
    await _storage.write(key: _firstName, value: name);
  }
  static Future<String?> getName() async {
    return await _storage.read(key: _firstName);
  }

}
