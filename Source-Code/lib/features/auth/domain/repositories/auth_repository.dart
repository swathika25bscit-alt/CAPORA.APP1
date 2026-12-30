import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> currentUser();
  Future<User> login(String email, String password);
  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    String role = 'Responder',
  });
  Future<User> updateProfile({
    required String userId,
    required String name,
    required String phone,
    required String role,
  });
  Future<void> logout();
}
