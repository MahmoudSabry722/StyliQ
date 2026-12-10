import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/profile_repository.dart';
import '../models/style_profile.dart';
import '../models/user_profile.dart';

enum ProfileStatus { initial, loading, ready, saving, error }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.profile = const UserProfile(name: '', handle: '', email: ''),
    this.styleProfile = const StyleProfile(),
    this.errorMessage,
  });

  final ProfileStatus status;
  final UserProfile profile;
  final StyleProfile styleProfile;
  final String? errorMessage;

  ProfileState copyWith({
    ProfileStatus? status,
    UserProfile? profile,
    StyleProfile? styleProfile,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      styleProfile: styleProfile ?? this.styleProfile,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, profile, styleProfile, errorMessage];
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(
    this._repo, {
    ProfileState? initialState,
  }) : super(initialState ?? const ProfileState());

  final ProfileRepository _repo;

  Future<void> load({bool force = false}) async {
    if (!force &&
        (state.status == ProfileStatus.ready ||
            state.status == ProfileStatus.loading)) {
      return;
    }
    emit(state.copyWith(status: ProfileStatus.loading, clearError: true));
    try {
      final profile = await _repo.getProfile();
      final style = await _repo.getStyleProfile(userId: profile.id);
      emit(state.copyWith(
        status: ProfileStatus.ready,
        profile: profile,
        styleProfile: style,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> updateProfile({
    String? name,
    String? handle,
    String? email,
    String? phone,
    String? stylingBias,
    String? city,
  }) async {
    emit(state.copyWith(status: ProfileStatus.saving, clearError: true));
    try {
      final next = state.profile.copyWith(
        name: (name != null && name.trim().isNotEmpty)
            ? name.trim()
            : state.profile.name,
        handle: handle != null ? handle.trim() : state.profile.handle,
        email: (email != null && email.trim().isNotEmpty)
            ? email.trim()
            : state.profile.email,
        phone: phone != null ? phone.trim() : state.profile.phone,
        stylingBias: stylingBias ?? state.profile.stylingBias,
        city: (city != null && city.trim().isNotEmpty)
            ? city.trim()
            : state.profile.city,
      );
      final saved = await _repo.updateProfile(next);
      emit(state.copyWith(status: ProfileStatus.ready, profile: saved));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> updateAvatarBytes(Uint8List bytes) async {
    emit(state.copyWith(status: ProfileStatus.saving, clearError: true));
    try {
      final saved = await _repo.updateAvatarBytes(state.profile, bytes);
      emit(state.copyWith(status: ProfileStatus.ready, profile: saved));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> updateAvatarFile(String filePath) async {
    emit(state.copyWith(status: ProfileStatus.saving, clearError: true));
    try {
      final saved = await _repo.updateAvatarFile(state.profile, filePath);
      emit(state.copyWith(status: ProfileStatus.ready, profile: saved));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> togglePreferredStyle(String style) async {
    final current = List<String>.from(state.styleProfile.preferredStyles);
    if (current.contains(style)) {
      current.remove(style);
    } else {
      current.add(style);
    }
    await saveStyleProfile(
      state.styleProfile.copyWith(preferredStyles: current),
    );
  }

  Future<void> togglePreferredFit(String fit) async {
    final current = List<String>.from(state.styleProfile.preferredFits);
    if (current.contains(fit)) {
      current.remove(fit);
    } else {
      current.add(fit);
    }
    await saveStyleProfile(
      state.styleProfile.copyWith(preferredFits: current),
    );
  }

  Future<void> togglePreferredColor(String colorName) async {
    final current = List<String>.from(state.styleProfile.preferredColors);
    if (current.contains(colorName)) {
      current.remove(colorName);
    } else {
      current.add(colorName);
    }
    await saveStyleProfile(
      state.styleProfile.copyWith(preferredColors: current),
    );
  }

  Future<void> saveStyleProfile(StyleProfile next) async {
    emit(state.copyWith(styleProfile: next, clearError: true));
    try {
      final saved = await _repo.updateStyleProfile(next);
      emit(state.copyWith(status: ProfileStatus.ready, styleProfile: saved));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> addMoodboardImageBytes(Uint8List bytes) async {
    emit(state.copyWith(status: ProfileStatus.saving, clearError: true));
    try {
      final saved =
          await _repo.addMoodboardImageBytes(state.styleProfile, bytes);
      emit(state.copyWith(status: ProfileStatus.ready, styleProfile: saved));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> removeMoodboardImage(String path) async {
    try {
      final saved = await _repo.removeMoodboardImage(state.styleProfile, path);
      emit(state.copyWith(status: ProfileStatus.ready, styleProfile: saved));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Deletes this account's wardrobe, outfits, notifications and profile row.
  Future<void> deleteAccount() async {
    emit(state.copyWith(status: ProfileStatus.saving, clearError: true));
    try {
      await _repo.deleteAccountData();
      emit(const ProfileState(status: ProfileStatus.ready));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
