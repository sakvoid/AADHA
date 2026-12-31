import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../room/room_providers.dart';
import 'auth_repository.dart';

enum AuthStatus { signedOut, requestingCode, codeSent, verifying, signedIn, error }

class AuthUiState {
  const AuthUiState({this.status = AuthStatus.signedOut, this.challengeId, this.feedback});

  final AuthStatus status;
  final String? challengeId;
  final String? feedback;
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});

final authControllerProvider = StateNotifierProvider<AuthController, AuthUiState>((ref) {
  return AuthController(ref);
});

class AuthController extends StateNotifier<AuthUiState> {
  AuthController(this._ref) : super(const AuthUiState());

  final Ref _ref;

  Future<void> requestOtp(String phone) async {
    state = const AuthUiState(status: AuthStatus.requestingCode);
    try {
      final response = await _ref.read(authRepositoryProvider).requestOtp(phone);
      state = AuthUiState(
        status: AuthStatus.codeSent,
        challengeId: response['challengeId'] as String?,
      );
    } catch (_) {
      state = const AuthUiState(
        status: AuthStatus.error,
        feedback: 'Could not send a code. Try again.',
      );
    }
  }

  Future<void> verifyOtp({
    required String code,
    required DateTime birthDate,
    required String displayName,
  }) async {
    final challengeId = state.challengeId;
    if (challengeId == null) return;
    state = AuthUiState(status: AuthStatus.verifying, challengeId: challengeId);
    try {
      final response = await _ref.read(authRepositoryProvider).verifyOtp(
            challengeId: challengeId,
            code: code,
            birthDate: birthDate,
            displayName: displayName,
          );
      _ref.read(sessionTokenProvider.notifier).state = response['accessToken'] as String?;
      state = AuthUiState(status: AuthStatus.signedIn, challengeId: challengeId);
    } catch (_) {
      state = AuthUiState(
        status: AuthStatus.error,
        challengeId: challengeId,
        feedback: 'That code could not be verified.',
      );
    }
  }
}
