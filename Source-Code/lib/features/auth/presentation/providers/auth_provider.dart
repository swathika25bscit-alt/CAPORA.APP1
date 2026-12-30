import 'package:flutter/foundation.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login.dart';
import '../../domain/usecases/logout.dart';

class AuthProvider extends ChangeNotifier {
  final Login _login;
  final Logout _logout;
  final AuthRepository _repo;
  AuthProvider(this._login, this._logout, this._repo);

  User? _user;
  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isCoordinator => (_user?.role.toLowerCase() ?? '') == 'coordinator';

  Future<void> restore() async {
    _user = await _repo.currentUser();
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _user = await _login(email, password);
    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    String role = 'Responder',
  }) async {
    _user = await _repo.register(
      name: name,
      email: email,
      password: password,
      phone: phone,
      role: role,
    );
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String role,
  }) async {
    final uid = _user?.id.isNotEmpty == true ? _user!.id : (_user?.email ?? '');
    _user = await _repo.updateProfile(
      userId: uid,
      name: name,
      phone: phone,
      role: role,
    );
    notifyListeners();
  }

  Future<void> logout() async {
    await _logout();
    _user = null;
    notifyListeners();
  }
}
