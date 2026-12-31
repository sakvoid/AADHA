import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

import '../room/room_providers.dart';
import 'profile_repository.dart';

enum ProfileStatus { idle, loading, ready, saving, error }

class ProfileState {
  const ProfileState({this.status = ProfileStatus.idle, this.profile, this.feedback});

  final ProfileStatus status;
  final Map<String, dynamic>? profile;
  final String? feedback;
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(apiClientProvider));
});

final profileControllerProvider = StateNotifierProvider<ProfileController, ProfileState>((ref) {
  return ProfileController(ref);
});

class ProfileController extends StateNotifier<ProfileState> {
  ProfileController(this._ref) : super(const ProfileState());

  final Ref _ref;

  Future<void> load() async {
    state = const ProfileState(status: ProfileStatus.loading);
    try {
      final profile = await _ref.read(profileRepositoryProvider).read();
      state = ProfileState(status: ProfileStatus.ready, profile: profile);
    } catch (_) {
      state = const ProfileState(
        status: ProfileStatus.error,
        feedback: 'Profile is temporarily unavailable.',
      );
    }
  }

  Future<void> saveProfile({
    required String displayName,
    required M3Intent intent,
    String? homeCity,
    DateTime? moveInDate,
  }) async {
    state = ProfileState(status: ProfileStatus.saving, profile: state.profile);
    try {
      final profile = await _ref.read(profileRepositoryProvider).update(
            displayName: displayName,
            intent: intent,
            homeCity: homeCity,
            moveInDate: moveInDate,
          );
      state = ProfileState(status: ProfileStatus.ready, profile: profile);
    } catch (_) {
      state = ProfileState(
        status: ProfileStatus.error,
        profile: state.profile,
        feedback: 'Profile was not saved.',
      );
    }
  }

  Future<void> savePreferences(List<M3Preference> preferences) async {
    state = ProfileState(status: ProfileStatus.saving, profile: state.profile);
    try {
      final profile = await _ref.read(profileRepositoryProvider).updatePreferences(preferences);
      state = ProfileState(status: ProfileStatus.ready, profile: profile);
    } catch (_) {
      state = ProfileState(
        status: ProfileStatus.error,
        profile: state.profile,
        feedback: 'Preferences were not saved.',
      );
    }
  }
}
