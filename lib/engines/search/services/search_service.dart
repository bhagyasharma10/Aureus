import '../models/search_result.dart';

class SearchService {
  const SearchService();

  List<SearchResult> search(
    String query,
    List<SearchResult> items,
  ) {
    final q = query.toLowerCase();

    return items.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q);
    }).toList();
  }
}