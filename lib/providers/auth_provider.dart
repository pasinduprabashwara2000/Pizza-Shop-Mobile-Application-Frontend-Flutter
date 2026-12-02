import 'package:flutter/material.dart';
import '../models/user_models.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModels? user;

  bool isLoading = false;
  String? errorMessage;

  bool get isAuthenticated => user != null;

  // CHECK AUTH
  Future<void> checkAuth() async {
    try {
      user = await AuthService.getProfile();
    } catch (_) {
      await AuthService.logOut();
      user = null;
    }

    notifyListeners();
  }

  // LOGIN
  Future<bool> login(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      user = await AuthService.login(email, password);
      return true;
    } catch (error) {
      errorMessage = 'Login Failed';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // SIGN UP
  Future<bool> signup(String name, String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      user = await AuthService.signup(name, email, password);
      return true;
    } catch (error) {
      errorMessage = 'Signup Failed';
      user = null;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await AuthService.logOut();
    user = null;
    notifyListeners();
  }
}