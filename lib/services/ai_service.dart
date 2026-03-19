import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static const String _apiKey =
      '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';

  /// Classify a notification.
  /// [appName] is the source app package/name, [body] is the notification text.
  static Future<Map<String, dynamic>> classify(
      String appName, String body) async {
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
      'HTTP-Referer': 'https://pingwise.app',
      'X-Title': 'PINGWISE',
    };

    try {
      final response = await http.post(
        Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
        headers: headers,
        body: jsonEncode({
          'model': 'google/gemma-3-4b-it:free',
          'max_tokens': 150,
          'messages': [
            {
              'role': 'user',
              'content': 'System: You are PINGWISE AI. Classify this Android notification. '
                  'Reply in JSON only, no markdown, no code blocks, no backticks. '
                  'Use exactly one of these priorities:\n'
                  '- IMPORTANT: urgent, requires immediate user action (e.g. OTP, payment, security alert, message from real person)\n'
                  '- DIGEST: informational, can be read later (e.g. news, order update, app update)\n'
                  '- SPAM: promotional, irrelevant, or junk (e.g. sale offer, ad, generic marketing)\n'
                  'Format: {"priority":"IMPORTANT or DIGEST or SPAM","reason":"one line why","action":"what user should do","emoji":"one emoji"}\n\n'
                  'App: $appName\n'
                  'Message: $body',
            }
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final choices = data['choices'] as List;
        if (choices.isEmpty) throw Exception('No choices in AI response');
        final message = choices[0]['message'] as Map;
        String content = message['content'] as String;
        content =
            content.replaceAll('```json', '').replaceAll('```', '').trim();
        final result = jsonDecode(content) as Map<String, dynamic>;
        // Normalise priority to uppercase
        result['priority'] =
            (result['priority'] as String).toUpperCase().trim();
        // Guard against unexpected values
        if (!['IMPORTANT', 'DIGEST', 'SPAM'].contains(result['priority'])) {
          result['priority'] = 'DIGEST';
        }
        return result;
      } else {
        return {
          'priority': 'DIGEST',
          'reason': 'API error (${response.statusCode})',
          'action': 'Check connection or API key',
          'emoji': '⚠️',
        };
      }
    } catch (e) {
      return {
        'priority': 'DIGEST',
        'reason': 'Network error: $e',
        'action': 'Check internet connection',
        'emoji': '📵',
      };
    }
  }
}
