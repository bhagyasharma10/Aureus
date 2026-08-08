import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/preference_repository.dart';
import 'category_provider.dart';

final preferenceRepositoryProvider = Provider<PreferenceRepository>((ref) {
  return PreferenceRepository(ref.watch(sharedPreferencesProvider));
});

/// Live-applied: see AureusTheme's pageTransitionsTheme swap in app.dart.
class ReducedMotionNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(preferenceRepositoryProvider).getReducedMotion();

  void setReducedMotion(bool value) {
    state = value;
    ref.read(preferenceRepositoryProvider).setReducedMotion(value);
  }
}

final reducedMotionProvider =
    NotifierProvider<ReducedMotionNotifier, bool>(ReducedMotionNotifier.new);

/// Persisted only in this chat -- no consuming UI exists yet. See
/// Master Plan Section 2 "Half-built".
class CompactModeNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(preferenceRepositoryProvider).getCompactMode();

  void setCompactMode(bool value) {
    state = value;
    ref.read(preferenceRepositoryProvider).setCompactMode(value);
  }
}

final compactModeProvider =
    NotifierProvider<CompactModeNotifier, bool>(CompactModeNotifier.new);

/// Only read once, at GoRouter construction (see appRouterProvider) --
/// changing this takes effect on next launch, not live.
class DefaultLandingPageNotifier extends Notifier<String> {
  @override
  String build() =>
      ref.read(preferenceRepositoryProvider).getDefaultLandingPage();

  void setDefaultLandingPage(String path) {
    state = path;
    ref.read(preferenceRepositoryProvider).setDefaultLandingPage(path);
  }
}

final defaultLandingPageProvider =
    NotifierProvider<DefaultLandingPageNotifier, String>(
  DefaultLandingPageNotifier.new,
);

/// Profile display name (Chat 11). Live-applied wherever it's watched.
class ProfileNameNotifier extends Notifier<String> {
  @override
  String build() => ref.read(preferenceRepositoryProvider).getProfileName();

  void setProfileName(String name) {
    state = name;
    ref.read(preferenceRepositoryProvider).setProfileName(name);
  }
}

final profileNameProvider =
    NotifierProvider<ProfileNameNotifier, String>(ProfileNameNotifier.new);

/// Profile photo file path (Chat 11). Null = no photo set. The file
/// itself lives under the app documents directory -- see
/// ProfileController for how it's written/removed.
class ProfilePhotoPathNotifier extends Notifier<String?> {
  @override
  String? build() =>
      ref.read(preferenceRepositoryProvider).getProfilePhotoPath();

  void setProfilePhotoPath(String? path) {
    state = path;
    ref.read(preferenceRepositoryProvider).setProfilePhotoPath(path);
  }
}

final profilePhotoPathProvider =
    NotifierProvider<ProfilePhotoPathNotifier, String?>(
  ProfilePhotoPathNotifier.new,
);