import 'package:flutter/material.dart';
import '../core/utils/shared_prefs_helper.dart';
import '../core/constants/app_strings.dart';

class LoginViewModel extends ChangeNotifier {
  String username = "";
  String password = "";
  bool isLoading = false;
  String? errorMessage;

  void setUsername(String value) {
    username = value;
    errorMessage = null;
    notifyListeners();
  }

  void setPassword(String value) {
    password = value;
    errorMessage = null;
    notifyListeners();
  }

  Future<bool> login() async {
    if (username.isEmpty || password.isEmpty) {
      errorMessage = "Please fill in all fields";
      notifyListeners();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();
    
    await Future.delayed(const Duration(seconds: 1));
    
    if (username == AppStrings.defaultUsername && password == AppStrings.defaultPassword) {
      await SharedPrefsHelper.setLogin(true);
      isLoading = false;
      notifyListeners();
      return true;
    } else {
      errorMessage = AppStrings.invalidCredentials;
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }
}
