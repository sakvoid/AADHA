import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/core/api/api_failure.dart';

import '../room/room_providers.dart';
import '../discovery/discovery_controller.dart';
import '../profile/profile_controller.dart';
import 'auth_repository.dart';

enum AuthStatus {
  signedOut,
  requestingCode,
  codeSent,
  verifying,
  signedIn,
  error,
}

class AuthUiState {
  const AuthUiState({
    this.status = AuthStatus.signedOut,
    this.challengeId,
    this.feedback,
    this.errorCode,
  });

  final AuthStatus status;
  final String? challengeId;
  final String? feedback;
  final String? errorCode;
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthUiState>((ref) {
      return AuthController(ref);
    });

class AuthController extends StateNotifier<AuthUiState> {
  AuthController(this._ref) : super(const AuthUiState());

  final Ref _ref;

  Future<void> requestOtp(String phone) async {
    state = const AuthUiState(status: AuthStatus.requestingCode);
    try {
      final response = await _ref
          .read(authRepositoryProvider)
          .requestOtp(phone);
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
      final response = await _ref
          .read(authRepositoryProvider)
          .verifyOtp(
            challengeId: challengeId,
            code: code,
            birthDate: birthDate,
            displayName: displayName,
          );
      _ref.read(sessionTokenProvider.notifier).state =
          response['accessToken'] as String?;
      final seconds = response['expiresInSeconds'] as int?;
      _ref.read(sessionExpiryProvider.notifier).state = seconds == null
          ? null
          : DateTime.now().add(Duration(seconds: seconds));
      state = AuthUiState(
        status: AuthStatus.signedIn,
        challengeId: challengeId,
      );
    } catch (error) {
      final code = error is ApiFailure ? error.code : 'otp_invalid';
      state = AuthUiState(
        status: AuthStatus.error,
        challengeId: challengeId,
        errorCode: code,
        feedback: code == 'adult_required'
            ? 'AADHA is for adults 18 and over.'
            : 'That code could not be verified.',
      );
    }
  }

  void logout() {
    _ref.read(sessionTokenProvider.notifier).state = null;
    _ref.read(sessionExpiryProvider.notifier).state = null;
    _ref.invalidate(profileControllerProvider);
    _ref.invalidate(discoveryControllerProvider);
    state = const AuthUiState();
  }
}
