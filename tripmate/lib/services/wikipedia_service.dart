import 'dart:convert';
import 'package:http/http.dart' as http;

class WikipediaService {
  static Future<List<Map<String, String>>> getPlacesToVisit(String city) async {
    final url = Uri.parse(
      'https://en.wikipedia.org/w/api.php'
      '?action=query'
      '&list=search'
      '&srsearch=Top tourist places in $city'
      '&format=json'
      '&origin=*',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to load Wikipedia data');
    }

    final data = json.decode(response.body);
    final List results = data['query']['search'];

    return results.map<Map<String, String>>((item) {
      return {
        'title': item['title'],
        'snippet': _cleanSnippet(item['snippet']),
      };
    }).toList();
  }

  static String _cleanSnippet(String htmlText) {
    return htmlText.replaceAll(RegExp(r'<[^>]*>'), '');
  }
}
