import 'package:firebase_analytics/firebase_analytics.dart';

class SearchAnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  Future<void> logSearch(String query, {Map<String, dynamic>? parameters}) async {
    await _analytics.logSearch(
      searchTerm: query,
      parameters: parameters,
    );
  }

  Future<void> logSearchResultSelected({
    required String searchTerm,
    required String resultId,
    String? resultType,
    int? position,
  }) async {
    await _analytics.logSelectContent(
      contentType: 'search_result',
      itemId: resultId,
      parameters: {
        'search_term': searchTerm,
        if (resultType != null) 'result_type': resultType,
        if (position != null) 'position': position,
      },
    );
  }

  Future<void> logSearchFilterUsed({
    required String filterType,
    String? filterValue,
  }) async {
    await _analytics.logEvent(
      name: 'search_filter_used',
      parameters: {
        'filter_type': filterType,
        if (filterValue != null) 'filter_value': filterValue,
      },
    );
  }

  Future<void> logSearchNoResults(String query) async {
    await _analytics.logEvent(
      name: 'search_no_results',
      parameters: {'search_term': query},
    );
  }

  Future<void> logSearchSuggestionSelected({
    required String suggestion,
    required String source,
  }) async {
    await _analytics.logSelectContent(
      contentType: 'search_suggestion',
      itemId: suggestion,
      parameters: {'source': source},
    );
  }
}
