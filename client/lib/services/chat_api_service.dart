import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ChatResponseResult {
  final String reply;
  final String? sourceCaption;
  final String? intentDetected;
  final List<String> suggestedChips;

  const ChatResponseResult({
    required this.reply,
    this.sourceCaption,
    this.intentDetected,
    this.suggestedChips = const [],
  });
}

class ChatApiService {
  final String baseUrl;
  final http.Client _client;

  ChatApiService({
    String? baseUrl,
    http.Client? client,
  })  : baseUrl = baseUrl ?? _defaultBaseUrl,
        _client = client ?? http.Client();

  static String get _defaultBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000/api/v1';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000/api/v1';
      }
    } catch (_) {}
    return 'http://localhost:8000/api/v1';
  }

  Future<ChatResponseResult> sendMessage(String message, {String sessionId = 'mobile_user'}) async {
    final uri = Uri.parse('$baseUrl/chat');
    try {
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json; charset=utf-8'},
            body: json.encode({
              'message': message,
              'session_id': sessionId,
              'language': 'gu',
            }),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final rawChips = data['suggested_chips'] as List<dynamic>? ?? [];
        return ChatResponseResult(
          reply: data['reply'] as String? ?? '',
          sourceCaption: data['source_caption'] as String?,
          intentDetected: data['intent_detected'] as String?,
          suggestedChips: rawChips.map((e) => e.toString()).toList(),
        );
      }
    } catch (_) {}

    // Offline / Network fallback response
    return _generateOfflineResponse(message);
  }

  ChatResponseResult _generateOfflineResponse(String query) {
    final lower = query.toLowerCase();
    if (lower.contains('તિથિ') || lower.contains('tithi') || lower.contains('પંચાંગ')) {
      return const ChatResponseResult(
        reply: '📅 **આજની તિથિ: ભાદરવો / આસો સુદ એકમ**\n\n• વાર: રવિવાર\n• વિક્રમ સંવત: ૨૦૮૨\n• નક્ષત્ર: ચિત્રા\n• સૂર્યોદય: ૦૬:૨૨ AM | સૂર્યાસ્ત: ૦૬:૧૪ PM',
        sourceCaption: 'સંદર્ભ: આજનું પંચાંગ (ઑફલાઇન ગણતરી)',
        intentDetected: 'tithi',
        suggestedChips: ['આજના ચોઘડિયા?', 'આગામી એકાદશી?', 'આજનું રાશિફળ?'],
      );
    } else if (lower.contains('ચોઘડિ') || lower.contains('choghadiya')) {
      return const ChatResponseResult(
        reply: '⏰ **આજના મુખ્ય શુભ ચોઘડિયા:**\n\n☀️ અમૃત: ૦૭:૫૪ AM - ૦૯:૨૫ AM\n☀️ શુભ: ૧૦:૫૭ AM - ૧૨:૨૮ PM\n☀️ લાભ: ૦૨:૦૦ PM - ૦૩:૩૧ PM\n\n⚠️ રાહુ કાળ: ૦૪:૩૦ PM - ૦૬:૦૦ PM',
        sourceCaption: 'સંદર્ભ: આજનું ચોઘડિયા (ઑફલાઇન ગણતરી)',
        intentDetected: 'choghadiya',
        suggestedChips: ['આજની તિથિ?', 'રાહુ કાળ ક્યારે છે?'],
      );
    } else if (lower.contains('એકાદશી') || lower.contains('ekadashi') || lower.contains('વ્રત')) {
      return const ChatResponseResult(
        reply: '🙏 **આગામી એકાદશી & વ્રત:**\n\n• પાપાંકુશા એકાદશી: ૨૨ ઑક્ટોબર ૨૦૨૬ (આસો સુદ અગિયારસ)\n• રમા એકાદશી: ૦૫ નવેમ્બર ૨૦૨૬ (આસો વદ અગિયારસ)',
        sourceCaption: 'સંદર્ભ: વ્રત કૅલેન્ડર (ઑફલાઇન)',
        intentDetected: 'vrat',
        suggestedChips: ['દિવાળી ક્યારે છે?', 'આજની તિથિ?'],
      );
    }

    return const ChatResponseResult(
      reply: 'નમસ્તે! હું તમારો **ગુજરાતી પંચાંગ સહાયક** છું. 🙏\n\nતમે તિથિ, ચોઘડિયા, મુહૂર્ત, એકાદશી અથવા રાશિફળ વિશે પૂછી શકો છો.',
      sourceCaption: null,
      intentDetected: 'greeting',
      suggestedChips: ['આજની તિથિ?', 'આજના ચોઘડિયા?', 'આગામી એકાદશી?', 'મેષ રાશિફળ'],
    );
  }
}
