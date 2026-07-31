import 'services/search_service.dart';

class SearchEngine {
  const SearchEngine({
    this.service = const SearchService(),
  });

  final SearchService service;
}