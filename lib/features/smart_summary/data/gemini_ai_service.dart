import 'dart:convert';
import 'package:http/http.dart' as http;

class AiSummaryResult {
  const AiSummaryResult({required this.summary, required this.alerts});

  final String summary;
  final String alerts;
}

class AiException implements Exception {
  const AiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// خدمة الاتصال المجاني بـ Gemini API عبر REST.
class GeminiAiService {
  GeminiAiService({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKey = apiKey ?? const String.fromEnvironment('GEMINI_API_KEY');

  final http.Client _client;
  final String _apiKey;

  static const _model = 'gemini-3.5-flash-lite';

  bool get hasApiKey => _apiKey.trim().isNotEmpty;

  Future<AiSummaryResult> generateSummary(String contextPrompt) async {
    final raw = await _callGemini(
      'أنت مساعد ذكي لمعلمة حلقة تحفيظ قرآن كريم. '
      'حلّل البيانات التالية وأجب بصيغة JSON فقط تحتوي على مفتاحين نصيين: '
      '"summary" (ملخص الأداء العام في 2-4 جمل) و "alerts" (تنبيهات المتابعة للطالبات اللاتي يحتجن دعماً أو لديهن غياب متكرر، أو عبارة مطمئنة إن كان الجميع منتظماً).\n\n'
      '$contextPrompt',
      expectJson: true,
    );

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return AiSummaryResult(
        summary: (decoded['summary'] ?? '').toString().trim(),
        alerts: (decoded['alerts'] ?? '').toString().trim(),
      );
    } catch (_) {
      return AiSummaryResult(
        summary: raw.trim(),
        alerts: 'لا توجد تنبيهات إضافية حالياً.',
      );
    }
  }

  Future<String> askQuestion(String contextPrompt, String question) {
    return _callGemini(
      'أنت مساعد ذكي لمعلمة حلقة تحفيظ قرآن كريم. '
      'اعتمد على بيانات الحلقة التالية للإجابة على سؤال المعلمة بإيجاز ووضوح ولغة عربية سليمة دون إيموجي.\n\n'
      'بيانات الحلقة:\n$contextPrompt\n\n'
      'سؤال المعلمة: $question',
      expectJson: false,
    );
  }

  Future<String> _callGemini(String prompt, {required bool expectJson}) async {
    if (!hasApiKey) {
      throw const AiException(
        'لم يتم ضبط مفتاح Gemini API. يرجى تمرير GEMINI_API_KEY عند التشغيل.',
      );
    }

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_apiKey',
    );

    final body = <String, dynamic>{
      'contents': [
        {
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      if (expectJson)
        'generationConfig': {'responseMimeType': 'application/json'},
    };
    try {
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 25));

      if (response.statusCode != 200) {
        print('Gemini Error Body: ${response.body}');
        throw AiException(
          'تعذر الاتصال بالمساعد الذكي (رمز ${response.statusCode}).',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = data['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        throw const AiException('لم يتم استلام رد من المساعد الذكي.');
      }

      final content = candidates.first['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      final text = parts?.first['text']?.toString() ?? '';
      if (text.trim().isEmpty) {
        throw const AiException('الرد المستلم فارغ.');
      }
      return text;
    } on AiException {
      rethrow;
    } catch (e) {
      print('Gemini Error: $e');
      throw const AiException(
        'تعذر الاتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة لاحقاً.',
      );
    }
  }
}
