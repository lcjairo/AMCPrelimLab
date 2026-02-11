import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  // ✅ PASTE YOUR API KEY HERE
  static const String _apiKey = 'AIzaSyDqSRKBdKTK7Kq0OELmWdsZgcmydzHGTWI';

  static Future<String> sendMessage({
    required String userText,
    required String personaPrompt,
    required String lang, // 'en' or 'fil'
  }) async {
    final languageRule = (lang == 'fil')
        ? 'Reply in Filipino/Tagalog. Keep it clear and student-friendly.'
        : 'Reply in English. Keep it clear and student-friendly.';

    final prompt = '''
$personaPrompt
LANGUAGE_RULE: $languageRule

User:
$userText
''';

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent?key=$_apiKey',
    );

    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "contents": [
          {
            "role": "user",
            "parts": [
              {"text": prompt}
            ]
          }
        ]
      }),
    );

    if (res.statusCode != 200) {
      return 'Error ${res.statusCode}: ${res.body}';
    }

    final data = jsonDecode(res.body);
    return data['candidates'][0]['content']['parts'][0]['text'].toString();
  }

  static Future<String> generateFlashcardsJson({
    required String topic,
    required String personaPrompt,
    required String lang,
    int count = 10,
  }) async {
    final languageRule = (lang == 'fil') ? 'Write in Filipino/Tagalog.' : 'Write in English.';

    final prompt = '''
$personaPrompt
LANGUAGE_RULE: $languageRule

Generate EXACTLY $count flashcards about: "$topic".
Return ONLY valid JSON array. No markdown. No extra text.

Format:
[
  {"question":"...", "answer":"..."},
  ...
]
''';

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent?key=$_apiKey',
    );

    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "contents": [
          {
            "role": "user",
            "parts": [
              {"text": prompt}
            ]
          }
        ]
      }),
    );

    if (res.statusCode != 200) return '[]';

    final data = jsonDecode(res.body);
    return data['candidates'][0]['content']['parts'][0]['text'].toString();
  }
}
