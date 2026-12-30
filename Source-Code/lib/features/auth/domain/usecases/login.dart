import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class Login {
  final AuthRepository _repo;
  Login(this._repo);
  Future<User> call(String email, String password) => _repo.login(email, password);
}
