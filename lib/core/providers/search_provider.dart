import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engines/search/search_engine.dart';

final searchEngineProvider = Provider<SearchEngine>(
  (ref) => const SearchEngine(),
);