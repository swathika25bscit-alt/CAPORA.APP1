import '../../../../core/network/api_client.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _ds;
  final ApiClient? _api;
  AuthRepositoryImpl(this._ds, [this._api]);

  @override
  Future<User?> currentUser() => _ds.read();

  @override
  Future<User> login(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      throw ArgumentError('Email and password are required');
    }
    if (_api != null) {
      try {
        final res = await _api!.post('/auth/login', {
          'email': email.trim(),
          'password': password,
        });
        final user = User.fromJson(res as Map<String, dynamic>);
        await _ds.write(user);
        return user;
      } on ApiException catch (e) {
        if (e.statusCode == 401 || e.statusCode == 400) {
          throw Exception('Invalid email or password');
        }
      } catch (_) {
        // Offline fallback below
      }
    }

    final name = email.split('@').first.replaceAll(RegExp(r'[._]'), ' ');
    final role = email.toLowerCase().contains('admin') ? 'Coordinator' : 'Responder';
    final user = User(
      id: 'LOCAL',
      name: name.isEmpty ? 'Responder' : name,
      role: role,
      email: email.trim(),
    );
    await _ds.write(user);
    return user;
  }

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    String role = 'Responder',
  }) async {
    if (_api != null) {
      try {
        final res = await _api!.post('/auth/register', {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'phone': phone.trim(),
          'role': role,
        });
        final user = User.fromJson(res as Map<String, dynamic>);
        await _ds.write(user);
        return user;
      } on ApiException catch (e) {
        throw Exception(e.message);
      } catch (_) {
        // Offline fallback below
      }
    }

    final user = User(
      id: 'LOCAL',
      name: name.trim(),
      role: role,
      email: email.trim(),
      phone: phone.trim(),
    );
    await _ds.write(user);
    return user;
  }

  @override
  Future<User> updateProfile({
    required String userId,
    required String name,
    required String phone,
    required String role,
  }) async {
    final current = await _ds.read();
    if (_api != null && userId.isNotEmpty && userId != 'LOCAL') {
      try {
        final res = await _api!.put('/auth/profile/$userId', {
          'name': name.trim(),
          'phone': phone.trim(),
          'role': role,
        });
        final updated = User.fromJson(res as Map<String, dynamic>);
        await _ds.write(updated);
        return updated;
      } catch (_) {}
    }
    final updated = User(
      id: current?.id ?? userId,
      name: name.trim(),
      role: role,
      email: current?.email ?? '',
      phone: phone.trim(),
    );
    await _ds.write(updated);
    return updated;
  }

  @override
  Future<void> logout() async {
    if (_api != null) {
      try {
        await _api!.post('/auth/logout', {});
      } catch (_) {}
    }
    await _ds.clear();
  }
}
