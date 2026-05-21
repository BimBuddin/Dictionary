import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/word_definition.dart';

class DictionaryApiService {
  static const String _baseUrl =
      'https://api.dictionaryapi.dev/api/v2/entries/en';

  /// Fetch definition for a word from the API
  Future<WordDefinition?> fetchDefinition(String word) async {
    if (word.trim().isEmpty) {
      return null;
    }

    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/${word.toLowerCase().trim()}'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        if (jsonData.isNotEmpty) {
          return WordDefinition.fromJson(jsonData[0]);
        }
      } else if (response.statusCode == 404) {
        return null; // Word not found
      }
    } catch (e) {
      print('[DictionaryApiService] Error fetching definition: $e');
      return null;
    }

    return null;
  }
}
