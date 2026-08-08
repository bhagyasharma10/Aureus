import '../../features/dashboard/widgets/app_shell.dart';
import '../../shared/repositories/preference_repository.dart';

/// Shared by SplashPage and appRouterProvider so "where do we land after
/// the splash/onboarding gate" logic exists in exactly one place, rather
/// than drifting between two copies (One Source of Truth). Kept in its
/// own file specifically to avoid a circular import between
/// app_router.dart (which builds SplashPage's route) and splash_page.dart
/// (which needs this same logic).
String resolvePostOnboardingLocation(PreferenceRepository prefs) {
  final landingPage = prefs.getDefaultLandingPage();
  final validPaths = aureusNavItems.map((item) => item.path).toSet();
  return validPaths.contains(landingPage) ? landingPage : '/';
}