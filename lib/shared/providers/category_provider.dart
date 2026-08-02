import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/category_repository.dart';

/// The initialized [SharedPreferences] instance.
///
/// [SharedPreferences.getInstance] is async, so this must be resolved
/// once in `bootstrap()` and injected via `ProviderScope(overrides: ...)`
/// before `runApp`. The default implementation here throws loudly if
/// something tries to read it before that override is in place, rather
/// than silently returning fake/empty prefs.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden before use - see '
    'bootstrap() where SharedPreferences.getInstance() is awaited.',
  );
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(sharedPreferencesProvider));
});

class CategoriesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    return ref.watch(categoryRepositoryProvider).getCategories();
  }

  Future<void> addCategory(String name) async {
    await ref.read(categoryRepositoryProvider).addCategory(name);
    state = ref.read(categoryRepositoryProvider).getCategories();
  }

  Future<void> removeCategory(String name) async {
    await ref.read(categoryRepositoryProvider).removeCategory(name);
    state = ref.read(categoryRepositoryProvider).getCategories();
  }
}

final categoriesProvider =
    NotifierProvider<CategoriesNotifier, List<String>>(
  CategoriesNotifier.new,
);