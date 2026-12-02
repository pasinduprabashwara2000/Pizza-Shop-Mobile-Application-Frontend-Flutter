import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_models.dart';
import 'api_service.dart';

class AuthService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // Signup
  static Future<UserModels> signup(String name, String email, String password,) async {
    final response = await ApiService.post('/auth/signup', {
      'name': name,
      'email': email,
      'password': password,
    });

    await _storage.write(
      key: 'token',
      value: response['token'],
    );

    return UserModels.fromJson(response['user']);

  }

  // Login
  static Future<UserModels> login(String email,String password,) async {
    final response = await ApiService.post('/auth/login', {
      'email': email,
      'password': password,
    });

    await _storage.write(
      key: 'token',
      value: response['token'],
    );

    return UserModels.fromJson(response['user']);

  }


  //GET PROFILE
  static Future<UserModels?> getProfile() async{
    final token = await _storage.read(key: 'token');

    if (token == null){
      return null;
    }

    final response  = await ApiService.get('/auth/me', token);

    return UserModels.fromJson(response['user']);

  }

  //LOGOUT
  static Future<UserModels?> logOut() async{
    await _storage.delete(key: 'token');
  }

  //GET TOKEN
  static Future<String?> getToken() async{
    await _storage.read(key: 'token');
  }

}