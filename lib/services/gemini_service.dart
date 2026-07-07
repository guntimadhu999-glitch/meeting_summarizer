import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/meeting.dart';

class GeminiService {
  static const _apiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  static const _model = 'gemini-2.5-flash';
  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent';

  static Future<Map<String, dynamic>> analyzeMeeting(
      String transcript) async {
    final prompt =
        'Analyze this meeting transcript and respond ONLY with a valid JSON '
        'object in this exact format, no extra text:\n'
        '{\n'
        '  "summary": ["point 1", "point 2", "point 3"],\n'
        '  "action_items": [\n'
        '    {"task": "task description", "owner": "person name", '
        '"deadline": "date or timeframe"}\n'
        '  ],\n'
        '  "key_decisions": ["decision 1", "decision 2"]\n'
        '}\n\n'
        'Transcript:\n$transcript';

    http.Response res;
    try {
      res = await http
          .post(
            Uri.parse('$_baseUrl?key=$_apiKey'),
            headers: {'Content-Type': 'application/json; charset=utf-8'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt}
                  ]
                }
              ],
              'generationConfig': {
                'temperature': 0.2,
                'maxOutputTokens': 2048,
                'responseMimeType': 'application/json',
              },
            }),
          )
          .timeout(const Duration(seconds: 45));
    } on SocketException {
      throw Exception(
          'No internet connection. Please check your network and try again.');
    } on HttpException {
      throw Exception('Network error. Please try again.');
    } catch (e) {
      throw Exception('Connection failed: ${e.toString()}');
    }

    if (res.statusCode == 400) {
      throw Exception(
          'Invalid API key or request. Check your Gemini API key.');
    }
    if (res.statusCode == 403) {
      throw Exception(
          'API key unauthorized. Please verify your Gemini API key.');
    }
    if (res.statusCode == 429) {
      throw Exception('Rate limit reached. Please wait a moment and try again.');
    }
    if (res.statusCode != 200) {
      throw Exception('Gemini API error (${res.statusCode}). Please try again.');
    }

    final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;

    // Check for blocked content
    final candidates = data['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      final feedback = data['promptFeedback'];
      if (feedback != null) {
        throw Exception('Content blocked by safety filters. Try a different transcript.');
      }
      throw Exception('AI response could not be parsed. Please try again.');
    }

    final candidate = candidates[0] as Map<String, dynamic>;
    final finishReason = candidate['finishReason'] as String?;
    if (finishReason == 'SAFETY') {
      throw Exception('Content flagged by safety filters. Try a different transcript.');
    }

    final parts = candidate['content']?['parts'] as List?;
    if (parts == null || parts.isEmpty) {
      throw Exception('AI response could not be parsed. Please try again.');
    }

    String raw = (parts[0]['text'] as String? ?? '').trim();
    if (raw.isEmpty) {
      throw Exception('AI returned an empty response. Please try again.');
    }

    // Strip markdown fences
    if (raw.startsWith('```')) {
      raw = raw
          .replaceFirst(RegExp(r'^```[a-z]*\n?', caseSensitive: false), '')
          .replaceFirst(RegExp(r'\n?```\s*$'), '')
          .trim();
    }

    // Extract first JSON object
    final match = RegExp(r'\{[\s\S]*\}').firstMatch(raw);
    if (match == null) {
      throw Exception('AI response could not be parsed. Please try again.');
    }

    Map<String, dynamic> parsed;
    try {
      parsed = jsonDecode(match.group(0)!) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('AI response could not be parsed. Please try again.');
    }

    final summary = _toStringList(parsed['summary']);
    final keyDecisions = _toStringList(parsed['key_decisions']);

    final actionItems = <ActionItem>[];
    final rawItems = parsed['action_items'];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) {
          actionItems.add(ActionItem(
            task: (item['task'] ?? '').toString(),
            owner: (item['owner'] ?? 'Unknown').toString(),
            deadline: (item['deadline'] ?? 'N/A').toString(),
          ));
        }
      }
    }

    if (summary.isEmpty && actionItems.isEmpty && keyDecisions.isEmpty) {
      throw Exception(
          'AI could not extract any information. Please provide a longer transcript.');
    }

    return {
      'summary': summary,
      'actionItems': actionItems,
      'keyDecisions': keyDecisions,
    };
  }

  static List<String> _toStringList(dynamic v) =>
      v is List ? v.map((e) => e.toString()).toList() : <String>[];
}
