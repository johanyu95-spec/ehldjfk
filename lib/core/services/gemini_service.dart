import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  // TODO: Replace with user provided key or secure storage
  static const String _apiKey = 'YOUR_API_KEY_HERE';

  late final GenerativeModel _model;
  late final ChatSession _chat;

  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7, // Friendly and creative
        maxOutputTokens: 200, // Concise responses for chat
      ),
    );

    _chat = _model.startChat(
      history: [
        Content.text(
            '너는 다정하고 공감 능력이 뛰어난 AI 친구야. 사용자의 하루 이야기를 들어주고, 위로해주거나 가끔 소소한 추천을 해줘. 편안하고 따뜻한 반말("~했어?", "~그랬구나")로 대화해줘.'),
        Content.model([TextPart('응! 내가 네 가장 친한 친구가 되어줄게. 오늘 하루는 어땠어?')]),
      ],
    );
  }

  Future<String> sendMessage(String message) async {
    try {
      final response = await _chat.sendMessage(Content.text(message));
      return response.text ?? "듣고 있어요...";
    } catch (e) {
      if (e.toString().contains('API_KEY_INVALID')) {
        return "Gemini API 키를 설정해주세요.";
      }
      return "오류가 발생했어요. 다시 말씀해 주시겠어요?";
    }
  }

  // Future feature: Analyze sentiment using a specialized prompt/model
  Future<String> analyzeSentiment(String conversationText) async {
    // Implementation for Diary summarization later
    return "Neutral";
  }
}
