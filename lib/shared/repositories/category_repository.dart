import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight, schema-free category storage for Finance transactions.
///
/// This intentionally does NOT add a Drift table. The frozen Database
/// Architecture spec (Chat 02) defines a shared `Category` entity, but
/// wiring up a real table means a schema migration and regenerating
/// `app_database.g.dart` via `build_runner` - out of scope for a code
/// hand-off chat. SharedPreferences gets category management working
/// today; migrating this list to the shared `Category` entity is exactly
/// what the planned Shared Infrastructure chats (3-4) should do instead
/// of inventing a second category mechanism.
class CategoryRepository {
  CategoryRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _storageKey = 'finance_categories';

  static const List<String> defaultCategories = [
    'Food',
    'Transport',
    'Rent',
    'Utilities',
    'Shopping',
    'Entertainment',
    'Health',
    'Salary',
    'Other',
  ];

  /// Returns the user's categories, seeding the default set on first run.
  List<String> getCategories() {
    final stored = _prefs.getStringList(_storageKey);

    if (stored == null || stored.isEmpty) {
      // Fire-and-forget: the caller gets the defaults immediately either
      // way, this just persists them for next launch.
      _prefs.setStringList(_storageKey, defaultCategories).ignore();
      return List.of(defaultCategories);
    }

    return List.of(stored);
  }

  Future<void> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final current = getCategories();

    final exists = current.any(
      (c) => c.toLowerCase() == trimmed.toLowerCase(),
    );

    if (exists) return;

    current.add(trimmed);
    await _prefs.setStringList(_storageKey, current);
  }

  Future<void> removeCategory(String name) async {
    final current = getCategories();
    current.removeWhere((c) => c.toLowerCase() == name.toLowerCase());
    await _prefs.setStringList(_storageKey, current);
  }
}