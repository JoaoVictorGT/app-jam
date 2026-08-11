import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/api_exception.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

enum AuthFailure { invalidCredentials, emailInUse, network, unknown }

class AuthController extends ChangeNotifier {
  AuthController(this._authService);

  final AuthService _authService;

  AuthStatus status = AuthStatus.unknown;
  UserModel? currentUser;
  bool isSubmitting = false;
  AuthFailure? lastFailure;

  bool get needsOnboarding => currentUser != null && currentUser!.instruments.isEmpty;

  /// Tenta restaurar a sessão a partir do token salvo. Deve ser chamado
  /// uma vez na inicialização do app.
  Future<void> bootstrap() async {
    try {
      final user = await _authService.fetchCurrentUser();
      currentUser = user;
      status = user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    } catch (_) {
      status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) {
    return _submit(() => _authService.login(email: email, password: password));
  }

  Future<bool> register({
    required String email,
    required String password,
    required String nickname,
  }) {
    return _submit(
      () => _authService.register(email: email, password: password, nickname: nickname),
    );
  }

  Future<bool> _submit(Future<UserModel> Function() action) async {
    isSubmitting = true;
    lastFailure = null;
    notifyListeners();
    try {
      final user = await action();
      currentUser = user;
      status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (e) {
      lastFailure = _mapFailure(e);
      return false;
    } catch (_) {
      lastFailure = AuthFailure.unknown;
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  AuthFailure _mapFailure(ApiException e) {
    if (e.statusCode == null) return AuthFailure.network;
    if (e.statusCode == 401) return AuthFailure.invalidCredentials;
    if (e.statusCode == 409) return AuthFailure.emailInUse;
    return AuthFailure.unknown;
  }

  /// Atualiza o usuário corrente (ex: após concluir o onboarding).
  void applyUpdatedUser(UserModel user) {
    currentUser = user;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();
    currentUser = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Chamado pelo ApiService quando o refresh token expira.
  void forceLogout() {
    currentUser = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
