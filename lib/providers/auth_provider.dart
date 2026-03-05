import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _error;

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final ApiService _api = ApiService();

  Future<void> loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString('server_url');
    final email = prefs.getString('email');
    final password = prefs.getString('password');
    final companyId = prefs.getInt('company_id') ?? 1;

    if (url != null && email != null && password != null) {
      _api.configure(
        baseUrl: url,
        email: email,
        password: password,
        companyId: companyId,
      );

      _isLoading = true;
      notifyListeners();

      final ok = await _api.testConnection();
      _isLoggedIn = ok;
      _isLoading = false;
      if (!ok) _error = 'Connexion échouée avec les identifiants sauvegardés';
      notifyListeners();
    }
  }

  Future<bool> login({
    required String serverUrl,
    required String email,
    required String password,
    int companyId = 1,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _api.configure(
      baseUrl: serverUrl,
      email: email,
      password: password,
      companyId: companyId,
    );

    try {
      final ok = await _api.testConnection();
      if (ok) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('server_url', serverUrl);
        await prefs.setString('email', email);
        await prefs.setString('password', password);
        await prefs.setInt('company_id', companyId);

        _isLoggedIn = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = 'Échec de connexion. Vérifiez vos identifiants.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _isLoggedIn = false;
    _error = null;
    notifyListeners();
  }
}
